const { PlcWriteLog } = require('../models');

exports.create = (data) => PlcWriteLog.create(data);
