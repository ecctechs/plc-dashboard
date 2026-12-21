# Known Issues

> จาก Deep Discovery 16/11/2026 — วิเคราะห์จากโค้ด ยังไม่ได้รันยืนยันทุกข้อ
> สถานะ: `open` / `confirmed` / `fixed` / `wontfix` — อัปเดตเมื่อแก้

## Security
| ID | ปัญหา | ที่อยู่ | สถานะ |
|---|---|---|---|
| S1 | SMTP credentials จริงเป็น hardcoded fallback และอยู่ใน git history — ต้อง rotate password แล้วลบ fallback | `backend/src/services/email.service.js` | fixed 18/11/69 — ลบ fallback แล้ว **ยังต้อง rotate password จริง** (ยังอยู่ใน git history) |
| S2 | JWT secret มี fallback ค่าคงที่ และไม่อยู่ใน `.env.example` → ถ้าไม่ตั้ง ปลอม token `super_admin` ได้ | `backend/src/middlewares/auth.middleware.js`, `backend/src/controllers/auth.controller.js` | fixed 18/11/69 — `backend/src/config/jwt.js` ไม่มี JWT_SECRET = server ไม่เริ่ม |
| S3 | ไม่ตรวจ `company_id` (cross-tenant): update/delete dashboard card, create interaction element, level/number config | `dashboard.service.js`, `interactionLayout.service.js`, `deviceLevelConfig/deviceNumberConfig.controller.js` | fixed 27/11/69 — `backend/src/services/ownership.service.js` |
| S4 | `/api/plc/write` เขียน address ใดก็ได้ ไม่ผูกกับ address/ห้องที่ user มีสิทธิ์ ไม่มี audit log | `backend/src/controllers/plc.controller.js` | partial 14/12/69 — มีประวัติการสั่งแล้ว (`plc_write_logs`, `services/plcWriteLog.service.js`); การจำกัดสิทธิ์ราย address ยังรอยืนยัน |
| S5 | Seeder มีรหัสผ่าน default — ต้องเปลี่ยนหลัง seed ทุกครั้ง | `backend/src/database/seeders/*` | fixed 14/12/69 — `config/seedPassword.js` (production ต้องตั้ง `SEED_*_PASSWORD`) + หน้า Login กรอกบัญชีทดสอบเฉพาะโหมด dev (เดิมกรอกรหัส super admin ให้ในเว็บจริง) |

## Correctness
| ID | ปัญหา | ที่อยู่ | สถานะ |
|---|---|---|---|
| C1 | `logDowntimeEvent(deviceId, 'START', rule.name, addressId)` ส่ง argument ผิดตำแหน่ง (signature: `deviceId, eventType, companyId, reason, addressId`) → query error → transaction rollback → alarm severity error/critical ไม่ถูกบันทึก/ไม่ส่ง email; error ถูกกลืนด้วย `.catch(() => {})` | `backend/src/services/alarm.service.js` (2 จุด), `backend/src/plc/plcPoller.js` pollGroup | fixed 18/11/69 — ส่ง companyId ถูกตำแหน่ง และ log error แทนการกลืน |
| C2 | Modbus mapping: X/Y ใช้ coil เดียวกัน, X ควรใช้ discrete input (FC02), X/Y ของ FX5U เป็นฐาน 8, prefix ไม่รู้จักอ่าน D เงียบๆ, D อ่าน unsigned 16-bit, ไม่รองรับ 32-bit | `backend/src/plc/plcPoller.js` `parsePlcAddress`, `readModbusValue` | open — ต้องยืนยันกับ GX Works3 |
| C3 | OEE baseline ใช้ยอด *รายวัน* ของเมื่อวานลบจาก counter *สะสม* → ยอดเกินจริงตั้งแต่วันที่ 3; ไม่มี snapshot = baseline 0 | `backend/src/services/oee.service.js` `getTodayOutput` | fixed 04/12/69 — snapshot เก็บตัวนับสะสม (`counter_output/counter_reject`), ฐาน = snapshot ล่าสุดก่อนวันนี้ (แถวเก่าย้อนคำนวณจากยอดรายวัน), ตัวนับถูกรีเซ็ตนับใหม่ — ยอดย้อนหลังที่บันทึกผิดไปแล้วยังไม่แก้ (รอตัดสินใจ) |
| C4 | Cron ไม่กำหนด timezone; production ลบ 7 ชม. แบบ hardcode | `backend/src/jobs/*.js`, `backend/src/services/device.service.js` `getLogsByAddressAndDate` | fixed 02/12/69 — `src/server.js` ตั้ง TZ จาก `APP_TIMEZONE` (default Asia/Bangkok), ลบการลบ 7 ชม. |
| C5 | นับยอดแบบ sampling 1s (pulse < 1s หาย); ใช้ address ของ `products[0]` และบริษัทเดียว แต่ poll address ทุกบริษัทไปที่ PLC ตัวเดียว | `backend/src/plc/plcPoller.js` | open |
| C6 | `duration_sec` ของ alarm ไม่ถูกใช้ (ไม่มี debounce) | `alarm.service.js` | wontfix 14/12/69 — หน้าตั้งค่าไม่มีช่องกรอก ส่ง 0 เสมอ จึงไม่เกิดในการใช้งานจริง; ทำต้องเพิ่มช่องใหม่ = ฟีเจอร์ใหม่ |
| C7 | Dashboard cards อ่านทั้งบริษัท แต่ position/duplicate check เป็นราย user | `dashboard.repository.js`, `dashboard.controller.js` | fixed 14/12/69 — ลำดับ/เรียงใหม่ใช้ `company_id` (controller + repository) |

