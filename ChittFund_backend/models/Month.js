const mongoose  = require("mongoose");

const monthSchema = new mongoose.Schema(
    {
        month: Number,
        bidAmount: Number,
        duePerShare: Number
    },
    {
        collection: 'Monthly_records'
    }
);

module.exports = mongoose.model('Month', monthSchema);