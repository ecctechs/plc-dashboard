# แผนจัดโครงสร้างโปรเจกต์ใหม่

> สถานะ: ทำแล้วบน branch `restructure` (18/12/69) ยกเว้นข้อ 3.2 (รอผู้ใช้ยืนยัน) และการปรับ deploy — ไม่ใช้ npm workspaces: frontend / backend มี package-lock ของตัวเอง
>
> เป้าหมาย: แยก frontend / backend ให้ชัด, API ฝั่ง backend เป็นระเบียบ, ตัดไฟล์ที่ไม่ได้ใช้ — โดย **URL ทุกเส้นที่หน้าเว็บเรียกต้องเหมือนเดิม** และ `POST /api/plc/write` ไม่เปลี่ยนพฤติกรรม

---

## 1. โครงสร้างปัจจุบัน vs ที่เสนอ

### ปัจจุบัน (304 ไฟล์ใน git)
```
plc-front/
├─ .env.development / .env.production   ← ของ frontend (VITE_API_BASE_URL) แต่วางปนที่ root
├─ index.html, vite.config.js, playwright.config.js, package.json   ← frontend ที่ root
├─ src/            ← Vue app + src/__tests__
├─ public/         ← favicon + รูป 10 ไฟล์ (ไม่มีโค้ดใช้)
├─ e2e/            ← Playwright
├─ scripts/        ← dev-setup.mjs (ใช้), remove_translations.py (ใช้ครั้งเดียวจบแล้ว)
├─ api_endpoints.csv, TEST_SCENARIOS.md, README.md, CLAUDE.md
├─ docs/
└─ backend/
   ├─ src/app.js, src/server.js, src/services/{alarm,email}.service.js   ← services แยกอยู่ 2 ที่
   ├─ routes/ (19)  controllers/ (21)  services/ (24)  repositories/ (21)
   ├─ models/ (28)  migrations/ (38)  seeders/ (4)  middleware/ (3)  jobs/ (3)  config/ (3)
   ├─ plcPoller.js, poll.js, test-email.js, POSTMAN_EXAMPLES.md
   └─ scripts/run-oee-now.js
```
ปัญหาหลัก: เปิด root มาแล้วแยกไม่ออกว่าไฟล์ไหนของ frontend, `.env.*` ที่ root เป็นของ frontend แต่ backend ก็มี `.env.*` ของตัวเอง, services อยู่ 2 ที่, ชื่อไฟล์ไม่สม่ำเสมอ (`.route.js` / `.routes.js`, `.repo.js` / `.repository.js`), route ที่เกี่ยวกับ address แตกเป็น 3 ไฟล์

### ที่เสนอ
```
plc-front/
├─ package.json          ← npm workspaces ["frontend","backend"] + scripts รวม (dev, test, test:e2e, build)
├─ package-lock.json     ← lock เดียวทั้ง repo (ลบ backend/package-lock.json)
├─ .nvmrc, .gitignore, .gitattributes
├─ README.md, CLAUDE.md
├─ .github/  .vscode/
├─ docs/                 ← + api_endpoints.csv, TEST_SCENARIOS.md ย้ายมาอยู่ที่นี่
│
├─ frontend/
│  ├─ package.json       ← deps ของ Vue (vue, chart.js, apexcharts, ...) + vitest/playwright
│  ├─ index.html, vite.config.js, playwright.config.js
│  ├─ .env.development, .env.production   ← VITE_API_BASE_URL
│  ├─ public/vite.svg
│  ├─ src/               ← เหมือนเดิมทั้งก้อน (App.vue, views/, components/, utils/, locales/, assets/, __tests__/)
│  └─ e2e/
│
└─ backend/
   ├─ package.json, .env.example (.env.* จริงไม่อยู่ใน git เหมือนเดิม)
   ├─ src/app.js, src/server.js            ← คงที่เดิม (ไม่กระทบคำสั่ง start บน server)
   ├─ routes/index.js    ← ตาราง mount ทุก route ที่เดียว (ย้ายออกจาก app.js)
   ├─ routes/ controllers/ services/ repositories/  ← ชื่อไฟล์แบบเดียวกันทั้งหมด
   ├─ models/ migrations/ seeders/ middleware/ jobs/ config/
   ├─ plcPoller.js
   └─ scripts/ (dev-setup.mjs, run-oee-now.js, test-email.js)
```
ทำไม `backend/` คงที่: path ของ sequelize-cli (`config/config.js`, migrations, seeders), `.env.*` ที่ `src/server.js` โหลดด้วย `__dirname/..`, และคำสั่ง start บน server ไม่ต้องเปลี่ยน — ความเสี่ยง deploy ต่ำสุด ย้ายแค่ frontend อย่างเดียวก็ได้ผล "แยกชัด" แล้ว

