<template>
  <div class="setting-page container-fluid mt-4">
    <div class="page-header-line mb-4">
      <h3 class="page-title">
        <i class="fas fa-gear page-title-icon me-2"></i>{{ locale.t('System Settings') }}
      </h3>
      <p class="page-title-subtitle mb-0">{{ locale.t('Manage PLC system settings') }}</p>
    </div>

    <!-- ปุ่มลัดไปแต่ละหัวข้อ (หน้านี้ยาว) -->
    <nav class="setting-nav mb-4" :aria-label="locale.t('System Settings')">
      <button
        v-for="s in sections"
        :key="s.id"
        type="button"
        class="setting-nav-item"
        @click="goTo(s.id)"
      >
        <i :class="['fas', s.icon]"></i>{{ locale.t(s.label) }}
      </button>
    </nav>

    <!-- Section 1: Type + Room (70% + 30%) -->
    <div id="setting-type" class="setting-anchor row g-4 mb-4">
      <div class="col-12 col-md-8">
        <TypeSetting />
      </div>
      <div class="col-12 col-md-4">
        <RoomSetting @room-updated="reloadDevices" />
      </div>
    </div>

    <!-- Section 2: Product Management (100%) -->
    <div id="setting-product" class="setting-anchor setting-section mb-4">
      <ProductSetting ref="productSetting" @edit="openProductForm" @add="openProductForm" />
    </div>

    <!-- Section 3: Device Management (100%) -->
    <div id="setting-device" class="setting-anchor setting-section mb-4">
      <DeviceSetting ref="deviceSetting" @edit="openDeviceForm" @add="openDeviceForm" />
    </div>

    <!-- Section 4: Employee Management -->
    <div id="setting-employee" class="setting-anchor setting-section mb-4">
      <EmployeeSetting />
    </div>

    <!-- Section 5: Working Time + PLC Debug (50% + 50%) -->
    <div class="row g-4">
      <div id="setting-time" class="setting-anchor col-12 col-md-12">
        <WorkingTimeForm />
      </div>
      <div id="setting-debug" class="setting-anchor col-12 col-md-12">
        <PlcDebugForm />
      </div>
    </div>


    <DeviceForm ref="deviceFormModal" @saved="onDeviceSaved" :reloadDevices="reloadDevices" />
    <ProductForm ref="productFormModal" @saved="onProductSaved" :reloadProducts="reloadProducts" />
  </div>
</template>

<script>
import TypeSetting from "../components/setting/TypeSetting.vue";
import RoomSetting from "../components/setting/RoomSetting.vue";
import ProductSetting from "../components/setting/ProductSetting.vue";
import ProductForm from "../components/setting/ProductForm.vue";
import DeviceSetting from "../components/setting/DeviceSetting.vue";
import EmployeeSetting from "../components/setting/EmployeeSetting.vue";
import WorkingTimeForm from "../components/setting/WorkingTimeForm.vue";
import PlcDebugForm from "../components/setting/PlcDebugForm.vue";
import DeviceForm from "../components/setting/DeviceForm.vue";

export default {
  name: "Setting",
  emits: ["add-device", "add-product"],

  inject: ['locale'],

  components: {
    TypeSetting,
    RoomSetting,
    ProductSetting,
    ProductForm,
    DeviceSetting,
    EmployeeSetting,
    WorkingTimeForm,
    PlcDebugForm,
    DeviceForm
  },
  data() {
    return {
      devices: [],
      products: [],
      // ปุ่มลัดด้านบน → เลื่อนไปที่ id="setting-<id>"
      sections: [
        { id: 'type', label: 'Type & Room', icon: 'fa-shapes' },
        { id: 'product', label: 'Product Setting', icon: 'fa-box' },
        { id: 'device', label: 'Device Setting', icon: 'fa-server' },
        { id: 'employee', label: 'Employee Setting', icon: 'fa-id-badge' },
        { id: 'time', label: 'Working Time', icon: 'fa-clock' },
        { id: 'debug', label: 'PLC Debug', icon: 'fa-terminal' },
      ],
    };
  },
  methods: {
    goTo(id) {
      document.getElementById(`setting-${id}`)?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    },
    openDeviceForm(device = null) {
      this.$refs.deviceFormModal.open(device);
    },
    openProductForm(product = null) {
      this.$refs.productFormModal.open(product);
    },
    reloadDevices() {
      // บันทึกเสร็จหลังผู้ใช้สลับไปหน้าอื่นแล้ว → ตารางอุปกรณ์ไม่อยู่แล้ว ไม่ต้องโหลด (เดิม error)
      this.$refs.deviceSetting?.loadDevices();
    },
    reloadProducts() {
      this.$refs.productSetting.loadProducts();
    },
    onDeviceSaved() {
      this.$emit("add-device");
    },
    onProductSaved() {
      this.$emit("add-product");
    },
    addDevice(device) {
      this.$emit("add-device", device);
    },
  },
};
</script>

<style scoped>
.setting-section {
  margin-bottom: 24px;
}

/* เว้นที่ให้แถบเมนูที่ติดอยู่ด้านบน ไม่ให้บังหัวข้อตอนเลื่อนมา */
.setting-anchor {
  scroll-margin-top: 84px;
}

@media (max-width: 1199px) {
  .setting-anchor { scroll-margin-top: 124px; }
}

/* ปุ่มลัด */
.setting-nav {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.setting-nav-item {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  min-height: 40px;
  padding: 0 14px;
  background: #ffffff;
  border: 1px solid #d0e4f7;
  border-radius: 20px;
  color: #1a3a5c;
  font-size: 0.875rem;
  font-weight: 500;
  transition: background-color 0.15s ease, border-color 0.15s ease;
}

.setting-nav-item i { color: #2a7ad4; }

.setting-nav-item:hover {
  background: #e8f2fb;
  border-color: #8bbfe0;
}

.setting-nav-item:focus-visible {
  outline: 2px solid #2a7ad4;
  outline-offset: 2px;
}

/* การ์ดแต่ละหัวข้อ ใช้ขอบ/เงาชุดเดียวกับการ์ดแดชบอร์ด */
.setting-page :deep(.card) {
  border: 1px solid #d0e4f7 !important;
  border-radius: 14px;
  box-shadow: 0 2px 8px rgba(100, 160, 220, 0.10) !important;
}

.setting-page :deep(h5) { color: #1a3a5c; }

.setting-page :deep(.plc-address-card) {
  box-shadow: none !important;
  overflow: hidden;
}

.setting-page :deep(.plc-address-header) {
  background: #eaf3fb;
  border-bottom: 1px solid #d0e4f7;
  color: #1a3a5c;
}
</style>
