const express = require('express');
const router = express.Router();
const controller = require('../controllers/deviceLevelConfig.controller');

router.post('/addresses/:addressId/levels', controller.syncLevels);
router.get('/addresses/:addressId/levels', controller.getByAddressId);
// หน้าแก้ไข Device เรียก PUT ตอนแก้ address เดิม → sync (แทนที่ทั้งชุด) เหมือน POST
router.put('/addresses/:addressId/levels', controller.syncLevels);

module.exports = router;
