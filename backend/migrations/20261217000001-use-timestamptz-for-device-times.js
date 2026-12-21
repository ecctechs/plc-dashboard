'use strict';

// device_logs.created_at และ device_addresses.updated_at เดิมสร้างเป็น TIMESTAMP ที่ไม่มีโซนเวลา
// Sequelize บันทึกเป็นเวลา UTC แต่ตอนอ่าน driver ตีความเป็นเวลาเครื่อง server (ไทย) → เวลาหายไป 7 ชม.
// ผล: ฐานข้อมูลที่สร้างใหม่ขึ้นสถานะหลุดทุกอุปกรณ์ และเวลาในกราฟผิด
// ฐานข้อมูลที่เป็น TIMESTAMPTZ อยู่แล้ว (เช่นเครื่องพัฒนาเดิม) จะถูกข้าม
const COLUMNS = [
  ['device_logs', 'created_at'],
  ['device_addresses', 'updated_at']
];

const convert = async (queryInterface, fromType, toType) => {
  await queryInterface.sequelize.transaction(async (transaction) => {
    for (const [table, column] of COLUMNS) {
      const [rows] = await queryInterface.sequelize.query(
        `SELECT data_type FROM information_schema.columns
         WHERE table_schema = current_schema() AND table_name = :table AND column_name = :column`,
        { replacements: { table, column }, transaction }
      );
      if (rows[0]?.data_type !== fromType) continue;

      // ค่าที่เก็บไว้เป็นเวลา UTC จึงต้องระบุ 'UTC' ไม่ให้ใช้โซนเวลาของ session
      await queryInterface.sequelize.query(
        `ALTER TABLE ${table} ALTER COLUMN ${column} TYPE ${toType} USING ${column} AT TIME ZONE 'UTC'`,
        { transaction }
      );
    }
  });
};

module.exports = {
  up: (queryInterface) => convert(queryInterface, 'timestamp without time zone', 'TIMESTAMPTZ(3)'),
  down: (queryInterface) => convert(queryInterface, 'timestamp with time zone', 'TIMESTAMP(3)')
};
