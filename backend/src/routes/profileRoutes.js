const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const profileController = require('../controllers/profileController');
const verifyToken = require('../middlewares/authMiddleware');

const uploadDir = path.join(__dirname, '../../uploads/profiles');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase() || '.jpg';
    cb(null, `user_${req.user.id}_${Date.now()}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 3 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowed = /jpeg|jpg|png|webp/;
    const isValid = allowed.test(path.extname(file.originalname).toLowerCase());
    if (isValid) return cb(null, true);
    cb(new Error('Format gambar harus JPG, PNG, atau WEBP'));
  },
});

router.get('/me', verifyToken, profileController.getMyProfile);
router.put('/update', verifyToken, profileController.updateProfile);
router.post('/photo', verifyToken, upload.single('photo'), profileController.uploadPhoto);
router.post('/gallery', verifyToken, upload.single('photo'), profileController.uploadGalleryPhoto);
router.get('/:userId', verifyToken, profileController.getUserProfileById);

module.exports = router;