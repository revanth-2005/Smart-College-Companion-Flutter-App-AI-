const mongoose = require('mongoose');

const assignmentSchema = mongoose.Schema(
    {
        user: {
            type: mongoose.Schema.Types.ObjectId,
            required: true,
            ref: 'User',
        },
        title: {
            type: String,
            required: [true, 'Please add a title'],
        },
        subject: {
            type: String,
            required: [true, 'Please add a subject'],
        },
        dueDate: {
            type: Date,
            required: [true, 'Please add a due date'],
        },
        description: {
            type: String,
        },
        status: {
            type: String,
            enum: ['pending', 'completed', 'overdue'],
            default: 'pending',
        },
    },
    {
        timestamps: true,
    }
);

module.exports = mongoose.model('Assignment', assignmentSchema);
