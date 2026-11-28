const express = require('express');
const cors = require('cors');
require('dotenv').config();
const db = require('./src/config/db');
const authRoutes = require('./src/routes/authRoutes');
const discoveryRoutes = require('./src/routes/discoveryRoutes');
const chatRoutes = require('./src/routes/chatRoutes');
const profileRoutes = require('./src/routes/profileRoutes');

const app = express();
app.use(cors());
app.use(express.json());
app.use('/auth', authRoutes);
app.use('/discovery', discoveryRoutes);
app.use('/chat', chatRoutes);
app.use('/profile', profileRoutes);

// Cek koneksi server & database
app.get('/', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'success', message: 'API MyJodoh & MySQL terhubung!' });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server MyJodoh berjalan di http://localhost:${PORT}`);
});