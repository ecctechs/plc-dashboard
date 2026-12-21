# PLC Dashboard

เว็บสำหรับเฝ้าดูและสั่งงานเครื่องจักรผ่าน PLC (Mitsubishi FX5U / Modbus TCP) แบบ real-time
มีแจ้งเตือน, OEE และกราฟย้อนหลัง ใช้ได้ทั้งภาษาไทยและอังกฤษ

![หน้าแดชบอร์ด](docs/images/dashboard.png)

## ทำอะไรได้บ้าง

- **แดชบอร์ด** — การ์ดแสดงค่าจาก PLC แบบ ON/OFF, ตัวเลข, เกจ และระดับ จัดลำดับและเพิ่ม/ลบการ์ดได้เอง
- **ควบคุม** — วางปุ่ม ไฟสถานะ และค่าต่าง ๆ ลงบนรูปเครื่องจักร กดสั่งงาน PLC ได้จากหน้าจอ
- **OEE** — คำนวณ Availability × Performance × Quality ตามเวลาทำงานและยอดผลิต
- **ประวัติแจ้งเตือน** — ดูและค้นหา Alarm ย้อนหลัง, กราฟแนวโน้ม, Export และแจ้งเตือนทางอีเมล
- **ตั้งค่า** — อุปกรณ์, PLC address, ผลิตภัณฑ์, พนักงาน, ช่วงเวลาทำงาน และ PLC Debug
- **จำลอง** — สุ่มค่าในหน้าเว็บเพื่อทดสอบหรือสาธิต โดยไม่ต้องต่อ PLC จริง

| ควบคุม | OEE |
| :---: | :---: |
| ![หน้าควบคุม](docs/images/control.png) | ![หน้า OEE](docs/images/oee.png) |
| **ประวัติแจ้งเตือน** | **ตั้งค่า** |
| ![หน้าประวัติแจ้งเตือน](docs/images/alarm-history.png) | ![หน้าตั้งค่า](docs/images/setting.png) |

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
frontend/   Vue 3 + Vite — หน้าเว็บ
backend/    Express + Sequelize + PostgreSQL — API, ตัวอ่าน PLC (plcPoller.js) และงานตั้งเวลา
docs/       เอกสารสำหรับนักพัฒนา
```

## เอกสารเพิ่มเติม

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — ระบบทำงานยังไง ข้อมูลไหลจาก PLC ถึงหน้าเว็บ
- [docs/CONVENTIONS.md](docs/CONVENTIONS.md) — กติกาการเขียนโค้ด อ่านก่อนแก้
- [docs/KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) — ปัญหาที่รู้แล้วและเหตุผลที่ตัดสินใจแบบนั้น
- [docs/api_endpoints.csv](docs/api_endpoints.csv) — รายการ API ทั้งหมด
