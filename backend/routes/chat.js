const express = require('express');
const router = express.Router();
const {
    getChats,
    saveChat,
    clearChats,
} = require('../controllers/chatController');
const { protect } = require('../middleware/authMiddleware');

router.route('/').get(protect, getChats).post(protect, saveChat).delete(protect, clearChats);

module.exports = router;
