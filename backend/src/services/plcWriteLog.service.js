const repo = require('../repositories/plcWriteLog.repo');

// บันทึกประวัติการสั่ง PLC — ห้ามทำให้การสั่งงานล้มหรือตอบช้าผิดปกติ: error ของการบันทึกแค่ log ไว้
exports.record = async ({ companyId, user, address, value, success, error }) => {
  try {
    await repo.create({
      company_id: companyId ?? null,
      user_id: user?.id ?? null,
      user_email: user?.email ?? null,
      plc_address: String(address),
      value: Number.isFinite(value) ? value : null,
      success,
      error_message: error ? String(error).slice(0, 1000) : null
    });
  } catch (err) {
    console.error('PLC WRITE LOG ERROR:', err.message);
  }
};
