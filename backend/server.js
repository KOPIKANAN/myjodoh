const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config();
const db = require('./src/config/db');
const authRoutes = require('./src/routes/authRoutes');
const discoveryRoutes = require('./src/routes/discoveryRoutes');
const chatRoutes = require('./src/routes/chatRoutes');
const profileRoutes = require('./src/routes/profileRoutes');
const communityRoutes = require('./src/routes/communityRoutes');

const app = express();
app.use(cors());
app.use(express.json());

// Sajikan folder uploads secara publik agar foto profil bisa diakses Flutter
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.use('/api/auth', authRoutes);
app.use('/api/discovery', discoveryRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/profile', profileRoutes);
app.use('/api/communities', communityRoutes);

// Cek koneksi server & database
app.get('/api', async (req, res) => {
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