ทางเลือก (ไม่แนะนำตอนนี้): ย้าย backend ทั้งหมดเข้า `backend/src/*` — สวยกว่าแต่ต้องเพิ่ม `.sequelizerc`, แก้ require ทุกไฟล์ และเปลี่ยนคำสั่ง start บน server

---

## 2. จัดระเบียบ API ฝั่ง backend

### 2.1 ตาราง endpoint ทั้งหมด (จาก `backend/routes/*` + เทียบกับที่ frontend เรียก)

| Prefix (mount) | ไฟล์ route | Endpoint | หน้าเว็บใช้? |
|---|---|---|---|
| `/api/auth` (public) | auth.route | POST /login, PUT /change-password | ✅ |
| `/api/dashboard` (tab dashboard) | dashboard.routes | GET/POST /cards, PUT/DELETE /cards/:id | ✅ |
| `/api/oee` (tab oee) | oee.route | POST /snapshot, GET /snapshot/:product_id/history, GET /hourly-snapshot/:product_id/intraday | ✅ |
| | | POST /hourly-snapshot | ❌ (สั่งมือ/debug) |
| `/api/plc` (tab demo) | plc.route | GET /read, **POST /write** | ✅ |
| | | GET /status | ❌ |
| `/api/interaction` (tab interaction) | interactionLayout.route | GET /layouts, GET /layouts/:id, POST /elements | ✅ |
| | | POST /layouts | ❌ |
| `/api/devices` | device.route | GET /, POST /, PUT/DELETE /:id, GET /chart, GET /chart-by-alarm | ✅ |
| | | GET /:id | ❌ |
| `/api/device-types`, `/api/rooms` | deviceType.route, room.route | CRUD | ✅ (ยกเว้น GET /:id) |
| `/api/products` | product.route | CRUD, GET/PUT /plc-addresses, GET /latest-log | ✅ |
| `/api/employees` | employee.route | CRUD | ✅ |
| `/api/working-time` | workingTime.route | GET /, PUT / | ✅ |
| | | GET /planned-production, /planned-production/range, /planned-production/current | ❌ |
| `/api` | deviceAlarm.route | POST/GET /addresses/:addressId/alarms, PUT/DELETE /alarms/:alarmId, GET /alarms/events/history, GET /events/all | ✅ |
| | | GET /alarms/:alarmId, GET /alarms/events/:device_id/history | ❌ |
| `/api` | deviceNumberConfig.route | POST/PUT /addresses/:addressId/number-config | ✅ |
| | | GET /addresses/:addressId/number-config | ❌ |
| `/api` | deviceLevelConfig.route | POST/GET /addresses/:addressId/levels | ✅ |
| `/api/settings` (tab setting) | settings.route | roles CRUD, users GET/POST/PUT, PATCH /users/:id/reset-password | ✅ |
| | | /companies (super_admin), GET /roles/:id, DELETE /users/:id, PATCH /users/:id/toggle-active | ❌ |
| `/api/downtime` | downtimeLog.route | GET /:deviceId, POST /:deviceId/events | ❌ |
| `/api/downtime-products` | downtimeProduct.route | GET /:productId, POST /:productId/events | ❌ |
| `/api/users` | user.route | POST / (super_admin) | ❌ (Register.vue เรียก `/users` ไม่มี `/api` และไม่ถูก import) |
| `/api/data-retention` | dataRetention.route | DELETE /clean | ❌ |

