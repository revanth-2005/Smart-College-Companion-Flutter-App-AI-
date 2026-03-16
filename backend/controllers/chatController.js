const Chat = require('../models/Chat');

const getChats = async (req, res) => {
    try {
        const chats = await Chat.find({ user: req.user.id }).sort('createdAt');
        res.status(200).json(chats);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const saveChat = async (req, res) => {
    try {
        if (!req.body.message) {
            return res.status(400).json({ message: 'Please add a message' });
        }

        const chat = await Chat.create({
            message: req.body.message,
            isUser: req.body.isUser !== undefined ? req.body.isUser : true,
            user: req.user.id,
        });

        res.status(201).json(chat);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const clearChats = async (req, res) => {
    try {
        await Chat.deleteMany({ user: req.user.id });
        res.status(200).json({ message: 'Chats cleared' });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

module.exports = {
    getChats,
    saveChat,
    clearChats,
};
