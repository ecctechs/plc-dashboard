const { InteractionLayout, InteractionElement } = require('../models');
const { verifyLayoutOwnership, verifyDeviceOwnership, verifyAddressOwnership } = require('./ownership.service');

// List all layouts
exports.getAllLayouts = async (companyId) => {
  return await InteractionLayout.findAll({
    where: { company_id: companyId },
    order: [['id', 'ASC']]
  });
};

// Get layout by ID with elements
exports.getLayoutById = async (id, companyId) => {
  const layout = await InteractionLayout.findOne({
    where: { id, company_id: companyId },
    include: [
      {
        model: InteractionElement,
        as: 'elements',
        order: [['display_order', 'ASC']]
      }
    ]
  });

  if (!layout) {
    throw new Error('ไม่พบ Layout');
  }

  return layout;
};

// Create new layout
exports.createLayout = async (data) => {
  const { name, machine_image, aspect_ratio_width, aspect_ratio_height, company_id } = data;

  if (!name) {
    throw new Error('กรุณาระบุชื่อ');
  }

  return await InteractionLayout.create({
    name,
    machine_image,
    aspect_ratio_width: aspect_ratio_width || 16,
    aspect_ratio_height: aspect_ratio_height || 9,
    company_id
  });
};

// Create new element — Layout / Device / Address ต้องเป็นของบริษัทตัวเอง
exports.createElement = async (data, companyId) => {
  const {
    layout_id,
    element_type,
    name,
    x_percent,
    y_percent,
    size_width,
    size_height,
    font_size,
    bg_color,
    text_color,
    unit,
    precision,
    active_color,
    inactive_color,
    button_label,
    device_id,
    address_id,
    display_order,
    is_visible
  } = data;
  
  if (!layout_id) {
    throw new Error('กรุณาเลือก Layout');
  }
  
  if (!element_type) {
    throw new Error('กรุณาเลือกประเภท Element');
  }
  
  if (x_percent == null || y_percent == null) {
    throw new Error('กรุณาระบุตำแหน่งของ Element');
  }
  
  // เดิมเช็กแค่ว่ามีอยู่จริง → ใส่ id ของบริษัทอื่นก็สร้างได้
  await verifyLayoutOwnership(layout_id, companyId);
  if (device_id) await verifyDeviceOwnership(device_id, companyId);
  if (address_id) await verifyAddressOwnership(address_id, companyId);
  
  return await InteractionElement.create({
    layout_id,
    element_type,
    name,
    x_percent,
    y_percent,
    size_width,
    size_height,
    font_size,
    bg_color,
    text_color,
    unit,
    precision: precision || 0,
    active_color,
    inactive_color,
    button_label,
    device_id: device_id || null,
    address_id: address_id || null,
    display_order: display_order || 0,
    is_visible: is_visible !== false
  });
};

// ฟิลด์ที่แก้ได้ (ไม่มี layout_id → ย้าย element ไป layout อื่นผ่านทางนี้ไม่ได้)
const ELEMENT_FIELDS = [
  'element_type', 'name', 'x_percent', 'y_percent', 'size_width', 'size_height',
  'font_size', 'bg_color', 'text_color', 'unit', 'precision', 'active_color',
  'inactive_color', 'button_label', 'device_id', 'address_id', 'display_order', 'is_visible'
];

// Update element — element ต้องอยู่ใน Layout ของบริษัทตัวเอง, Device / Address ใหม่ก็ต้องเป็นของบริษัทตัวเอง
exports.updateElement = async (id, data, companyId) => {
  const element = await InteractionElement.findByPk(id);
  if (!element) {
    const err = new Error('ไม่พบ Element');
    err.status = 404;
    throw err;
  }
  // layout ไม่ใช่ของบริษัทนี้ → ตอบ 404 เหมือนไม่พบ
  await verifyLayoutOwnership(element.layout_id, companyId);

  if (data.element_type === '' || data.element_type === null) {
    throw new Error('กรุณาเลือกประเภท Element');
  }
  if (data.x_percent === null || data.y_percent === null) {
    throw new Error('กรุณาระบุตำแหน่งของ Element');
  }
  if (data.device_id) await verifyDeviceOwnership(data.device_id, companyId);
  if (data.address_id) await verifyAddressOwnership(data.address_id, companyId);

  const updates = {};
  for (const key of ELEMENT_FIELDS) {
    if (data[key] !== undefined) updates[key] = data[key];
  }
  if ('device_id' in updates) updates.device_id = updates.device_id || null;
  if ('address_id' in updates) updates.address_id = updates.address_id || null;

  await element.update(updates);
  return element;
};
