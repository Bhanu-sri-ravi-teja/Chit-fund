const mongoose  = require("mongoose");

const monthSchema = new mongoose.Schema(
    {
        month: Number,
        duePerShare: Number,
        bidAmount: Number
    },
    {
        collection: 'Monthly_records'
    }
);

module.exports = mongoose.model('Month', monthSchema);