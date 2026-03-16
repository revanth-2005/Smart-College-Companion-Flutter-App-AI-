const Attendance = require('../models/Attendance');

const getAttendance = async (req, res) => {
    try {
        const attendanceRecords = await Attendance.find({ user: req.user.id });
        res.status(200).json(attendanceRecords);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const setAttendance = async (req, res) => {
    try {
        if (!req.body.subject) {
            return res.status(400).json({ message: 'Please add a subject' });
        }

        const attendance = await Attendance.create({
            subject: req.body.subject,
            totalClasses: req.body.totalClasses || 0,
            classesAttended: req.body.classesAttended || 0,
            user: req.user.id,
        });

        res.status(201).json(attendance);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const updateAttendance = async (req, res) => {
    try {
        const attendance = await Attendance.findById(req.params.id);

        if (!attendance) {
            return res.status(404).json({ message: 'Attendance record not found' });
        }

        if (attendance.user.toString() !== req.user.id) {
            return res.status(401).json({ message: 'User not authorized' });
        }

        const updatedAttendance = await Attendance.findByIdAndUpdate(
            req.params.id,
            req.body,
            { new: true }
        );

        res.status(200).json(updatedAttendance);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

const deleteAttendance = async (req, res) => {
    try {
        const attendance = await Attendance.findById(req.params.id);

        if (!attendance) {
            return res.status(404).json({ message: 'Attendance record not found' });
        }

        if (attendance.user.toString() !== req.user.id) {
            return res.status(401).json({ message: 'User not authorized' });
        }

        await attendance.deleteOne();

        res.status(200).json({ id: req.params.id });
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

module.exports = {
    getAttendance,
    setAttendance,
    updateAttendance,
    deleteAttendance,
};
