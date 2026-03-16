const express = require('express');
const router = express.Router();
const {
    getNotes,
    setNote,
    updateNote,
    deleteNote,
} = require('../controllers/noteController');
const { protect } = require('../middleware/authMiddleware');

/**
 * @swagger
 * /api/notes:
 *   get:
 *     summary: Get user notes
 *     tags: [Notes]
 *     responses:
 *       200:
 *         description: List of notes
 *   post:
 *     summary: Create a note
 *     tags: [Notes]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - title
 *               - content
 *               - subject
 *             properties:
 *               title:
 *                 type: string
 *               content:
 *                 type: string
 *               subject:
 *                 type: string
 *               color:
 *                 type: string
 *     responses:
 *       201:
 *         description: The created note
 */
router.route('/').get(protect, getNotes).post(protect, setNote);

/**
 * @swagger
 * /api/notes/{id}:
 *   put:
 *     summary: Update a note
 *     tags: [Notes]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               title:
 *                 type: string
 *               content:
 *                 type: string
 *               subject:
 *                 type: string
 *               color:
 *                 type: string
 *     responses:
 *       200:
 *         description: The updated note
 *   delete:
 *     summary: Delete a note
 *     tags: [Notes]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Note deleted
 */
router.route('/:id').put(protect, updateNote).delete(protect, deleteNote);

module.exports = router;
