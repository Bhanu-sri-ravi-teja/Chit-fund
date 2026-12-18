const { POOLS, getModels } = require('../models/pools');

function ctx(req) {
  const pool = Number(req.query.pool) || 100000;
  const cfg = POOLS[pool];
  if (!cfg) throw new Error('Unknown pool');
  return { cfg, ...getModels(pool) };
}

// Sum of (paid - due) over all paid months up to and including `upTo`
// negative = still owes, positive = paid extra
function balanceUpTo(member, monthDocs, upTo) {
  let balance = 0;
  for (const md of monthDocs) {
    if (md.month > upTo) break;
    const p = (member.payments || []).find((x) => x.month === md.month);
    if (!p) continue;
    balance += p.amount - md.duePerShare * member.shares;
  }
  return balance;
}

// GET /api/ledger/:month
exports.getLedger = async (req, res) => {
  try {
    const { cfg, Member, Month } = ctx(req);
    const month = Number(req.params.month);
    const info = await Month.findOne({ month });
    const members = await Member.find().sort({ memberNo: 1 });

    const base = {
      month,
      chitPool: cfg.total,
      commission: cfg.commission,
      chitSize: cfg.size,
      totalMembers: members.length,
    };

    if (!info) {
      return res.json({
        ...base, recorded: false, duePerShare: null, bidAmount: null,
        paidCount: 0, members: [],
      });
    }

    const monthDocs = await Month.find({ month: { $lte: month } }).sort({ month: 1 });

    const rows = members.map((m) => {
      const p = (m.payments || []).find((x) => x.month === month);
      const expected = info.duePerShare * m.shares; // payable never changes
      return {
        memberNo: m.memberNo,
        name: m.name,
        phone: m.phone,
        shares: m.shares,
        expected,
        amount: p && p.amount != null ? p.amount : expected,
        diff: p ? balanceUpTo(m, monthDocs, month) : 0, // total balance so far
        status: p ? 'Paid' : 'Pending',
        paidDate: p ? p.date : null,
        onlinePayment: p ? p.onlinePayment ?? null : null,
      };
    });

    res.json({
      ...base,
      recorded: true,
      duePerShare: info.duePerShare,
      bidAmount: info.bidAmount,
      paidCount: rows.filter((r) => r.status === 'Paid').length,
      members: rows,
    });
  } catch (e) {
    res.status(500).json({ message: e.message });
  }
};

// POST /api/ledger/month
exports.saveMonth = async (req, res) => {
  try {
    const { cfg, Month } = ctx(req);
    const month = Number(req.body.month);
    const bidAmount = Number(req.body.bidAmount);

    if (!month || !bidAmount)
      return res.status(400).json({ message: 'month and bidAmount are required' });
    if (bidAmount <= cfg.commission || bidAmount > cfg.total)
      return res.status(400).json({ message: 'Invalid bid amount' });

    const edited = Number(req.body.duePerShare);
    const duePerShare =
      edited > 0
        ? Math.round(edited)
        : Math.round((cfg.total - (bidAmount - cfg.commission)) / cfg.size);

    await Month.updateOne(
      { month },
      { $set: { duePerShare, bidAmount } },
      { upsert: true }
    );
    res.json({ message: 'Month saved', duePerShare, bidAmount });
  } catch (e) {
    res.status(500).json({ message: e.message });
  }
};

// POST /api/ledger/pay
exports.recordPayment = async (req, res) => {
  try {
    const { Member, Month } = ctx(req);
    const memberNo = Number(req.body.memberNo);
    const month = Number(req.body.month);
    const amount = Number(req.body.amount);
    const onlinePayment = req.body.onlinePayment === true;

    if (!memberNo || !month || !amount)
      return res.status(400).json({ message: 'memberNo, month and amount are required' });

    const info = await Month.findOne({ month });
    if (!info) return res.status(400).json({ message: 'Record the month first' });

    const member = await Member.findOne({ memberNo });
    if (!member) return res.status(404).json({ message: 'Member not found' });

    const monthDocs = await Month.find().sort({ month: 1 });
    const expected = info.duePerShare * member.shares;
    const balance = balanceUpTo(member, monthDocs, month - 1) + (amount - expected);

    const result = await Member.updateOne(
      { memberNo, 'payments.month': { $ne: month } },
      { $push: { payments: { month, amount, date: new Date(), onlinePayment, balance } } }
    );

    if (result.matchedCount === 0)
      return res.status(400).json({ message: 'Already paid' });

    const updated = await Member.findOne({ memberNo });
    await Member.updateOne(
      { memberNo },
      { $set: { balance: balanceUpTo(updated, monthDocs, 9999) } }
    );

    res.json({ message: 'Payment recorded', balance });
  } catch (e) {
    res.status(500).json({ message: e.message });
  }
};

// GET /api/ledger/members/all
exports.getMembers = async (req, res) => {
  try {
    const { Member } = ctx(req);
    const members = await Member.find().sort({ memberNo: 1 });
    res.json(
      members.map((m) => ({
        memberNo: m.memberNo,
        name: m.name,
        phone: m.phone,
        shares: m.shares,
        notes: m.notes || '',
        paidMonths: (m.payments || []).length,
      }))
    );
  } catch (e) {
    res.status(500).json({ message: e.message });
  }
};  

// PUT /api/ledger/pay  -> edit a recorded payment
exports.updatePayment = async (req, res) => {
  try {
    const { Member, Month } = ctx(req);
    const memberNo = Number(req.body.memberNo);
    const month = Number(req.body.month);
    const amount = Number(req.body.amount);
    const onlinePayment = req.body.onlinePayment === true;

    if (!memberNo || !month || !amount)
      return res.status(400).json({ message: 'memberNo, month and amount are required' });

    const member = await Member.findOne({ memberNo });
    if (!member) return res.status(404).json({ message: 'Member not found' });

    const p = member.payments.find((x) => x.month === month);
    if (!p) return res.status(404).json({ message: 'Payment not found' });

    p.amount = amount;
    p.onlinePayment = onlinePayment;

    // Recalculate running balances
    const monthDocs = await Month.find().sort({ month: 1 });
    for (const x of member.payments) x.balance = balanceUpTo(member, monthDocs, x.month);
    member.balance = balanceUpTo(member, monthDocs, 9999);

    await member.save();
    res.json({ message: 'Payment updated' });
  } catch (e) {
    res.status(500).json({ message: e.message });
  }
};