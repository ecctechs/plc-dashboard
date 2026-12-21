'use strict';

// ประวัติการสั่งงาน PLC (POST /api/plc/write) — ใคร สั่งที่อยู่ไหน ค่าอะไร เมื่อไหร่ สำเร็จหรือไม่
// เก็บอย่างเดียว ไม่เปลี่ยนว่าใครสั่งได้ (KNOWN_ISSUES S4 ส่วน audit log)
module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.createTable('plc_write_logs', {
      id: { type: Sequelize.INTEGER, autoIncrement: true, primaryKey: true, allowNull: false },
      company_id: { type: Sequelize.INTEGER, allowNull: true },
      user_id: { type: Sequelize.INTEGER, allowNull: true },
      user_email: { type: Sequelize.STRING(255), allowNull: true },
      plc_address: { type: Sequelize.STRING(50), allowNull: false },
      value: { type: Sequelize.FLOAT, allowNull: true },
      success: { type: Sequelize.BOOLEAN, allowNull: false },
      error_message: { type: Sequelize.TEXT, allowNull: true },
      created_at: { type: Sequelize.DATE, allowNull: false, defaultValue: Sequelize.literal('CURRENT_TIMESTAMP') }
    });
    await queryInterface.addIndex('plc_write_logs', ['company_id', 'created_at']);
  },

  async down(queryInterface) {
    await queryInterface.dropTable('plc_write_logs');
  }
};
