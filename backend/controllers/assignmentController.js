const Assignment = require('../models/Assignment');

const getAssignments = async (req, res) => {
    try {
        const assignments = await Assignment.find({ user: req.user.id });
        res.status(200).json(assignments);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const setAssignment = async (req, res) => {
    try {
        if (!req.body.title || !req.body.subject || !req.body.dueDate) {
            return res.status(400).json({ message: 'Please add all required fields' });
        }

        const assignment = await Assignment.create({
            title: req.body.title,
            subject: req.body.subject,
            dueDate: req.body.dueDate,
            description: req.body.description,
            status: req.body.status,
            user: req.user.id,
        });

        res.status(201).json(assignment);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const updateAssignment = async (req, res) => {
    try {
        const assignment = await Assignment.findById(req.params.id);

        if (!assignment) {
            return res.status(404).json({ message: 'Assignment not found' });
        }

        if (assignment.user.toString() !== req.user.id) {
            return res.status(401).json({ message: 'User not authorized' });
        }

        const updatedAssignment = await Assignment.findByIdAndUpdate(
            req.params.id,
            req.body,
            { new: true }
        );

        res.status(200).json(updatedAssignment);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const deleteAssignment = async (req, res) => {
    try {
        const assignment = await Assignment.findById(req.params.id);

        if (!assignment) {
            return res.status(404).json({ message: 'Assignment not found' });
        }

        if (assignment.user.toString() !== req.user.id) {
            return res.status(401).json({ message: 'User not authorized' });
        }

        await assignment.deleteOne();

        res.status(200).json({ id: req.params.id });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

module.exports = {
    getAssignments,
    setAssignment,
    updateAssignment,
    deleteAssignment,
};
