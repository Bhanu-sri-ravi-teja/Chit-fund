const { POOLS, getModels } = require('../models/pools');

// Reads ?pool=100000 or ?pool=50000 (default 100000)
function ctx(req) {
  const pool = Number(req.query.pool) || 100000;
  const cfg = POOLS[pool];
  if (!cfg) throw new Error('Unknown pool');
  return { cfg, ...getModels(pool) };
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

    const rows = members.map((m) => {
      const p = (m.payments || []).find((x) => x.month === month);
      const expected = info.duePerShare * m.shares;
      const paidAmount = p && p.amount != null ? p.amount : expected;
      return {
        memberNo: m.memberNo,
        name: m.name,
        phone: m.phone,
        shares: m.shares,
        expected,
        amount: paidAmount,
        diff: p ? paidAmount - expected : 0,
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

    // Use the edited due if sent, otherwise calculate and round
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
    const { Member } = ctx(req);
    const memberNo = Number(req.body.memberNo);
    const month = Number(req.body.month);
    const amount = Number(req.body.amount);
    const onlinePayment = req.body.onlinePayment === true;

    if (!memberNo || !month || !amount)
      return res.status(400).json({ message: 'memberNo, month and amount are required' });

    const result = await Member.updateOne(
      { memberNo, 'payments.month': { $ne: month } },
      { $push: { payments: { month, amount, date: new Date(), onlinePayment } } }
    );

    if (result.matchedCount === 0) {
      const exists = await Member.exists({ memberNo });
      return res
        .status(exists ? 400 : 404)
        .json({ message: exists ? 'Already paid' : 'Member not found' });
    }
    res.json({ message: 'Payment recorded' });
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