'use strict';

// Downtime ของเครื่องจักร (/api/downtime) และของสินค้า (/api/downtime-products)
const express = require('express');
const deviceCtrl = require('../controllers/downtimeLog.controller');
const productCtrl = require('../controllers/downtimeProduct.controller');

const device = express.Router();
device.get('/:deviceId', deviceCtrl.getDowntimeSummary);
device.post('/:deviceId/events', deviceCtrl.logDowntimeEvent);

const product = express.Router();
product.get('/:productId', productCtrl.getDowntimeSummary);
product.post('/:productId/events', productCtrl.logDowntimeEvent);

module.exports = { device, product };
