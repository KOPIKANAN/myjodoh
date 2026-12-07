const express = require('express');
const router = express.Router();
const communityController = require('../controllers/communityController');
const verifyToken = require('../middlewares/authMiddleware');

router.get('/', verifyToken, communityController.getCommunities);
router.post('/', verifyToken, communityController.createCommunity);
router.post('/:communityId/join', verifyToken, communityController.joinCommunity);
router.get('/:communityId/messages', verifyToken, communityController.getCommunityMessages);
router.post('/:communityId/messages', verifyToken, communityController.sendCommunityMessage);

module.exports = router;