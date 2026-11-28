const express = require('express');
const router = express.Router();
const discoveryController = require('../controllers/discoveryController');
const verifyToken = require('../middlewares/authMiddleware');

router.get('/candidates', verifyToken, discoveryController.getCandidates);
router.post('/swipe', verifyToken, discoveryController.swipeUser);
router.post('/reset', verifyToken, discoveryController.resetSwipes);

module.exports = router;