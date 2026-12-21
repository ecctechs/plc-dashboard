<template>
  <div class="container-fluid mt-4">

    <div class="mb-3">
      <h3 class="page-title">
        <i class="fas fa-bell page-title-icon me-2"></i>{{ locale.t('Alarm History') }}
      </h3>
      <p class="page-title-subtitle mb-0">
        {{ locale.t('Show TRIGGER and RECOVERY events from PLC system') }}
      </p>
    </div>

    <!-- ตัวกรอง -->
    <div class="filter-bar mb-4">
      <label class="filter-field filter-field-wide">
        <span>{{ locale.t('Device Name') }}</span>
        <input type="text" v-model="filter.deviceName" :placeholder="locale.t('Search device name')" class="form-control">
      </label>
      <label class="filter-field">
        <span>{{ locale.t('Room') }}</span>
        <select v-model="filter.room" class="form-select">
          <option value="">{{ locale.t('All Rooms') }}</option>
          <option v-for="room in rooms" :key="room.id" :value="room.name">
            {{ room.name }}
          </option>
        </select>
      </label>
      <label class="filter-field">
        <span>{{ locale.t('From date') }}</span>
        <input type="date" v-model="filter.startDate" class="form-control">
      </label>
      <label class="filter-field">
        <span>{{ locale.t('To date') }}</span>
        <input type="date" v-model="filter.endDate" class="form-control">
      </label>
      <div class="filter-actions">
        <button @click="fetchHistory" :disabled="loading" class="btn btn-primary">
          <span v-if="loading" class="spinner-border spinner-border-sm me-1"></span>
          <i v-else class="fas fa-search me-1"></i> {{ locale.t('Search') }}
        </button>
        <button v-if="canExport" @click="exportCSV" class="btn btn-success">
          <i class="fas fa-download me-1"></i> {{ locale.t('Export') }}
        </button>
      </div>
    </div>

    <!-- Section 1: Summary Cards -->
    <div v-if="history.length > 0">
      <div class="section-label mb-3">
        <i class="fas fa-gauge-high me-2"></i>{{ locale.t('Overview') }}
      </div>
      <div class="row g-3 mb-4">
        <div v-for="card in summaryCards" :key="card.key" class="col-6 col-lg-3">
          <div class="card h-100 stat-card" :class="card.key">
            <div class="stat-icon"><i :class="card.icon"></i></div>
            <div class="stat-body">
              <div class="stat-title">{{ card.title }}</div>
              <div class="stat-number">
                <span class="fs-2 fw-bold">{{ card.value }}</span>
                <span class="stat-unit">{{ card.unit }}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Section 2: Top 5 + Chart -->
    <div v-if="top5.length > 0">
      <div class="section-label mb-3">
        <i class="fas fa-chart-column me-2"></i>{{ locale.t('Analysis') }}
      </div>
      <div class="row g-4 mb-5">
        <div class="col-12 col-lg-4">
          <div class="card border-0 shadow-sm rounded-3 h-100">
            <div class="card-header bg-white fw-bold py-3 border-bottom-0">
              <i class="fas fa-trophy text-warning me-2"></i>{{ locale.t('Top 5 Most Problematic Devices') }}
            </div>
            <div class="card-body p-0">
              <div
                v-for="(item, idx) in top5"
                :key="idx"
                class="d-flex align-items-center px-4 py-3"
                :class="{ 'border-bottom': idx < top5.length - 1 }"
              >
                <span class="rank-badge me-3"
                  :class="idx === 0 ? 'rank-1' : idx === 1 ? 'rank-2' : idx === 2 ? 'rank-3' : 'rank-other'"
                >{{ idx + 1 }}</span>
                <div class="flex-grow-1">
                  <div class="fw-bold text-dark small">{{ item.device_name }}</div>
                  <div class="text-muted" style="font-size:0.75rem">{{ item.room_name || '-' }}</div>
                </div>
                <div class="text-end">
                  <div class="fw-bold text-danger small">{{ formatDuration(item.total_sec) }}</div>
                  <div class="text-muted" style="font-size:0.75rem">{{ item.count }} {{ locale.t('times') }}</div>
                </div>
              </div>
            </div>
          </div>
        </div>
        <div class="col-12 col-lg-8">
          <AlarmHistoryChart />
        </div>
      </div>
    </div>
    <div v-else class="mb-5">
      <div class="section-label mb-3">
        <i class="fas fa-chart-column me-2"></i>{{ locale.t('Analysis') }}
      </div>
      <AlarmHistoryChart />
    </div>

    <!-- Section 3: Alarm Table -->
    <div class="section-label mb-3">
      <i class="fas fa-table me-2"></i>{{ locale.t('Alarm Log') }}
    </div>
    <div class="table-responsive rounded-3 border shadow-sm">
      <table class="table table-hover align-middle mb-0">
         <thead class="table-dark">
          <tr>
            <th>{{ locale.t('Device Name') }}</th>
            <th>{{ locale.t('Alarm Name') }}</th>
            <th class="text-center">{{ locale.t('Room') }}</th>
            <th class="text-center">{{ locale.t('Threshold') }}</th>
            <th class="text-center">{{ locale.t('Actual Value') }}</th>
            <th class="text-center">{{ locale.t('Event Type') }}</th>
            <th class="text-center">{{ locale.t('Duration') }}</th>
            <th>{{ locale.t('Time Stamp') }}</th>
            <th><span class="visually-hidden">{{ locale.t('View Chart') }}</span></th>
          </tr>
        </thead>
        <tbody>
            <tr v-if="loading">
              <td colspan="9" class="text-center py-5">
              <div class="spinner-border text-primary" role="status"></div>
              <p class="text-muted mt-2 mb-0">{{ locale.t('Loading...') }}</p>
            </td>
          </tr>

          <tr v-for="item in paginatedHistory" :key="item.id" v-else-if="filteredHistory.length > 0">
            <td class="cell-device">{{ item.device?.name || 'Unknown' }}</td>
            <td>{{ item.rule?.name || 'N/A' }}</td>

            <td class="text-center">
              <span class="badge bg-light text-dark border fw-normal px-2">
                {{ item.device?.room?.name || '-' }}
              </span>
            </td>

            <td class="text-center fw-bold text-primary">
              <span v-if="item.rule?.condition_type === 'EXACT'">= {{ item.rule?.min_value }}</span>
              <span v-else-if="item.rule?.condition_type === 'BTW'">
                {{ item.rule?.min_value }} - {{ item.rule?.max_value }}
              </span>
              <span v-else-if="item.rule?.condition_type === 'MT'">&gt; {{ item.rule?.min_value }}</span>
              <span v-else-if="item.rule?.condition_type === 'MTE'">&ge; {{ item.rule?.min_value }}</span>
              <span v-else-if="item.rule?.condition_type === 'LT'">
                &lt; {{ item.rule?.max_value || item.rule?.min_value }}
              </span>
              <span v-else-if="item.rule?.condition_type === 'LTE'">
                &le; {{ item.rule?.max_value || item.rule?.min_value }}
              </span>
              <span v-else>-</span>
            </td>

            <td class="text-center cell-value" :class="item.event_type === 'TRIGGER' ? 'text-danger' : 'text-success'">
              {{ item.value }}
            </td>

            <td class="text-center">
              <span v-if="item.event_type === 'TRIGGER'" class="badge event-badge bg-danger-soft text-danger">
                <i class="fas fa-triangle-exclamation me-1"></i>{{ locale.t('TRIGGER') }}
              </span>
              <span v-else class="badge event-badge bg-success-soft text-success">
                <i class="fas fa-circle-check me-1"></i>{{ locale.t('RECOVERY') }}
              </span>
            </td>

            <td class="text-center">
              <span v-if="item.event_type === 'TRIGGER' && item.duration_sec != null"
                    class="badge event-badge bg-warning text-dark">
                {{ formatDuration(item.duration_sec) }}
              </span>
              <span v-else class="text-muted">—</span>
            </td>
            <td class="cell-time">{{ formatDate(item.created_at) }}</td>
            <td class="text-end">
              <a href="#" @click.prevent="openChart(item)" class="chart-link text-decoration-none">
                <i class="fas fa-chart-line me-1"></i>{{ locale.t('View Chart') }}
              </a>
            </td>
          </tr>

          <tr v-else>
            <td colspan="9" class="text-center py-5">
              <div class="py-4">
                <i class="fas fa-database fs-1 text-muted opacity-50"></i>
                <p class="text-muted mt-2">{{ locale.t('No alarm history found in selected date range') }}</p>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <div v-if="filteredHistory.length > 0" class="d-flex flex-column flex-md-row justify-content-between align-items-center mt-4 gap-3 px-2">
      <div class="text-muted small">
        {{ locale.t('Showing') }} <strong>{{ startIndex + 1 }}</strong> {{ locale.t('to') }} <strong>{{ Math.min(endIndex, filteredHistory.length) }}</strong> {{ locale.t('of') }} <strong>{{ filteredHistory.length }}</strong> {{ locale.t('entries') }}
      </div>
      
      <nav aria-label="Page navigation">
        <ul class="pagination pagination-sm mb-0 custom-pagination">
          <li class="page-item" :class="{ disabled: currentPage === 1 }">
            <button class="page-link" :aria-label="locale.t('First page')" @click="currentPage = 1"><i class="fas fa-angles-left"></i></button>
          </li>

          <li class="page-item" :class="{ disabled: currentPage === 1 }">
            <button class="page-link" :aria-label="locale.t('Previous page')" @click="currentPage = Math.max(1, currentPage - 1)"><i class="fas fa-angle-left"></i></button>
          </li>

          <li v-if="visiblePages[0] > 1" class="page-item disabled">
            <span class="page-link">...</span>
          </li>

          <li v-for="page in visiblePages" :key="page" class="page-item" :class="{ active: currentPage === page }">
            <button class="page-link fw-bold" @click="currentPage = page">{{ page }}</button>
          </li>

          <li v-if="visiblePages[visiblePages.length - 1] < totalPages" class="page-item disabled">
            <span class="page-link">...</span>
          </li>

          <li class="page-item" :class="{ disabled: currentPage === totalPages }">
            <button class="page-link" :aria-label="locale.t('Next page')" @click="currentPage = Math.min(totalPages, currentPage + 1)"><i class="fas fa-angle-right"></i></button>
          </li>

          <li class="page-item" :class="{ disabled: currentPage === totalPages }">
            <button class="page-link" :aria-label="locale.t('Last page')" @click="currentPage = totalPages"><i class="fas fa-angles-right"></i></button>
          </li>
        </ul>
      </nav>
    </div>

    <div v-if="showChart" class="modal fade show d-block modal-backdrop-custom" tabindex="-1">
      <div class="modal-dialog modal-xl modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
          <div class="modal-header modal-header-custom modal-header-light">
            <h5 class="modal-title modal-title-custom fw-bold">
              <i class="fas fa-chart-line modal-icon-custom me-2"></i>กราฟประวัติเหตุการณ์: {{ selectedDevice?.label }}
            </h5>
            <button type="button" class="btn-close" @click="closeChart"></button>
          </div>
          <div class="modal-body p-0">
            <div class="p-4">
              <Chart
                v-if="selectedDevice"
                :device="selectedDevice"
                :initial-start="chartStartDate"
                :initial-end="chartEndDate"
                :alarm-time="selectedAlarmTime" 
                :event-type="selectedEventType"
              />
            </div>
          </div>
          <div class="modal-footer bg-light border-0">
            <button type="button" class="btn btn-secondary px-4" @click="closeChart">ปิดหน้าต่าง</button>
          </div>
        </div>
      </div>
    </div>

  </div>