### 2.2 ⚠️ URL ที่หน้าเว็บเรียกแต่ backend ไม่มี (บั๊กเดิม — ไม่อยู่ในงานจัดโครงสร้าง)
| หน้าเว็บเรียก | ที่ | ผล |
|---|---|---|
| `PUT /api/addresses/:id/levels` | `src/components/setting/DeviceForm.vue:481` (ตอนแก้ address ที่มีอยู่แล้วชนิด level) | 404 → `safeFetch` throw → บันทึกไม่สำเร็จ |
| `PUT /api/interaction/elements/:id` | `src/views/AddElementModal.vue:315` (แก้ element เดิม) | 404 |
| `POST /users` | `src/views/Register.vue:232` | ไฟล์ไม่ถูกใช้ (ดูข้อ 3) |

แนะนำแยกเป็นงานแก้บั๊กต่างหาก (ไม่รวมใน commit ย้ายไฟล์ เพื่อให้ "ใช้ได้เหมือนเดิม" ตรวจง่าย)

### 2.3 สิ่งที่จะจัดระเบียบ (URL ไม่เปลี่ยน)
1. **`routes/index.js`** — ย้ายบล็อก `app.use(...)` ทั้งหมดจาก `src/app.js` มาไว้ที่เดียว เรียงตามหน้า (auth → dashboard → oee → alarm → interaction → plc → setting) พร้อม comment บอก tab/permission แต่ละกลุ่ม; `app.js` เหลือแค่ json/cors/auth/tenant + `app.use(require('../routes'))`
2. **รวม route ของ address เป็นไฟล์เดียว** `routes/address.route.js` (alarms + number-config + levels ที่ mount `/api` อยู่แล้ว) — 3 ไฟล์ → 1 ไฟล์ controller ยังแยกเหมือนเดิมได้
3. **รวม downtime** `downtimeLog.route` + `downtimeProduct.route` → `routes/downtime.route.js` (mount 2 prefix เดิม) — หรือลบถ้าผู้ใช้ยืนยันว่าไม่ใช้ (ข้อ 3)
4. **ชื่อไฟล์แบบเดียว**: `*.route.js`, `*.controller.js`, `*.service.js`, `*.repo.js`
   - `dashboard.routes.js` → `dashboard.route.js`
   - `dashboard.repository.js` → `dashboard.repo.js`, `user.repository.js` → `user.repo.js`
5. **services ที่เดียว**: `backend/src/services/{alarm,email}.service.js` → `backend/services/` (แก้ require ใน `plcPoller.js` และ `alarm.service.js`)
6. **ลบ middleware ซ้ำ** ใน `settings.route.js` — `/companies` เรียก `authMiddleware.authenticate` ซ้ำทั้งที่ `app.js` authenticate ไปแล้ว (คง `authorizeRoles('super_admin')` ไว้) พฤติกรรมเท่าเดิม
7. **`docs/api_endpoints.csv`** — อัปเดตให้ตรง (ตอนนี้มี `PUT .../levels`, `PUT /interaction/elements/{x}`, `POST /users` ที่ backend ไม่มี) และเพิ่มคอลัมน์ `backend_route`
8. ไม่แตะ: `plc.route.js` / `plc.controller.js` (write), ลำดับ middleware `settingWrite` ที่ครอบ `/api/addresses`, `/api/alarms` ฯลฯ — ต้องคง prefix list เดิมทุกตัวใน `routes/index.js`

ไม่เสนอ: เปลี่ยน URL เช่น `/api/events/all` → `/api/alarms/events` เพราะต้องแก้ frontend + e2e คู่กันและไม่ได้ช่วยให้ไฟล์น้อยลง (ถ้าอยากทำ ให้เพิ่ม alias ก่อนแล้วค่อยย้ายหน้าเว็บ)

---

## 3. ไฟล์ / โค้ดที่ไม่ได้ใช้

