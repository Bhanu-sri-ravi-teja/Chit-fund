const mongoose = require('mongoose');

// Set the real commission and member count for each pool
const POOLS = {
  100000: { total: 100000, commission: 3500, size: 20,
            memberCol: 'Members_records', monthCol: 'Monthly_records' },
  50000:  { total: 50000, commission: 1750, size: 20, // placeholders, change these
            memberCol: 'Members_records_50000', monthCol: 'Monthly_records_50000' },
};

const memberSchema = new mongoose.Schema({
  memberNo: Number,
  name: String,
  phone: String,
  shares: Number,
  notes: String,
  balance: { type: Number, default: 0 }, // latest running balance (- = owes)
  payments: [{
    month: Number,
    amount: Number,
    date: Date,
    onlinePayment: Boolean,
    balance: Number, // balance after this payment
  }],
});

const monthSchema = new mongoose.Schema({
  month: Number,
  duePerShare: Number,
  bidAmount: Number,
});

const cache = {};
function getModels(pool) {
  if (cache[pool]) return cache[pool];
  const cfg = POOLS[pool];
  cache[pool] = {
    Member: mongoose.model(`Member_${pool}`, memberSchema, cfg.memberCol),
    Month: mongoose.model(`Month_${pool}`, monthSchema, cfg.monthCol),
  };
  return cache[pool];
}

module.exports = { POOLS, getModels };