const express = require('express');
const router = express.Router();
const {
    getAssignments,
    setAssignment,
    updateAssignment,
    deleteAssignment,
} = require('../controllers/assignmentController');
const { protect } = require('../middleware/authMiddleware');

/**
 * @swagger
 * /api/assignments:
 *   get:
 *     summary: Get user assignments
 *     tags: [Assignments]
 *     responses:
 *       200:
 *         description: List of assignments
 *   post:
 *     summary: Create an assignment
 *     tags: [Assignments]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - title
 *               - subject
 *               - dueDate
 *             properties:
 *               title:
 *                 type: string
 *               subject:
 *                 type: string
 *               dueDate:
 *                 type: string
 *                 format: date-time
 *               description:
 *                 type: string
 *               status:
 *                 type: string
 *                 enum: [pending, completed, overdue]
 *     responses:
 *       201:
 *         description: The created assignment
 */
router.route('/').get(protect, getAssignments).post(protect, setAssignment);

/**
 * @swagger
 * /api/assignments/{id}:
 *   put:
 *     summary: Update an assignment
 *     tags: [Assignments]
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
 *               subject:
 *                 type: string
 *               dueDate:
 *                 type: string
 *                 format: date-time
 *               description:
 *                 type: string
 *               status:
 *                 type: string
 *                 enum: [pending, completed, overdue]
 *     responses:
 *       200:
 *         description: The updated assignment
 *   delete:
 *     summary: Delete an assignment
 *     tags: [Assignments]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Assignment deleted
 */
router.route('/:id').put(protect, updateAssignment).delete(protect, deleteAssignment);

module.exports = router;
