const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');

// 1. REGISTER AKUN BARU
exports.register = async (req, res) => {
  const { name, email, password, username } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({
      status: 'error',
      message: 'Nama, email, dan password wajib diisi',
    });
  }

  try {
    const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(409).json({
        status: 'error',
        message: 'Email sudah terdaftar, silakan login',
      });
    }

    const baseUsername = (username || name)
      .replace(/^@/, '')
      .trim()
      .toLowerCase()
      .replace(/[^a-z0-9_]/g, '_')
      .replace(/_+/g, '_');

    let finalUsername = baseUsername || `user_${Date.now()}`;

    if (username && username.trim()) {
      const [dupUser] = await db.query('SELECT id FROM users WHERE username = ?', [finalUsername]);
      if (dupUser.length > 0) {
        return res.status(409).json({
          status: 'error',
          message: `Username @${finalUsername} sudah dipakai orang lain`,
        });
      }
    } else {
      finalUsername = `${finalUsername}_${Math.floor(100 + Math.random() * 900)}`;
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const [result] = await db.query(
      'INSERT INTO users (name, username, email, password) VALUES (?, ?, ?, ?)',
      [name, finalUsername, email, hashedPassword]
    );

    const token = jwt.sign(
      { id: result.insertId, email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.status(201).json({
      status: 'success',
      message: 'Registrasi berhasil',
      token,
      user: {
        id: result.insertId,
        name,
        username: `@${finalUsername}`,
        email,
        isProfileComplete: false,
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 2. LOGIN USER
exports.login = async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({
      status: 'error',
      message: 'Email dan password wajib diisi',
    });
  }

  try {
    const [rows] = await db.query('SELECT * FROM users WHERE email = ?', [email]);
    if (rows.length === 0) {
      return res.status(401).json({
        status: 'error',
        message: 'Email atau password salah',
      });
    }

    const user = rows[0];
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        status: 'error',
        message: 'Email atau password salah',
      });
    }

    const [interests] = await db.query(
      'SELECT tag_name FROM user_interests WHERE user_id = ?',
      [user.id]
    );

    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      status: 'success',
      message: 'Login berhasil',
      token,
      user: {
        id: user.id,
        name: user.name,
        username: user.username ? `@${user.username}` : `@user_${user.id}`,
        email: user.email,
        age: user.age,
        gender: user.gender,
        city: user.city,
        bio: user.bio,
        photoUrl: user.photo_url,
        interests: interests.map((i) => i.tag_name),
        isProfileComplete: Boolean(user.age && user.gender && user.city),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 3. LENGKAPI PROFIL SETELAH REGISTER (CompleteProfilePage)
exports.completeProfile = async (req, res) => {
  const userId = req.user.id;
  const { username, age, gender, city, bio, interests } = req.body;

  if (!age || !gender || !city) {
    return res.status(400).json({
      status: 'error',
      message: 'Usia, jenis kelamin, dan domisili wajib diisi',
    });
  }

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
          message: 'Format username tidak valid',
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
        'UPDATE users SET username = ?, age = ?, gender = ?, city = ?, bio = ? WHERE id = ?',
        [cleanUsername, age, gender, city, bio || '', userId]
      );
    } else {
      await db.query(
        'UPDATE users SET age = ?, gender = ?, city = ?, bio = ? WHERE id = ?',
        [age, gender, city, bio || '', userId]
      );
    }

    if (Array.isArray(interests) && interests.length > 0) {
      await db.query('DELETE FROM user_interests WHERE user_id = ?', [userId]);
      const tagValues = interests.map((tag) => [userId, tag]);
      await db.query(
        'INSERT INTO user_interests (user_id, tag_name) VALUES ?',
        [tagValues]
      );
    }

    res.json({
      status: 'success',
      message: 'Profil berhasil dilengkapi',
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};