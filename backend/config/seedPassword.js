'use strict';

// รหัสผ่านของบัญชีที่ seeder สร้าง — ตั้งผ่าน env (KNOWN_ISSUES S5)
// production: ต้องตั้ง env ไม่งั้นหยุด seed (เดิมใช้รหัสตายตัวที่อยู่ในโค้ด ใครเห็นโค้ดก็เข้า super admin ได้)
// development / test: ไม่ตั้ง = ใช้รหัสสำหรับเครื่องนักพัฒนา (หน้า Login โหมด dev กรอกให้อัตโนมัติ)
module.exports = function seedPassword(envName, devDefault) {
  const value = process.env[envName];
  if (value) {
    if (value.length < 8) throw new Error(`${envName} ต้องยาวอย่างน้อย 8 ตัวอักษร`);
    return value;
  }
  if (process.env.NODE_ENV === 'production') {
    throw new Error(`กรุณาตั้ง ${envName} ใน .env ก่อน seed บน production (ห้ามใช้รหัสผ่านเริ่มต้น)`);
  }
  return devDefault;
};