หลักฐาน: grep `require(...)` / `import` ทั้ง `src/`, `backend/`, `e2e/`, `scripts/` (ไม่นับ node_modules)

### 3.1 ลบได้แน่ (ไม่มีที่อ้างอิง)
| ไฟล์ | หลักฐาน |
|---|---|
| `src/im` | ไฟล์ว่าง 0 byte, ไม่มีที่อ้างอิง (KNOWN_ISSUES บันทึกไว้แล้ว) |
| `src/views/Register.vue` + `src/__tests__/views/Register.test.js` | ไม่ถูก import ใน `App.vue`/ที่อื่น, เรียก `${BASE_API}/users` ซึ่งไม่มีจริง |
| `src/assets/vue.svg` | grep ไม่เจอ |
| `backend/poll.js` | wrapper `module.exports = require('./plcPoller')` — ไม่มีไฟล์ไหน require `./poll` |
| `backend/repositories/deviceLog.repo.js` | ไม่มีไฟล์ไหน require `deviceLog.repo` |
| `scripts/remove_translations.py` | สคริปต์ครั้งเดียวสำหรับตัดบล็อก translations ใน `main.js` (ทำไปแล้ว) |
| dep `axios` (root) | grep `axios` ใน `src/` ไม่เจอ |
| dep `dotenv` (root/frontend) | ไม่มีโค้ด frontend ใช้ (Vite โหลด `.env.*` เอง) |
| dep `nodes7`, `modbus-serial` (backend) | ไม่มี `require` — poller ใช้ `jsmodbus` |
| `backend/package-lock.json` | ถูกแทนด้วย lock เดียวที่ root เมื่อใช้ workspaces |

### 3.2 ต้องถามผู้ใช้ก่อน
| สิ่งที่สงสัย | เหตุผล |
|---|---|
| `public/img/*` 10 ไฟล์ (ChatGPT/Gemini/line-1..3/tpm_line/Screenshot) | ไม่มีโค้ดอ้างถึง แต่อาจเคยอัปโหลด path นี้เป็นรูป layout ใน DB (`interaction_layouts`) — ต้องเช็ค DB production ก่อน |
| `backend/test-email.js` | สคริปต์ทดสอบส่งอีเมลด้วยมือ — ย้ายไป `backend/scripts/` หรือลบ |
| `backend/scripts/run-oee-now.js` | สั่งคำนวณ OEE ย้อนหลังด้วยมือ — ยังใช้ไหม |
| `backend/POSTMAN_EXAMPLES.md` | เอกสารเก่า อาจไม่ตรง API ปัจจุบัน — ย้ายเข้า `docs/` หรือลบ |
| `TEST_SCENARIOS.md`, `docs/Test_Strategy_PLC_SCADA.docx` | เอกสารทดสอบ — ย้ายเข้า `docs/` หรือลบ |
| Endpoint ที่หน้าเว็บไม่เรียก (ตาราง 2.1 ที่มี ❌): `/api/downtime*`, `/api/users`, `/api/data-retention/clean`, `/api/settings/companies*`, `/api/working-time/planned-production*`, `GET /api/plc/status`, `POST /api/oee/hourly-snapshot`, `POST /api/interaction/layouts`, GET `/:id` ต่างๆ | อาจมีคนเรียกผ่าน Postman / เครื่องมืออื่น หรือ service ภายในใช้ฟังก์ชัน service ต่อ (เช่น downtime/planned-production ใน OEE) — ลบได้แค่ route+controller ไม่ใช่ service |
| `Demo.vue` (tab demo) | ใช้อยู่ แต่ถ้าไม่ต้องการโหมดจำลองแล้ว ลดได้อีก 1 view — **ระวัง**: permission `demo` ยังคุม `/api/plc/*` (PLC write) |
| script `dev:dock` / `migrate:dock` / `seed:dock` + config `dock` | ยังมีใครรันบน Docker ไหม |

