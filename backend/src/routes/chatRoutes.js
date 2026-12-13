const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');
const verifyToken = require('../middlewares/authMiddleware');

router.get('/matches', verifyToken, chatController.getMatches);
router.get('/messages/:matchId', verifyToken, chatController.getMessages);
router.post('/messages', verifyToken, chatController.sendMessage);
router.get('/search-users', verifyToken, chatController.searchUsers);
router.post('/add-friend', verifyToken, chatController.addFriendByUserId);
router.delete('/messages/:messageId', verifyToken, chatController.deleteMessage);
router.delete('/matches/:matchId', verifyToken, chatController.deleteChatRoom);

module.exports = router;