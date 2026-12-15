const mongoose = require('mongoose');

const memberSchema = new mongoose.Schema(
    {
        memberNo: Number,
        name: String,
        phone: String,
        shares: Number,
        notes: String,
        payments: [{ month: Number, amount: Number, date: Date, onlinePayment: Boolean}],
    },
    {
        collection: 'Members_records'
    }
);

module.exports = mongoose.model('Member', memberSchema);