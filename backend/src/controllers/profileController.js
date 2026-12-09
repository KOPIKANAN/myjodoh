const db = require('../config/db');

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