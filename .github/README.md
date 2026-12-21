# PLC Dashboard

เว็บสำหรับเฝ้าดูและสั่งงานเครื่องจักรผ่าน PLC (Mitsubishi FX5U / Modbus TCP) แบบ real-time
มีแจ้งเตือน, OEE และกราฟย้อนหลัง ใช้ได้ทั้งภาษาไทยและอังกฤษ

![หน้าแดชบอร์ด](../docs/images/dashboard.png)

## ทำอะไรได้บ้าง

- **แดชบอร์ด** — การ์ดแสดงค่าจาก PLC แบบ ON/OFF, ตัวเลข, เกจ และระดับ จัดลำดับและเพิ่ม/ลบการ์ดได้เอง
- **ควบคุม** — วางปุ่ม ไฟสถานะ และค่าต่าง ๆ ลงบนรูปเครื่องจักร กดสั่งงาน PLC ได้จากหน้าจอ
- **OEE** — คำนวณ Availability × Performance × Quality ตามเวลาทำงานและยอดผลิต
- **ประวัติแจ้งเตือน** — ดูและค้นหา Alarm ย้อนหลัง, กราฟแนวโน้ม, Export และแจ้งเตือนทางอีเมล
- **ตั้งค่า** — อุปกรณ์, PLC address, ผลิตภัณฑ์, พนักงาน, ช่วงเวลาทำงาน และ PLC Debug
- **จำลอง** — สุ่มค่าในหน้าเว็บเพื่อทดสอบหรือสาธิต โดยไม่ต้องต่อ PLC จริง

## หน้าจอ

รูปทั้งหมดแคปตอนต่อ PLC (จำลองผ่าน Modbus TCP) ขณะไลน์เดินงาน

| เข้าสู่ระบบ | แดชบอร์ด — กราฟย้อนหลัง |
| :---: | :---: |
| ![หน้าเข้าสู่ระบบ](../docs/images/login.png) | ![กราฟย้อนหลังของการ์ด](../docs/images/dashboard-chart.png) |
| **OEE** | **OEE — เวลาและยอดผลิต** |
| ![หน้า OEE](../docs/images/oee.png) | ![รายละเอียด OEE](../docs/images/oee-detail.png) |
| **ประวัติแจ้งเตือน** | **ควบคุม** |
| ![หน้าประวัติแจ้งเตือน](../docs/images/alarm-history.png) | ![หน้าควบคุม](../docs/images/control.png) |
| **จำลอง** | **ตั้งค่า — ประเภทและห้อง** |
| ![หน้าจำลอง](../docs/images/demo.png) | ![ตั้งค่าประเภทอุปกรณ์และห้อง](../docs/images/setting.png) |
| **ตั้งค่า — ผลิตภัณฑ์** | **ตั้งค่า — อุปกรณ์** |
| ![ตั้งค่าผลิตภัณฑ์](../docs/images/setting-product.png) | ![ตั้งค่าอุปกรณ์](../docs/images/setting-device.png) |
| **ตั้งค่า — พนักงาน** | **ตั้งค่า — ช่วงเวลาทำงาน** |
| ![ตั้งค่าพนักงาน](../docs/images/setting-employee.png) | ![ตั้งค่าช่วงเวลาทำงาน](../docs/images/setting-time.png) |

## เริ่มใช้งานบนเครื่อง

ต้องมี **Node.js 20.19 ขึ้นไป** และ **PostgreSQL** ที่รันอยู่บน `127.0.0.1`

```bash
npm install          # ติดตั้งทั้ง frontend และ backend
npm run dev:setup    # สร้าง backend/.env.development (ถ้ายังไม่มี) แล้ว migrate ฐานข้อมูล
npm run seed:dev     # ใส่ข้อมูลตัวอย่าง (เฉพาะฐานข้อมูลใหม่)
npm run dev          # เปิด backend :3001 และหน้าเว็บ http://localhost:5173
```

ล็อกอินด้วย `superadmin@example.com` รหัสผ่านตาม `SEED_SUPERADMIN_PASSWORD` ใน `backend/.env.development`
ถ้ายังไม่ได้ต่อ PLC ให้เปิดหน้า **จำลอง** เพื่อดูการ์ดมีค่าเปลี่ยนไปมา

| คำสั่ง | ทำอะไร |
| :--- | :--- |
| `npm run dev` | เปิด backend + หน้าเว็บพร้อมกัน |
| `npm test` | unit test (Vitest) |
| `npm run test:e2e` | e2e test (Playwright) |
| `npm run build` | build หน้าเว็บไปที่ `frontend/dist` |

## โครงสร้าง

```
frontend/          หน้าเว็บ (Vue 3 + Vite)
  src/views/         หน้าแต่ละหน้า
  src/components/    ส่วนประกอบที่ใช้ร่วมกัน (กราฟ, ผังเครื่องจักร, ตั้งค่า)
  src/services/      เรียก API (api.js)
  src/utils/         ฟังก์ชันทั่วไป
  src/assets/        CSS
  src/locales/       ภาษาไทย / อังกฤษ
  e2e/               e2e test (Playwright)
backend/           API (Express + Sequelize + PostgreSQL)
  src/routes/ → controllers/ → services/ → repositories/ → models/
  src/middlewares/   ตรวจ login, สิทธิ์, บริษัท
  src/plc/           ตัวอ่าน PLC (plcPoller.js)
  src/jobs/          งานตั้งเวลา (สรุป OEE, ลบ log เก่า)
  src/database/      migrations และ seeders
  src/config/        ตั้งค่าฐานข้อมูล
  scripts/           สคริปต์ช่วย (dev-setup)
docs/              เอกสาร, ฐานข้อมูลตั้งต้น, รูปหน้าจอ
tools/             โปรแกรม PLC จำลอง (GX Works3)
```

## เอกสารเพิ่มเติม

- [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) — ระบบทำงานยังไง ข้อมูลไหลจาก PLC ถึงหน้าเว็บ
- [docs/CONVENTIONS.md](../docs/CONVENTIONS.md) — กติกาการเขียนโค้ด อ่านก่อนแก้
- [docs/KNOWN_ISSUES.md](../docs/KNOWN_ISSUES.md) — ปัญหาที่รู้แล้วและเหตุผลที่ตัดสินใจแบบนั้น
- [docs/api_endpoints.csv](../docs/api_endpoints.csv) — รายการ API ทั้งหมด
- [docs/database/](../docs/database/) — ฐานข้อมูลตั้งต้นทั้งก้อน (3 บริษัท, ไม่มี log) นำเข้าฐานว่างด้วย
  `psql -d <ฐานใหม่> -f docs/database/plc_2026-12-21.sql` รหัสผ่านของบัญชีไม่อยู่ใน repo ขอจากผู้ดูแล
- [docs/demo/](../docs/demo/) — ข้อมูลตัวอย่าง (บริษัท "โรงงานตัวอย่าง") นำเข้าด้วย `psql` วิธีใช้อยู่หัวไฟล์
- [docs/sales/](../docs/sales/) — เอกสารเสนอขาย (PDF)
- [tools/plc-simulator/](../tools/plc-simulator/) — โปรแกรม GX Works3 (FX5U) จำลองค่าให้เครื่องของแต่ละบริษัท
  - `siam-precision-parts.gx3` — บจก. สยามพรีซิชั่นพาร์ท
  - `thai-motor-assembly.gx3` — บจก. ไทยมอเตอร์แอสเซมบลี (D10–D18, M0–M4)