ผลรวมโดยประมาณ: ลบแน่ ~9 ไฟล์ + 4 deps, รวม route ลดอีก ~3 ไฟล์, ถ้าผู้ใช้ยืนยันข้อ 3.2 ลดได้อีก ~15–20 ไฟล์

---

## 4. สิ่งที่ต้องแก้ตามเมื่อย้าย frontend → `frontend/`

| ไฟล์ | ต้องแก้ |
|---|---|
| root `package.json` | เหลือ `"workspaces": ["frontend","backend"]` + scripts: `dev` (concurrently `npm -w backend run dev` / `wait-on ... && npm -w frontend run dev`), `dev:web`, `dev:api`, `dev:setup` (`node backend/scripts/dev-setup.mjs`), `migrate:dev`, `seed:dev`, `build` (`npm -w frontend run build`), `test` (`npm -w frontend test`), `test:e2e`; ลบ `postinstall` (workspaces ติดตั้งให้เอง) |
| `frontend/package.json` (ใหม่) | ย้าย dependencies/devDependencies ของ Vue/Vite/Vitest/Playwright มาจาก root; `"type": "module"` |
| `backend/package.json` | เพิ่ม `"name": "plc-backend"`, `"private": true` (workspaces ต้องมีชื่อ) |
| `vite.config.js` | ลบ `watch.ignored: ["**/backend/**"]` และ `"backend/**"` ใน `test.exclude` (ไม่อยู่ใต้โฟลเดอร์แล้ว), proxy `/api` เหมือนเดิม |
| `playwright.config.js` | `testDir: "./e2e"` เหมือนเดิม (ย้ายมาพร้อมกัน); `webServer.command` ยังเป็น `npm run dev:web` ของ frontend |
| `e2e/fixtures.js` | path `node_modules/bootstrap/...` — workspaces hoist ไป root `node_modules` → ต้อง resolve ด้วย `require.resolve`/`createRequire` แทน path ตรง (ไม่งั้น e2e พัง) |
| Vitest | config อยู่ใน `vite.config.js` ที่ย้ายไปด้วย — import ใน `__tests__` เป็น relative ไม่ต้องแก้ |
| `.env.development` / `.env.production` | ย้ายไป `frontend/` (Vite อ่านจากโฟลเดอร์ที่มี `vite.config.js`); backend ใช้ `backend/.env.*` เหมือนเดิม ไม่ปน |
| `scripts/dev-setup.mjs` | ย้ายไป `backend/scripts/`; `path.resolve("backend")` → ใช้ `import.meta.dirname/..`; `npm --prefix backend` → `npm -w backend` |
| `.gitignore` | `dist`, `coverage`, `playwright-report`, `test-results` ใช้ pattern ทั่วไปได้ (match ทุกระดับอยู่แล้ว) — ตรวจอีกรอบ |
| `.vscode/extensions.json` | ไม่ต้องแก้ |
| `.github/copilot-instructions.md`, `CLAUDE.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/KNOWN_ISSUES.md`, `docs/deleted-bug-tests.md` | ลิงก์ `src/...` → `frontend/src/...`, `api_endpoints.csv` → `docs/`, คำสั่งรัน, ลบรายการ dead code ที่ลบแล้วจาก KNOWN_ISSUES |
| `.claude/` (local) | ถ้ามี launch.json/settings ที่ชี้ `vite` ที่ root ต้องแก้ cwd |
| import paths ในโค้ด | frontend ย้ายทั้งก้อน → relative import ไม่เปลี่ยน; backend ไม่ย้าย ยกเว้นข้อ 2.3 (แก้ require เฉพาะไฟล์ที่เปลี่ยนชื่อ) |

### Deployment
- **Backend**: ถ้า server รัน `cd backend && npm install && npm run prod` (หรือ `node src/server.js`) → ไม่ต้องแก้ เพราะ `backend/` คงที่และ `.env.production` ของ backend อยู่ที่ `backend/.env.production` บน server เหมือนเดิม
  - ⚠️ ถ้าใช้ workspaces แล้วลบ `backend/package-lock.json` → `npm ci` ใน `backend/` อย่างเดียวจะไม่มี lock; ให้ server รัน `npm ci -w backend` ที่ root แทน **หรือ** คง lock ของ backend ไว้ (ไม่ใช้ workspaces กับ backend) — ต้องตัดสินใจตามวิธี deploy จริง
