const db = require('../config/db');

// 1. AMBIL DAFTAR MATCH UNTUK TAB OBROLAN
exports.getMatches = async (req, res) => {
  const userId = req.user.id;

  try {
    const [rows] = await db.query(
      `SELECT 
         m.id AS matchId,
         u.id AS partnerId,
         u.name AS partnerName,
         u.username AS partnerUsername,
         u.city AS partnerCity,
         u.photo_url AS partnerPhoto,
         (SELECT message FROM messages WHERE match_id = m.id ORDER BY sent_at DESC LIMIT 1) AS lastMessage,
         (SELECT sent_at FROM messages WHERE match_id = m.id ORDER BY sent_at DESC LIMIT 1) AS lastTime
       FROM matches m
       JOIN users u ON u.id = IF(m.user1_id = ?, m.user2_id, m.user1_id)
       WHERE m.user1_id = ? OR m.user2_id = ?
       ORDER BY COALESCE(lastTime, m.matched_at) DESC`,
      [userId, userId, userId]
    );

    res.json({
      status: 'success',
      data: rows,
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 2. AMBIL RIWAYAT PESAN DALAM SATU ROOM
exports.getMessages = async (req, res) => {
  const currentUserId = req.user.id;
  const { matchId } = req.params;

  try {
    const [rows] = await db.query(
      `SELECT m.id, m.match_id, m.sender_id, u.name AS senderName, m.message, m.sent_at
       FROM messages m
       JOIN users u ON u.id = m.sender_id
       WHERE m.match_id = ?
       ORDER BY m.sent_at ASC`,
      [matchId]
    );

    const messages = rows.map((msg) => ({
      id: msg.id,
      matchId: msg.match_id,
      senderId: msg.sender_id,
      senderName: msg.senderName,
      message: msg.message,
      isMe: Number(msg.sender_id) === Number(currentUserId),
      createdAt: msg.sent_at,
    }));

    res.json({
      status: 'success',
      data: messages,
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 3. KIRIM PESAN BARU
exports.sendMessage = async (req, res) => {
  const senderId = req.user.id;
  const { matchId, message } = req.body;

  if (!matchId || !message || !message.trim()) {
    return res.status(400).json({
      status: 'error',
      message: 'matchId dan isi pesan tidak boleh kosong',
    });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO messages (match_id, sender_id, message) VALUES (?, ?, ?)',
      [matchId, senderId, message.trim()]
    );

    res.status(201).json({
      status: 'success',
      data: {
        id: result.insertId,
        matchId: Number(matchId),
        senderId: Number(senderId),
        message: message.trim(),
        isMe: true,
        createdAt: new Date().toISOString(),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 4. CARI USER BERDASARKAN @USERNAME ATAU NAMA
exports.searchUsers = async (req, res) => {
  const userId = req.user.id;
  const rawQuery = (req.query.q || '').replace(/^@/, '').trim();

  if (!rawQuery) {
    return res.json({ status: 'success', data: [] });
  }

  try {
    const keyword = `%${rawQuery}%`;
    const [rows] = await db.query(
      `SELECT 
        u.id,
        u.name,
        u.username,
        u.city,
        u.bio,
        u.photo_url,
        (
          SELECT m.id FROM matches m
          WHERE (m.user1_id = ? AND m.user2_id = u.id)
             OR (m.user1_id = u.id AND m.user2_id = ?)
          LIMIT 1
        ) AS existingMatchId
       FROM users u
       WHERE u.id != ?
         AND (u.username LIKE ? OR u.name LIKE ?)
       LIMIT 20`,
      [userId, userId, userId, keyword, keyword]
    );

    const formatted = rows.map((u) => ({
      id: u.id,
      name: u.name,
      username: u.username ? `@${u.username}` : `@user_${u.id}`,
      city: u.city || 'Indonesia',
      bio: u.bio || 'Halo, salam kenal!',
      photoUrl: u.photo_url || null,
      isFriend: u.existingMatchId != null,
      matchId: u.existingMatchId,
    }));

    res.json({ status: 'success', data: formatted });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 5. TAMBAH TEMAN LANGSUNG VIA USERNAME (BUAT MATCH + SWIPE MUTUAL)
exports.addFriendByUserId = async (req, res) => {
  const userId = req.user.id;
  const { targetId } = req.body;

  if (!targetId || Number(targetId) === userId) {
    return res.status(400).json({ status: 'error', message: 'User tidak valid' });
  }

  try {
    const [existing] = await db.query(
      `SELECT id FROM matches 
       WHERE (user1_id = ? AND user2_id = ?) OR (user1_id = ? AND user2_id = ?)`,
      [userId, targetId, targetId, userId]
    );

    if (existing.length > 0) {
      return res.json({
        status: 'success',
        data: { matchId: existing[0].id, alreadyFriend: true },
      });
    }

    // Buat match langsung agar chat room langsung aktif
    const [result] = await db.query(
      'INSERT INTO matches (user1_id, user2_id) VALUES (?, ?)',
      [userId, targetId]
    );

    // Opsional: catat ke tabel swipes jika struktur kolomnya sesuai
    try {
      await db.query(
        `INSERT IGNORE INTO swipes (swiper_id, target_id, action) VALUES (?, ?, 'like'), (?, ?, 'like')`,
        [userId, targetId, targetId, userId]
      );
    } catch (_) {
      // Abaikan jika nama kolom tabel swipes berbeda
    }

    res.json({
      status: 'success',
      data: { matchId: result.insertId, alreadyFriend: false },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 6. HAPUS SATU PESAN TERTENTU (Hanya pengirim pesan yang bisa menghapus)
exports.deleteMessage = async (req, res) => {
  const userId = req.user.id;
  const { messageId } = req.params;

  try {
    const [rows] = await db.query(
      'SELECT sender_id FROM messages WHERE id = ?',
      [messageId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ status: 'error', message: 'Pesan tidak ditemukan' });
    }

    if (Number(rows[0].sender_id) !== Number(userId)) {
      return res.status(403).json({
        status: 'error',
        message: 'Kamu hanya bisa menghapus pesanmu sendiri',
      });
    }

    await db.query('DELETE FROM messages WHERE id = ?', [messageId]);

    res.json({
      status: 'success',
      message: 'Pesan berhasil dihapus',
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 7. HAPUS SELURUH OBROLAN / MATCH (Bersihkan isi pesan atau hapus match)
exports.deleteChatRoom = async (req, res) => {
  const userId = req.user.id;
  const { matchId } = req.params;

  try {
    const [matches] = await db.query(
      'SELECT id FROM matches WHERE id = ? AND (user1_id = ? OR user2_id = ?)',
      [matchId, userId, userId]
    );

    if (matches.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'Ruang obrolan tidak ditemukan',
      });
    }

    // Hapus seluruh pesan dan data match terkait
    await db.query('DELETE FROM messages WHERE match_id = ?', [matchId]);
    await db.query('DELETE FROM matches WHERE id = ?', [matchId]);

    res.json({
      status: 'success',
      message: 'Obrolan berhasil dihapus',
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};