</template>

<script>
import { BASE_API, authH } from '../services/api';
import { showAlert } from '../utils/swalHelper'
import Chart from './Chart.vue'
import AlarmHistoryChart from '../components/chart/AlarmHistoryChart.vue'

export default {
  components: { Chart, AlarmHistoryChart },
  
  inject: ['locale'],
  
  props: {
    devices: { type: Array, default: () => [] },
    userRole: { type: String, default: '' },
    allowedRoomIds: { type: Array, default: null },
    canExport: { type: Boolean, default: false },
  },
  data() {
    return {
      history: [],
      loading: false,
      showChart: false,
      selectedDevice: null,
      chartStartDate: null,
      chartEndDate: null,
      selectedAlarmTime: null,
      selectedEventType: null,
      currentPage: 1,
      itemsPerPage: 20,
      rooms: [],
      downtimeSummary: {
        total_downtime_sec: 0,
        total_alarms: 0,
        avg_mttr: 0,
        affected_devices: 0
      },
      top5: [],
      filter: {
        deviceName: "",
        room: "",
        startDate: new Date().toISOString().split('T')[0],
        endDate: new Date().toISOString().split('T')[0],
      }
    }
  },

  computed: {
    summaryCards() {
      const t = this.locale.t;
      const s = this.downtimeSummary;
      const num = (v) => Number(v).toLocaleString('en-US', { maximumFractionDigits: 1 });
      return [
        { key: 'stat-danger', icon: 'fas fa-clock-rotate-left', title: t('Total Downtime'), value: num(s.total_downtime_sec / 60), unit: t('min') },
        { key: 'stat-warning', icon: 'fas fa-triangle-exclamation', title: t('Total Alarms'), value: num(s.total_alarms), unit: t('times') },
        { key: 'stat-info', icon: 'fas fa-screwdriver-wrench', title: t('Average repair time (MTTR)'), value: num(s.avg_mttr), unit: t('min') },
        { key: 'stat-primary', icon: 'fas fa-microchip', title: t('Affected Devices'), value: num(s.affected_devices), unit: t('items') },
      ];
    },
   filteredHistory() {
      let result = this.history;

      if (this.allowedRoomIds !== null) {
        result = result.filter(item => {
          const roomId = item.device?.room?.id
          return roomId != null && this.allowedRoomIds.some(id => Number(id) === Number(roomId))
        });
      }

      if (this.filter.deviceName) {
        const search = this.filter.deviceName.toLowerCase();
        result = result.filter(item => {
          const deviceName = item.device?.name || '';
          return deviceName.toLowerCase().includes(search);
        });
      }

      if (this.filter.room) {
        result = result.filter(item => {
          const currentRoomName = item.device?.room?.name || item.device?.room_name;
          return currentRoomName === this.filter.room;
        });
      }

      return result;
    },
    totalPages() {
      return Math.ceil(this.filteredHistory.length / this.itemsPerPage) || 1;
    },
    startIndex() {
      return (this.currentPage - 1) * this.itemsPerPage;
    },
    endIndex() {
      return this.startIndex + this.itemsPerPage;
    },
    paginatedHistory() {
      return this.filteredHistory.slice(this.startIndex, this.endIndex);
    },
    visiblePages() {
      const range = 2; // Show 2 pages before and after current
      let start = Math.max(1, this.currentPage - range);
      let end = Math.min(this.totalPages, this.currentPage + range);
      
      // Adjust if at start or end of the list
      if (this.currentPage <= range) {
        end = Math.min(this.totalPages, range * 2 + 1);
      } else if (this.currentPage > this.totalPages - range) {
        start = Math.max(1, this.totalPages - range * 2);
      }

      const pages = [];
      for (let i = start; i <= end; i++) pages.push(i);
      return pages;
    }
  },

  watch: {
    // เปลี่ยน Filter แล้วผลลัพธ์น้อยลง → กลับไปหน้า 1 ไม่ให้ตารางว่าง
    filteredHistory() {
      this.currentPage = 1;
    }
  },

  mounted() {
    this.fetchHistory()
    this.loadRooms()
  },

  methods: {
    async fetchHistory() {
      this.loading = true;
      this.currentPage = 1;

      try {
        const url = `${BASE_API}/api/events/all?start=${this.filter.startDate}&end=${this.filter.endDate}`;
        const res = await fetch(url, { headers: { ...authH() } });
        if (!res.ok) throw new Error('API Error');
        this.history = await res.json();
        this.fetchDowntimeSummary();
      } catch (err) {
        console.error("Fetch history error:", err);
      } finally {
        this.loading = false;
      }
    },

    openChart(item) {
      const addressId = item.rule?.address_id || item.address_id;
      const foundAddress = this.devices.find(d => {
        const val = d._custom?.value || d;
        return Number(val.address_id) === Number(addressId);
      });

      if (!foundAddress) {
        showAlert(
          this.locale.current === 'th' ? 'ไม่พบข้อมูล' : 'Not found',
          this.locale.current === 'th' ? 'ไม่พบข้อมูล Device ในระบบปัจจุบัน' : 'This device is no longer in the system',
          'warning'
        );
        return;
      }

      const device = foundAddress._custom?.value || foundAddress;
      const eventTime = new Date(item.created_at);
      const offsetMs = Number(device.refresh_rate_ms || 1000) * 20;

      this.selectedDevice = device;
      this.chartStartDate = this.formatLocalDateTime(new Date(eventTime.getTime() - offsetMs));
      this.chartEndDate   = this.formatLocalDateTime(new Date(eventTime.getTime() + offsetMs));
      this.selectedAlarmTime = item.created_at;
      this.selectedEventType = item.event_type;
      this.showChart = true;
    },

    formatLocalDateTime(date) {
      const pad = (n) => String(n).padStart(2, '0');
      return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
    },

    closeChart() {
      this.showChart = false;
      this.selectedDevice = null;
    },

    formatDate(dateStr) {
      if (!dateStr) return "-";
      return new Date(dateStr).toLocaleString('th-TH', {
        year: 'numeric', month: '2-digit', day: '2-digit',
        hour: '2-digit', minute: '2-digit', second: '2-digit'
      });
    },

    fetchDowntimeSummary() {
      const now        = new Date()
      const triggers   = this.history.filter(e => e.event_type === 'TRIGGER')
      // backend บันทึกเป็น 'RECOVER' (เดิมหา 'RECOVERY' → จับคู่ไม่ได้เลย เวลาหยุดนับถึงปัจจุบัน และ MTTR เป็น 0)
      const recoveries = this.history.filter(e => ['RECOVER', 'RECOVERY'].includes(e.event_type))

      // group by alarm_rule_id (ตรงกับ backend) ถ้าไม่มีให้ fallback address_id
      const getKey = e => e.alarm_rule_id ?? e.address_id

      const pairs = triggers.map(trg => {
        const rec = recoveries
          .filter(r =>
            getKey(r) === getKey(trg) &&
            new Date(r.created_at) > new Date(trg.created_at)
          )
          .sort((a, b) => new Date(a.created_at) - new Date(b.created_at))[0]

        const triggerTime = new Date(trg.created_at)
        const endMs = rec ? new Date(rec.created_at) : now  // unresolved → นับถึง now
        const diffMs = endMs - triggerTime

        return {
          address_id:   trg.address_id,
          device_name:  trg.device?.name,
          room_name:    trg.device?.room?.name,
          trigger_at:   trg.created_at,
          resolved:     !!rec,
          duration_sec: Math.floor(diffMs / 1000),
          duration_min: (diffMs / 60000).toFixed(1)
        }
      })

      this.downtimeSummary = {
        total_downtime_sec: pairs.reduce((s, p) => s + (p.duration_sec || 0), 0),
        total_alarms:       triggers.length,
        avg_mttr:           (() => {
                              const res = pairs.filter(p => p.resolved)
                              return res.length
                                ? (res.reduce((s, p) => s + parseFloat(p.duration_min), 0) / res.length).toFixed(1)
                                : 0
                            })(),
        affected_devices:   new Set(triggers.map(t => t.address_id)).size,
      }

      const byDevice = {}
      pairs.forEach(p => {
        if (!byDevice[p.address_id]) {
          byDevice[p.address_id] = { device_name: p.device_name, room_name: p.room_name, total_sec: 0, count: 0 }
        }
        byDevice[p.address_id].total_sec += (p.duration_sec || 0)
        byDevice[p.address_id].count++
      })
      this.top5 = Object.values(byDevice)
        .sort((a, b) => b.total_sec - a.total_sec)
        .slice(0, 5)

      this.history = this.history.map(item => {
        if (item.event_type !== 'TRIGGER') return item
        const pair = pairs.find(p =>
          p.address_id === item.address_id &&
          p.trigger_at === item.created_at
        )
        return { ...item, duration_min: pair?.duration_min || null, duration_sec: pair?.duration_sec ?? null }
      })
    },

    formatDuration(sec) {
      if (sec == null) return '—'
      if (sec < 60) return `${sec} วิ`
      const m = Math.floor(sec / 60)
      const s = sec % 60
      return s > 0 ? `${m} นาที ${s} วิ` : `${m} นาที`
    },

    exportCSV() {
      const headers = ['Device Name', 'Alarm Name', 'Room', 'Event Type', 'Value', 'Duration (min)', 'Timestamp']
      const rows = this.filteredHistory.map(item => [
        item.device?.name || '',
        item.rule?.name || '',
        item.device?.room?.name || '',
        item.event_type || '',
        item.value ?? '',
        item.duration_min ?? '',
        this.formatDate(item.created_at)
      ])
      const csv = [headers, ...rows].map(r => r.map(v => `"${String(v).replace(/"/g, '""')}"`).join(',')).join('\n')
      const blob = new Blob(['﻿' + csv], { type: 'text/csv;charset=utf-8;' })
      const url = URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `alarm-history-${this.filter.startDate}-${this.filter.endDate}.csv`
      a.click()
      URL.revokeObjectURL(url)
    },

    async loadRooms() {
      try {
        const res = await fetch(`${BASE_API}/api/rooms`, { headers: { ...authH() } });
        if (!res.ok) throw new Error('Failed to load rooms');
        const data = await res.json();
        const allRooms = data.data || [];
        this.rooms = this.allowedRoomIds !== null
          ? allRooms.filter(r => this.allowedRoomIds.some(id => Number(id) === Number(r.id)))
          : allRooms;
      } catch (err) {
        console.error("Load rooms error:", err);
        await showAlert(
          this.locale.current === 'th' ? 'ข้อผิดพลาด' : 'Error',
          this.locale.current === 'th' ? 'โหลดรายชื่อห้องไม่สำเร็จ' : 'Failed to load rooms',
          'error'
        );
      }
    }
  }
}
</script>

