const db = require('../config/db');

exports.getPublicCandidates = async (req, res) => {
  try {
    const [users] = await db.query(
      `SELECT id, name, age, gender, city, bio, photo_url
       FROM users
       ORDER BY id DESC
       LIMIT 10`
    );

    const candidates = await Promise.all(
      users.map(async (u) => {
        const [tags] = await db.query(
          'SELECT tag_name FROM user_interests WHERE user_id = ?',
          [u.id]
        );
        let gallery = [];
        try {
          const [photos] = await db.query(
            'SELECT photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC LIMIT 3',
            [u.id]
          );
          gallery = photos.map((p) => p.photo_url);
        } catch (_) {}

        return {
          ...u,
          interests: tags.map((t) => t.tag_name),
          gallery,
        };
      })
    );

    res.json({ status: 'success', data: candidates });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 1. AMBIL KANDIDAT SWIPE (Filter Lawan Jenis & Belum Pernah Di-Swipe)
exports.getCandidates = async (req, res) => {
  const userId = req.user.id;

  try {
    // Ambil gender user yang sedang login
    const [currentRows] = await db.query(
      'SELECT gender FROM users WHERE id = ?',
      [userId]
    );
    const myGender = (currentRows[0]?.gender || '').trim().toLowerCase();

    // Tentukan target gender lawan jenis
    let targetGender = null;
    if (myGender === 'pria') {
      targetGender = 'Wanita';
    } else if (myGender === 'wanita') {
      targetGender = 'Pria';
    }

    let query = `
      SELECT u.id, u.name, u.age, u.gender, u.city, u.bio, u.photo_url
      FROM users u
      WHERE u.id != ?
        AND u.id NOT IN (
          SELECT target_id FROM swipes WHERE swiper_id = ?
        )
    `;
    const params = [userId, userId];

    if (targetGender) {
      query += ` AND LOWER(TRIM(u.gender)) = LOWER(?)`;
      params.push(targetGender);
    }

    query += ` ORDER BY u.id ASC`;

    const [candidates] = await db.query(query, params);

    // Ambil tag minat & galeri foto untuk tiap kandidat
    for (let candidate of candidates) {
      const [tags] = await db.query(
        'SELECT tag_name FROM user_interests WHERE user_id = ?',
        [candidate.id]
      );
      candidate.interests = tags.map((t) => t.tag_name);

      try {
        const [photos] = await db.query(
          'SELECT photo_url FROM user_photos WHERE user_id = ? ORDER BY id ASC LIMIT 3',
          [candidate.id]
        );
        candidate.gallery = photos.map((p) => p.photo_url);
      } catch (_) {
        candidate.gallery = [];
      }
    }

    res.json({
      status: 'success',
      data: candidates,
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 2. PROSES SWIPE (LIKE / PASS) & DETEKSI OTOMATIS MATCH
exports.swipeUser = async (req, res) => {
  const swiperId = req.user.id;
  const { targetId, action } = req.body; // action: 'like' atau 'pass'

  if (!targetId || !['like', 'pass'].includes(action)) {
    return res.status(400).json({
      status: 'error',
      message: 'targetId dan action (like/pass) wajib valid',
    });
  }

  try {
    // Simpan riwayat swipe
    await db.query(
      `INSERT INTO swipes (swiper_id, target_id, action)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE action = VALUES(action)`,
      [swiperId, targetId, action]
    );

    let isMatch = false;
    let matchId = null;

    if (action === 'like') {
      // Cek apakah target juga pernah 'like' user ini
      const [mutual] = await db.query(
        `SELECT id FROM swipes
         WHERE swiper_id = ? AND target_id = ? AND action = 'like'`,
        [targetId, swiperId]
      );

      if (mutual.length > 0) {
        isMatch = true;
        // Cek apakah record match sudah ada
        const [existingMatch] = await db.query(
          `SELECT id FROM matches
           WHERE (user1_id = ? AND user2_id = ?) OR (user1_id = ? AND user2_id = ?)`,
          [swiperId, targetId, targetId, swiperId]
        );

        if (existingMatch.length > 0) {
          matchId = existingMatch[0].id;
        } else {
          const [newMatch] = await db.query(
            'INSERT INTO matches (user1_id, user2_id) VALUES (?, ?)',
            [swiperId, targetId]
          );
          matchId = newMatch.insertId;
        }
      }
    }

    res.json({
      status: 'success',
      isMatch,
      matchId,
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 3. RESET SWIPE (Tombol Ulangi Profil di DiscoveryPage)
exports.resetSwipes = async (req, res) => {
  const userId = req.user.id;

  try {
    await db.query('DELETE FROM swipes WHERE swiper_id = ?', [userId]);
    res.json({
      status: 'success',
      message: 'Riwayat swipe berhasil direset',
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};