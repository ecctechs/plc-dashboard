'use strict';

// ตั้งค่าของ address แต่ละจุด (หน้า Setting → Device) — mount ที่ /api
// alarm / number-config / level รวมไว้ไฟล์เดียว เพราะทั้งหมดผูกกับ address
const router = require('express').Router();
const alarmCtrl = require('../controllers/deviceAlarm.controller');
const numberCtrl = require('../controllers/deviceNumberConfig.controller');
const levelCtrl = require('../controllers/deviceLevelConfig.controller');
const perm = require('../middlewares/permission.middleware');

// --- Alarm rule + ประวัติ alarm ---
router.post('/addresses/:addressId/alarms',  alarmCtrl.create);
router.put('/alarms/:alarmId',               alarmCtrl.update);
router.delete('/alarms/:alarmId',            alarmCtrl.delete);
router.get('/addresses/:addressId/alarms',   alarmCtrl.getByAddressId);
router.get('/alarms/:alarmId',               alarmCtrl.getById);
router.get('/alarms/events/history',         alarmCtrl.getAlarmEventHistory);
router.get('/alarms/events/:device_id/history', alarmCtrl.getAlarmEventHistoryByDevice);
router.get('/events/all', perm.checkScope('export'), alarmCtrl.getHistoryAll);

// --- แสดงผลแบบตัวเลข ---
router.post('/addresses/:addressId/number-config', numberCtrl.create);
router.put('/addresses/:addressId/number-config',  numberCtrl.update);
router.get('/addresses/:addressId/number-config',  numberCtrl.getByAddressId);

// --- แสดงผลแบบ level (POST/PUT = แทนที่ทั้งชุด) ---
router.post('/addresses/:addressId/levels', levelCtrl.syncLevels);
router.get('/addresses/:addressId/levels',  levelCtrl.getByAddressId);
router.put('/addresses/:addressId/levels',  levelCtrl.syncLevels);

module.exports = router;
