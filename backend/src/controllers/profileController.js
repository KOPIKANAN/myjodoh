const db = require('../config/db');
const fs = require('fs');
const path = require('path');

// Helper: Pastikan tabel user_photos tersedia
async function ensureGalleryTable() {
  await db.query(`
    CREATE TABLE IF NOT EXISTS user_photos (
      id INT AUTO_INCREMENT PRIMARY KEY,
      user_id INT NOT NULL,
      photo_url VARCHAR(500) NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      INDEX idx_user_photos_user_id (user_id)
    )
  `);
}

// Helper: Hapus file foto lama di disk jika ada
function deleteOldPhotoFile(oldPhotoUrl) {
  if (!oldPhotoUrl) return;
  try {
    const idx = oldPhotoUrl.indexOf('/uploads/');
    if (idx === -1) return;
    const relativePath = oldPhotoUrl.substring(idx + 1);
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
    await ensureGalleryTable();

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

    // Urut dari paling lama ke paling baru (kiri -> kanan)
    const [photos] = await db.query(
      'SELECT id, photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC LIMIT 3',
      [userId]
    );

    const user = rows[0];
    res.json({
      status: 'success',
      data: {
        ...user,
        username: user.username || `user_${user.id}`,
        interests: interests.map((i) => i.tag_name),
        gallery: photos.map((p) => p.photo_url),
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

// 3. UPLOAD / GANTI FOTO PROFIL UTAMA (OTOMATIS HAPUS FOTO LAMA)
exports.uploadPhoto = async (req, res) => {
  const userId = req.user.id;

  if (!req.file) {
    return res.status(400).json({ status: 'error', message: 'File foto tidak ditemukan' });
  }

  try {
    const [rows] = await db.query('SELECT photo_url FROM users WHERE id = ?', [userId]);
    const oldPhotoUrl = rows[0]?.photo_url;

    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const newPhotoUrl = `${baseUrl}/uploads/profiles/${req.file.filename}`;

    await db.query('UPDATE users SET photo_url = ? WHERE id = ?', [newPhotoUrl, userId]);

    if (oldPhotoUrl && oldPhotoUrl !== newPhotoUrl) {
      deleteOldPhotoFile(oldPhotoUrl);
    }

    res.json({
      status: 'success',
      message: 'Foto profil berhasil diperbarui',
      data: { photo_url: newPhotoUrl },
    });
  } catch (err) {
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 4. TAMBAH FOTO GALERI (MAKS 3 FOTO, URUT KIRI KE KANAN, PALING LAMA OTOMATIS DIHAPUS)
exports.uploadGalleryPhoto = async (req, res) => {
  const userId = req.user.id;

  if (!req.file) {
    return res.status(400).json({ status: 'error', message: 'File foto tidak ditemukan' });
  }

  try {
    await ensureGalleryTable();

    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const newPhotoUrl = `${baseUrl}/uploads/profiles/${req.file.filename}`;

    // Simpan foto baru di urutan paling akhir (kanan)
    await db.query(
      'INSERT INTO user_photos (user_id, photo_url) VALUES (?, ?)',
      [userId, newPhotoUrl]
    );

    // Ambil semua foto milik user urut dari paling lama (id ASC)
    const [photos] = await db.query(
      'SELECT id, photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC',
      [userId]
    );

    // Jika lebih dari 3, hapus foto paling lama (index terdepan) dari DB & disk
    if (photos.length > 3) {
      const toDelete = photos.slice(0, photos.length - 3);
      for (const old of toDelete) {
        await db.query('DELETE FROM user_photos WHERE id = ?', [old.id]);
        deleteOldPhotoFile(old.photo_url);
      }
    }

    // Ambil 3 foto terbaru setelah pergeseran (kiri -> kanan)
    const [updatedPhotos] = await db.query(
      'SELECT photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC LIMIT 3',
      [userId]
    );

    res.json({
      status: 'success',
      message: 'Foto galeri berhasil ditambahkan',
      data: {
        gallery: updatedPhotos.map((p) => p.photo_url),
      },
    });
  } catch (err) {
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 5. AMBIL PROFIL USER LAIN BERDASARKAN ID (Saat AppBar Chat diklik)
exports.getUserProfileById = async (req, res) => {
  const { userId } = req.params;

  try {
    await ensureGalleryTable();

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

    const [photos] = await db.query(
      'SELECT photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC LIMIT 3',
      [userId]
    );

    const user = rows[0];
    res.json({
      status: 'success',
      data: {
        ...user,
        username: user.username || `user_${user.id}`,
        interests: interests.map((i) => i.tag_name),
        gallery: photos.map((p) => p.photo_url),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};