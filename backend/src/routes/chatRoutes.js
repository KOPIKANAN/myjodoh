const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');
const verifyToken = require('../middlewares/authMiddleware');

router.get('/matches', verifyToken, chatController.getMatches);
router.get('/messages/:matchId', verifyToken, chatController.getMessages);
router.post('/messages', verifyToken, chatController.sendMessage);

module.exports = router;