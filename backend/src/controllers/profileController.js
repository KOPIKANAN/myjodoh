const db = require('../config/db');
const fs = require('fs');
const path = require('path');

// Helper: Hapus file foto lama di disk jika ada
function deleteOldPhotoFile(oldPhotoUrl) {
  if (!oldPhotoUrl) return;
  try {
    // Ekstrak path relatif setelah '/uploads/'
    const idx = oldPhotoUrl.indexOf('/uploads/');
    if (idx === -1) return;
    const relativePath = oldPhotoUrl.substring(idx + 1); // contoh: uploads/profiles/user_1_123.jpg
    const fullPath = path.join(__dirname, '../../', relativePath);

    if (fs.existsSync(fullPath)) {
      fs.unlinkSync(fullPath);
    }
  } catch (e) {
    console.error('Gagal menghapus foto lama:', e.message);
  }
}

// 1. AMBIL PROFIL USER LOGIN
exports.getMyProfile = async (req, res) => {
  const userId = req.user.id;

  try {
    const [rows] = await db.query(
      'SELECT id, name, username, email, age, gender, city, bio, photo_url FROM users WHERE id = ?',
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ status: 'error', message: 'User tidak ditemukan' });
    }

    const [interests] = await db.query(
      'SELECT tag_name FROM user_interests WHERE user_id = ?',
      [userId]
    );

    const user = rows[0];
    res.json({
      status: 'success',
      data: {
        ...user,
        username: user.username || `user_${user.id}`,
        interests: interests.map((i) => i.tag_name),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 2. UPDATE PROFIL & MINAT (Tombol Ubah Info)
exports.updateProfile = async (req, res) => {
  const userId = req.user.id;
  const { name, username, age, city, bio, interests } = req.body;

  try {
    if (username && username.trim()) {
      const cleanUsername = username
        .replace(/^@/, '')
        .trim()
        .toLowerCase()
        .replace(/[^a-z0-9_]/g, '_')
        .replace(/_+/g, '_');

      if (!cleanUsername) {
        return res.status(400).json({
          status: 'error',
          message: 'Format username tidak valid (gunakan huruf, angka, atau garis bawah)',
        });
      }

      const [dup] = await db.query(
        'SELECT id FROM users WHERE username = ? AND id != ?',
        [cleanUsername, userId]
      );
      if (dup.length > 0) {
        return res.status(409).json({
          status: 'error',
          message: `Username @${cleanUsername} sudah dipakai orang lain`,
        });
      }

      await db.query(
        'UPDATE users SET name = ?, username = ?, age = ?, city = ?, bio = ? WHERE id = ?',
        [name, cleanUsername, age, city, bio || '', userId]
      );
    } else {
      await db.query(
        'UPDATE users SET name = ?, age = ?, city = ?, bio = ? WHERE id = ?',
        [name, age, city, bio || '', userId]
      );
    }

    if (Array.isArray(interests)) {
      await db.query('DELETE FROM user_interests WHERE user_id = ?', [userId]);
      if (interests.length > 0) {
        const tagValues = interests.map((tag) => [userId, tag]);
        await db.query(
          'INSERT INTO user_interests (user_id, tag_name) VALUES ?',
          [tagValues]
        );
      }
    }

    res.json({
      status: 'success',
      message: 'Profil berhasil diperbarui',
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 3. UPLOAD / GANTI FOTO PROFIL (OTOMATIS HAPUS FOTO LAMA)
exports.uploadPhoto = async (req, res) => {
  const userId = req.user.id;

  if (!req.file) {
    return res.status(400).json({ status: 'error', message: 'File foto tidak ditemukan' });
  }

  try {
    // Ambil photo_url lama sebelum ditimpa
    const [rows] = await db.query('SELECT photo_url FROM users WHERE id = ?', [userId]);
    const oldPhotoUrl = rows[0]?.photo_url;

    // Buat URL foto baru
    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const newPhotoUrl = `${baseUrl}/uploads/profiles/${req.file.filename}`;

    // Simpan URL foto baru ke database
    await db.query('UPDATE users SET photo_url = ? WHERE id = ?', [newPhotoUrl, userId]);

    // Hapus file fisik foto lama agar penyimpanan tetap hemat
    if (oldPhotoUrl && oldPhotoUrl !== newPhotoUrl) {
      deleteOldPhotoFile(oldPhotoUrl);
    }

    res.json({
      status: 'success',
      message: 'Foto profil berhasil diperbarui',
      data: { photo_url: newPhotoUrl },
    });
  } catch (err) {
    // Jika gagal update DB, hapus file baru yang terlanjur terupload
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 4. AMBIL PROFIL USER LAIN BERDASARKAN ID (Saat AppBar Chat diklik)
exports.getUserProfileById = async (req, res) => {
  const { userId } = req.params;

  try {
    const [rows] = await db.query(
      'SELECT id, name, username, age, gender, city, bio, photo_url FROM users WHERE id = ?',
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ status: 'error', message: 'Pengguna tidak ditemukan' });
    }

    const [interests] = await db.query(
      'SELECT tag_name FROM user_interests WHERE user_id = ?',
      [userId]
    );

    const user = rows[0];
    res.json({
      status: 'success',
      data: {
        ...user,
        username: user.username || `user_${user.id}`,
        interests: interests.map((i) => i.tag_name),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};