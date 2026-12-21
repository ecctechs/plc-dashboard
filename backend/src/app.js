const express = require('express');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// route ทั้งหมด (และลำดับ middleware) อยู่ที่ routes/index.js
require('../routes')(app);

module.exports = app;