<style scoped>
.section-label {
  font-size: 0.95rem;
  font-weight: 600;
  color: #3f5f80;
  display: flex;
  align-items: center;
  gap: 4px;
}
.section-label::after {
  content: '';
  flex: 1;
  height: 1px;
  background: #d0e4f7;
  margin-left: 8px;
}

/* ===== ตัวกรอง ===== */
.filter-bar {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  gap: 12px;
  padding: 16px;
  background: #ffffff;
  border: 1px solid #d0e4f7;
  border-radius: 12px;
}

.filter-field {
  display: flex;
  flex-direction: column;
  gap: 4px;
  flex: 1 1 160px;
}

.filter-field-wide { flex: 2 1 220px; }

.filter-field > span {
  font-size: 0.85rem;
  font-weight: 500;
  color: #3f5f80;
}

.filter-field .form-control,
.filter-field .form-select,
.filter-actions .btn {
  height: 42px;
  font-size: 0.95rem;
}

.filter-field .form-control,
.filter-field .form-select {
  border-color: #b8d0e8;
  color: #1a3a5c;
}

.filter-actions {
  display: flex;
  gap: 8px;
}

.filter-actions .btn { padding: 0 1.25rem; white-space: nowrap; }

/* ===== การ์ดสรุป ===== */
.stat-card {
  display: flex;
  flex-direction: row;
  align-items: center;
  gap: 14px;
  padding: 16px 18px;
  border: 1px solid #d0e4f7;
}

