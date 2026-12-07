const db = require('../config/db');

// 1. AMBIL SEMUA KOMUNITAS + JUMLAH ANGGOTA REAL + STATUS JOIN USER
exports.getCommunities = async (req, res) => {
  const userId = req.user.id;
  try {
    const [rows] = await db.query(
      `SELECT 
        c.id,
        c.creator_id,
        c.name,
        c.description,
        u_creator.name AS creatorName,
        (SELECT COUNT(*) FROM community_members cm WHERE cm.community_id = c.id) AS memberCount,
        (SELECT m.message FROM community_messages m WHERE m.community_id = c.id ORDER BY m.id DESC LIMIT 1) AS lastMessage,
        (SELECT u.name FROM community_messages m JOIN users u ON m.sender_id = u.id WHERE m.community_id = c.id ORDER BY m.id DESC LIMIT 1) AS lastSender,
        EXISTS(
          SELECT 1 FROM community_members cm2 
          WHERE cm2.community_id = c.id AND cm2.user_id = ?
        ) AS isJoined
       FROM communities c
       JOIN users u_creator ON c.creator_id = u_creator.id
       ORDER BY c.id DESC`,
      [userId]
    );

    const formatted = rows.map((r) => ({
      id: r.id,
      creatorId: r.creator_id,
      isOwner: r.creator_id === userId,
      isJoined: r.isJoined === 1 || r.creator_id === userId,
      name: r.name,
      description: r.description,
      members: `${r.memberCount} anggota • Dibuat oleh ${r.creatorName}`,
      lastMessage: r.lastMessage
        ? `${r.lastSender}: ${r.lastMessage}`
        : r.description || 'Belum ada pesan di komunitas ini',
    }));

    res.json({ status: 'success', data: formatted });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 2. BUAT KOMUNITAS BARU OLEH USER LOGIN
exports.createCommunity = async (req, res) => {
  const userId = req.user.id;
  const { name, description } = req.body;

  if (!name || !name.trim()) {
    return res.status(400).json({ status: 'error', message: 'Nama komunitas wajib diisi' });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO communities (creator_id, name, description) VALUES (?, ?, ?)',
      [userId, name.trim(), description?.trim() || 'Selamat datang di komunitas!']
    );
    const communityId = result.insertId;

    await db.query(
      'INSERT INTO community_members (community_id, user_id, role) VALUES (?, ?, ?)',
      [communityId, userId, 'admin']
    );

    await db.query(
      'INSERT INTO community_messages (community_id, sender_id, message) VALUES (?, ?, ?)',
      [
        communityId,
        userId,
        description?.trim() || 'Halo semuanya! Selamat datang di komunitas baru ini 🎉',
      ]
    );

    res.json({ status: 'success', data: { id: communityId } });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 3. GABUNG KOMUNITAS
exports.joinCommunity = async (req, res) => {
  const userId = req.user.id;
  const { communityId } = req.params;

  try {
    await db.query(
      'INSERT IGNORE INTO community_members (community_id, user_id, role) VALUES (?, ?, ?)',
      [communityId, userId, 'member']
    );
    res.json({ status: 'success', message: 'Berhasil bergabung ke komunitas' });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 4. AMBIL RIWAYAT CHAT KOMUNITAS (JOIN KE TABEL USERS ASLI)
exports.getCommunityMessages = async (req, res) => {
  const userId = req.user.id;
  const { communityId } = req.params;

  try {
    const [rows] = await db.query(
      `SELECT m.id, m.sender_id, u.name AS senderName, m.message, m.created_at
       FROM community_messages m
       JOIN users u ON m.sender_id = u.id
       WHERE m.community_id = ?
       ORDER BY m.id ASC`,
      [communityId]
    );

    const messages = rows.map((m) => ({
      id: m.id,
      senderName: m.senderName,
      message: m.message,
      isMe: m.sender_id === userId,
      createdAt: m.created_at,
    }));

    res.json({ status: 'success', data: messages });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};

// 5. KIRIM PESAN KE KOMUNITAS
exports.sendCommunityMessage = async (req, res) => {
  const userId = req.user.id;
  const { communityId } = req.params;
  const { message } = req.body;

  if (!message || !message.trim()) {
    return res.status(400).json({ status: 'error', message: 'Pesan tidak boleh kosong' });
  }

  try {
    const [userRows] = await db.query('SELECT name FROM users WHERE id = ?', [userId]);
    const senderName = userRows[0]?.name || 'Pengguna';

    const [result] = await db.query(
      'INSERT INTO community_messages (community_id, sender_id, message) VALUES (?, ?, ?)',
      [communityId, userId, message.trim()]
    );

    res.json({
      status: 'success',
      data: {
        id: result.insertId,
        senderName,
        message: message.trim(),
        isMe: true,
        createdAt: new Date().toISOString(),
      },
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
};