- **Frontend**: build ที่ไหนก็ตาม ต้องเปลี่ยน root directory/คำสั่ง build เป็น `frontend/` และ output เป็น `frontend/dist`; `frontend/.env.production` (VITE_API_BASE_URL) ต้องอยู่ข้าง `vite.config.js`
- ❓ ต้องถามผู้ใช้: production รันอย่างไร (Render ตาม `.env.production`? server ใน LAN? Docker `dock`?), frontend host ที่ไหน — repo ไม่มี deployment script (KNOWN_ISSUES)

---

## 5. ลำดับลงมือทีละ commit

ก่อนเริ่ม: push `b11d313` ให้เรียบร้อย, แตก branch ใหม่ `restructure`, บันทึก baseline: จำนวน test ผ่านของ `npm test` และ `npm run test:e2e`

ทุก commit ตรวจด้วย:
1. `npm test` — จำนวนผ่าน/ล้มเท่า baseline
2. `npm run test:e2e` — เท่า baseline
3. `npm run dev` แล้วเปิด http://localhost:5173 → login, dashboard การ์ดขึ้น, OEE, alarm history, setting (บันทึก device), interaction (**ไม่กดสั่ง write กับเครื่องจริง** — ถ้าต้องทดสอบให้ใช้ PLC จำลอง/ปิด `PLC_HOST`)
4. (backend) `node -e "require('./backend/src/app')"` โหลดผ่าน + เทียบรายการ route ก่อน/หลัง ด้วยสคริปต์ dump `app.router.stack` → ต้องเหมือนกันทุกเส้น (method + path + ลำดับ middleware)

| # | Commit | เสี่ยง |
|---|---|---|
| 1 | ลบ dead code ข้อ 3.1 (ไฟล์ + deps) + อัปเดต KNOWN_ISSUES | ต่ำ |
| 2 | backend: ย้าย `src/services/*` → `services/`, เปลี่ยนชื่อไฟล์ให้สม่ำเสมอ (ข้อ 2.3 #4–5) ใช้ `git mv` | ต่ำ |
| 3 | backend: `routes/index.js` + รวม address/downtime routes + ลบ authenticate ซ้ำ — ตรวจด้วย route dump ว่าเหมือนเดิม | กลาง |
| 4 | `git mv` frontend ทั้งหมดเข้า `frontend/` (src, public, e2e, index.html, vite/playwright config, .env.*) + สร้าง `frontend/package.json` + workspaces root + แก้ `e2e/fixtures.js` path + `npm install` ใหม่ | สูงสุด — ทำ commit เดียว ไม่ปนแก้โค้ด |
| 5 | ย้าย `api_endpoints.csv`, `TEST_SCENARIOS.md`, scripts → ที่ใหม่; อัปเดต docs ทั้งหมด (ข้อ 4) | ต่ำ |
| 6 | (หลังผู้ใช้ตอบข้อ 3.2) ลบรายการที่ยืนยัน | ต่ำ–กลาง |
| 7 | ปรับ deploy บน server ตามข้อ 4 แล้วทดสอบ build/start บน staging ก่อน production | สูง (นอก repo) |

ย้อนกลับ: แต่ละ commit เป็นอิสระ `git revert` ได้; commit 4 ต้อง `npm install` ใหม่หลัง revert

---

## คำถามที่ต้องให้ผู้ใช้ตอบก่อนลงมือ
1. production deploy ทำอย่างไร (backend และ frontend) — กำหนดว่าจะใช้ npm workspaces เต็มรูปแบบหรือคง lock แยกใน backend
2. รายการในข้อ 3.2 อันไหนลบได้
3. บั๊ก 2.2 (`PUT .../levels`, `PUT /interaction/elements/:id`) ให้แก้แยกเป็นงานต่างหากไหม