.stat-icon {
  flex: none;
  width: 44px;
  height: 44px;
  border-radius: 11px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.1rem;
}

.stat-danger  .stat-icon { background: #fdeaea; color: #c93838; }
.stat-warning .stat-icon { background: #fdf1e0; color: #b35c00; }
.stat-info    .stat-icon { background: #e2f4fa; color: #0b7285; }
.stat-primary .stat-icon { background: #e4effb; color: #2a7ad4; }

.stat-body { min-width: 0; }

.stat-title {
  font-size: 0.9rem;
  color: #3f5f80;
}

.stat-number {
  line-height: 1.2;
  color: #1a3a5c;
}

.stat-unit {
  margin-left: 6px;
  font-size: 0.9rem;
  color: #5a7a99;
}

/* ===== ตาราง Alarm ===== */
.alarm-table-wrap {
  position: relative; /* ให้ .visually-hidden ในหัวตารางอยู่ในกรอบนี้ ไม่ดันหน้าจอให้ล้น */
  overflow-x: auto; /* จอแคบเลื่อนซ้ายขวาได้ ไม่ตัดคอลัมน์ทิ้ง */
  background: #ffffff;
  border: 1px solid #d0e4f7;
  border-radius: 12px;
}

.alarm-table {
  table-layout: auto;
  min-width: 1000px;
  border: none;
  border-radius: 0;
}

.alarm-table thead.table-blue th {
  padding: 0.85rem 0.9rem;
  font-size: 0.85rem;
  letter-spacing: 0;
  text-transform: none;
}

.alarm-table tbody td {
  padding: 0.75rem 0.9rem;
  font-size: 0.9rem;
  color: #1a3a5c;
}

.alarm-table thead.table-blue th:first-child,
.alarm-table tbody td:first-child { padding-left: 1.25rem; }

.cell-device { font-weight: 600; }
.cell-value  { font-size: 1.05rem !important; font-weight: 600; }
.cell-time   { color: #3f5f80 !important; }

.event-badge {
  padding: 0.45em 0.8em;
  font-size: 0.8rem;
  border-radius: 10px;
}

.alarm-table .text-danger  { color: #a32626 !important; }
.alarm-table .text-success { color: #0d6b47 !important; }

.chart-link {
  color: #1a60b0;
  font-weight: 500;
}

@media (max-width: 575px) {
  .filter-actions { flex: 1 1 100%; }
  .filter-actions .btn { flex: 1; }
  .stat-card { flex-direction: column; align-items: flex-start; gap: 8px; padding: 14px; }
}

.rank-badge {
  width: 28px;
  height: 28px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 700;
  font-size: 0.85rem;
  flex-shrink: 0;
}
.rank-1    { background: #fef2f2; color: #ef4444; border: 2px solid #ef4444; }
.rank-2    { background: #fffbeb; color: #d97706; border: 2px solid #f59e0b; }
.rank-3    { background: #f0f9ff; color: #0284c7; border: 2px solid #0ea5e9; }
.rank-other { background: #f8fafc; color: #64748b; border: 2px solid #cbd5e1; }
</style>