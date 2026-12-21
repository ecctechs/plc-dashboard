'use strict';

// ตาราง mount route ทั้งหมดของ API — ดูที่นี่ที่เดียวว่า URL ไหนไปไฟล์ไหน และต้องมีสิทธิ์อะไร
// ลำดับมีผล: auth (public) → login + บริษัท → สิทธิ์แก้จากหน้า Setting → route แต่ละหน้า
const authMiddleware = require('../middlewares/auth.middleware');
const tenantMiddleware = require('../middlewares/tenant.middleware');
const perm = require('../middlewares/permission.middleware');
const downtime = require('./downtime.route');

module.exports = (app) => {
  // Public — ไม่ต้อง token
  app.use('/api/auth', require('./auth.route'));

  // ทุก route หลังจากนี้ต้อง login และผูกกับบริษัท (ตั้ง req.companyId)
  app.use(authMiddleware.authenticate);
  app.use(tenantMiddleware.injectCompanyId);

  // ข้อมูลที่แก้ (POST/PUT/DELETE) ได้จากหน้า Setting เท่านั้น
  app.use(
    ['/api/working-time', '/api/devices', '/api/device-types', '/api/rooms', '/api/products',
     '/api/employees', '/api/addresses', '/api/alarms'],
    perm.requireTabForWrite('setting')
  );

  // --- ข้อมูลหลัก (หน้า Setting และหน้าอื่นอ่าน) ---
  app.use('/api/working-time', require('./workingTime.route'));
  app.use('/api/devices',      require('./device.route'));
  app.use('/api',              require('./address.route'));   // /addresses/:id/{alarms,number-config,levels}, /alarms/*, /events/all
  app.use('/api/device-types', require('./deviceType.route'));
  app.use('/api/rooms',        require('./room.route'));
  app.use('/api/products',     require('./product.route'));
  app.use('/api/downtime',          downtime.device);
  app.use('/api/downtime-products', downtime.product);
  app.use('/api/users',        require('./user.route'));       // super_admin
  app.use('/api/employees',    require('./employee.route'));
  app.use('/api/data-retention', require('./dataRetention.route'));

  // --- route ที่ต้องมีสิทธิ์ tab นั้นๆ ---
  app.use('/api/settings',    perm.checkTab('setting'),     require('./settings.route'));
  app.use('/api/plc',         perm.checkTab('demo'),        require('./plc.route'));   // มี POST /write สั่งเครื่องจริง
  app.use('/api/interaction', perm.checkTab('interaction'), require('./interactionLayout.route'));
  app.use('/api/dashboard',   perm.checkTab('dashboard'),   require('./dashboard.route'));
  app.use('/api/oee',         perm.checkTab('oee'),         require('./oee.route'));
};
