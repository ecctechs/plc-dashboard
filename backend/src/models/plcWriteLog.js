'use strict';

const { Model } = require('sequelize');

// ประวัติการสั่งงาน PLC — ดู migrations/20261214000001-create-plc-write-logs.js
module.exports = (sequelize, DataTypes) => {
  class PlcWriteLog extends Model {}

  PlcWriteLog.init({
    id: { type: DataTypes.INTEGER, autoIncrement: true, primaryKey: true, allowNull: false },
    company_id: { type: DataTypes.INTEGER, allowNull: true },
    user_id: { type: DataTypes.INTEGER, allowNull: true },
    user_email: { type: DataTypes.STRING(255), allowNull: true },
    plc_address: { type: DataTypes.STRING(50), allowNull: false },
    value: { type: DataTypes.FLOAT, allowNull: true },
    success: { type: DataTypes.BOOLEAN, allowNull: false },
    error_message: { type: DataTypes.TEXT, allowNull: true },
    created_at: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW }
  }, {
    sequelize,
    modelName: 'PlcWriteLog',
    tableName: 'plc_write_logs',
    timestamps: false
  });

  return PlcWriteLog;
};
