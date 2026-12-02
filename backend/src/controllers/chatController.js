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