const db = require('../config/db');

// 1. AMBIL PROFIL USER LOGIN
exports.getMyProfile = async (req, res) => {
  const userId = req.user.id;

  try {
    const [rows] = await db.query(
      'SELECT id, name, email, age, gender, city, bio, photo_url FROM users WHERE id = ?',
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ status: 'error', message: 'User tidak ditemukan' });
    }

    const [interests] = await db.query(
      'SELECT tag_name FROM user_interests WHERE user_id = ?',
      [userId]
    );

    res.json({
      status: 'success',
      data: {
        ...rows[0],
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
  const { name, age, city, bio, interests } = req.body;

  try {
    await db.query(
      'UPDATE users SET name = ?, age = ?, city = ?, bio = ? WHERE id = ?',
      [name, age, city, bio || '', userId]
    );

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