## Performance / Stability
| ID | ปัญหา | สถานะ |
|---|---|---|
| P1 | `processAlarms` query DB ทุก address ทุกรอบ, fire-and-forget ไม่จำกัด concurrency → อาจ TRIGGER ซ้ำเมื่อ DB ช้า | fixed 03/12/69 (TRIGGER ซ้ำ) — `alarm.service.js` ข้ามรอบที่ address เดิมยังตรวจไม่เสร็จ; เรื่อง query ทุกรอบยัง open |
| P2 | ทุก browser query join หนักทุก 2s + chart poll แยก + Oee 3 timers | partial 14/12/69 — Dashboard / OEE หยุดดึงข้อมูลตอนแท็บถูกซ่อน; วัด API การ์ด ~7ms / 39KB ยังไม่ต้องรื้อ |
| P3 | เขียน log ทุกรอบแม้ PLC offline; retention ปิดเป็น default | wontfix 14/12/69 — Log status 0 ใช้แสดงไฟหลุดและกราฟการเชื่อมต่อ; คุมขนาดด้วย `LOG_RETENTION_DAYS` บน server |
| P4 | API + poller + cron ใน process เดียว — scale หลาย instance ไม่ได้ (Modbus ซ้อน) | open (ยอมรับได้ตอนนี้) |
| P5 | ข้อความ buffer overflow คำนวณจำนวนผิด | fixed 18/11/69 |

## Maintainability
- ~~Dead code / deps: `src/views/Register.vue`, `src/im`, `backend/poll.js`, deps `axios`, `nodes7`, `modbus-serial`~~ — ลบแล้ว 18/12/69 (branch `restructure`)
- Frontend ให้ role `admin` full access แต่ backend bypass เฉพาะ `super_admin` — fixed 14/12/69: หน้าเว็บใช้สิทธิ์ตามบทบาทเหมือน backend (`App.vue` `hasScope`)
- Error format ไม่สม่ำเสมอ (`throw {status, message}` vs `new Error`)
- ไม่มี CI / deployment script ใน repo

## Open Questions
- Production backend รันที่ไหน (`.env.production` ชี้ Render แต่ PLC อยู่ LAN)?
- ตาราง Modbus device assignment จริงใน GX Works3, ใช้ T/C/32-bit หรือไม่?
- จำนวนบริษัท / PLC / address / refresh rate ที่ใช้งานจริง

## Decision Log
| วันที่ | การตัดสินใจ | เหตุผล |
|---|---|---|
| | | |
