import 'package:flutter/material.dart';

const _green = Color(0xFF157A52);
const _gray = Color(0xFF5C635E);
const _ink = Color(0xFF141816);
const _cardBg = Color(0xFFF4F6F2);

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

// Small bar at the top of every sheet
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFD6DBD5),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

// Purple "₹" badge used instead of a logo
class _PayBadge extends StatelessWidget {
  final double size;
  const _PayBadge({this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF5F259F),
        shape: BoxShape.circle,
      ),
      child: Text(
        '₹',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.6,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ---------- Payment sheet ----------
class PaymentInput {
  final int amount;
  final bool online;
  const PaymentInput(this.amount, this.online);
}

Future<PaymentInput?> showPaymentSheet(
  BuildContext context, {
  required String name,
  required int expected,
}) {
  return showModalBottomSheet<PaymentInput>(
    context: context,
    isScrollControlled: true,
    shape: _sheetShape,
    builder: (_) => _PaymentSheet(name: name, expected: expected),
  );
}

class _PaymentSheet extends StatefulWidget {
  final String name;
  final int expected;
  const _PaymentSheet({required this.name, required this.expected});

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  late final TextEditingController _c = TextEditingController(
    text: '${widget.expected}',
  );
  bool _online = false; // off = Cash, on = PhonePe (online)

  int get _amount => int.tryParse(_c.text) ?? 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = _amount - widget.expected;
    final diffText = diff == 0
        ? 'Exact amount'
        : (diff > 0 ? '(+$diff)' : '($diff)');

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Handle(),

          // Title + member name
          Text(
            'Record payment',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(widget.name, style: const TextStyle(color: _gray, fontSize: 14)),
          const SizedBox(height: 24),

          // Amount field
          TextField(
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              labelText: 'Amount paid',
              prefixText: '₹ ',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // Due row
          Row(
            children: [
              const Text('Due:', style: TextStyle(fontSize: 15, color: _gray)),
              const SizedBox(width: 10),
              Text(
                '₹${widget.expected}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                diffText,
                style: const TextStyle(color: _gray, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // PhonePe row inside a light card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E5DF)),
            ),
            child: Row(
              children: [
                const _PayBadge(size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Phonepe',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _online ? 'Paid online' : 'Paid in cash',
                        style: const TextStyle(color: _gray, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _online,
                  activeColor: Colors.white,
                  activeTrackColor: _green,
                  onChanged: (v) => setState(() => _online = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Add button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _amount > 0
                  ? () => Navigator.pop(context, PaymentInput(_amount, _online))
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Month sheet ----------
class MonthInput {
  final int bid, due;
  const MonthInput(this.bid, this.due);
}

Future<MonthInput?> showMonthSheet(
  BuildContext context, {
  required int month,
  required int total,
  required int commission,
  required int size,
}) {
  return showModalBottomSheet<MonthInput>(
    context: context,
    isScrollControlled: true,
    shape: _sheetShape,
    builder: (_) => _MonthSheet(
      month: month,
      total: total,
      commission: commission,
      size: size,
    ),
  );
}

class _MonthSheet extends StatefulWidget {
  final int month, total, commission, size;
  const _MonthSheet({
    required this.month,
    required this.total,
    required this.commission,
    required this.size,
  });

  @override
  State<_MonthSheet> createState() => _MonthSheetState();
}

class _MonthSheetState extends State<_MonthSheet> {
  final _bid = TextEditingController();
  final _due = TextEditingController();
  bool _editing = false;

  bool get _isHalfPool => widget.total == 50000;

  int get _enteredBid => int.tryParse(_bid.text) ?? 0;

  // When pool is 50,000, halve the entered 1,00,000-scale bid (e.g., 20500 -> 10250)
  int get _effectiveBid => _isHalfPool ? (_enteredBid ~/ 2) : _enteredBid;

  // Scale commission proportionally if 3500 was passed for a 50,000 pool
  int get _effectiveCommission =>
      (_isHalfPool && widget.commission == 3500) ? 1750 : widget.commission;

  bool get _bidValid =>
      _effectiveBid > _effectiveCommission && _effectiveBid <= widget.total;

  // Exact value, may have decimals (e.g. 2075 for 50k pool with 20500 input -> 10250 bid)
  double get _exact =>
      (widget.total - (_effectiveBid - _effectiveCommission)) / widget.size;

  // Due that will be saved: typed value when editing, else rounded calculation
  int get _finalDue => _editing
      ? (int.tryParse(_due.text) ?? 0)
      : (_bidValid ? _exact.round() : 0);

  bool get _canSave => _bidValid && _finalDue > 0;

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  void _startEdit() {
    _due.text = '${_exact.round()}';
    setState(() => _editing = true);
  }

  void _cancelEdit() => setState(() => _editing = false);

  @override
  void dispose() {
    _bid.dispose();
    _due.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = _bidValid && _finalDue > 0 ? _finalDue - _exact : 0.0;
    final diffText = diff.abs() < 0.005
        ? 'Same as calculated'
        : '${diff > 0 ? '+' : ''}${_fmt(diff)} per share';

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Handle(),
          Text(
            'Month ${widget.month} details',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _bid,
            autofocus: true,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Bid amount',
              prefixText: '₹ ',
              border: const OutlineInputBorder(),
            ),
          ),
          if (_isHalfPool && _enteredBid > 0) ...[
            const SizedBox(height: 8),
            Text(
              '50k Pool Bid: ₹$_effectiveBid',
              style: const TextStyle(
                color: _green,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Calculated due (exact)
          Row(
            children: [
              const Text(
                'Calculated due:',
                style: TextStyle(fontSize: 15, color: _gray),
              ),
              const SizedBox(width: 10),
              Text(
                _bidValid ? '₹${_fmt(_exact)}' : '—',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Due per share: locked, or editable after tapping the icon
          if (!_editing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E5DF)),
              ),
              child: Row(
                children: [
                  const Text(
                    'Due per share:',
                    style: TextStyle(fontSize: 15, color: _gray),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _bidValid ? '₹${_exact.round()}' : '—',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Edit due',
                    onPressed: _bidValid ? _startEdit : null,
                    icon: const Icon(Icons.edit, size: 20),
                    color: _green,
                  ),
                ],
              ),
            )
          else ...[
            TextField(
              controller: _due,
              autofocus: true,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Due per share (edit to round)',
                prefixText: '₹ ',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Use calculated',
                  onPressed: _cancelEdit,
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _finalDue > 0 ? diffText : '',
              style: const TextStyle(color: _gray, fontSize: 13),
            ),
          ],
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canSave
                  ? () => Navigator.pop(
                      context,
                      MonthInput(_effectiveBid, _finalDue),
                    )
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Save',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChitMonthSummary {
  final int bidAmount;
  final int commission;
  final int netDeduction;
  final int netPool;
  final double monthDue;

  const ChitMonthSummary({
    required this.bidAmount,
    required this.commission,
    required this.netDeduction,
    required this.netPool,
    required this.monthDue,
  });
}

class ChitCalculator {
  static ChitMonthSummary calculateFromBid({
    required int bidAmount,
    int totalPool = 100000,
    int commission = 3500,
    int memberCount = 20,
    bool inputIs100kScale = false,
  }) {
    final int scaledBid = (inputIs100kScale && totalPool == 50000)
        ? (bidAmount ~/ 2)
        : bidAmount;
    final int scaledCommission = (totalPool == 50000 && commission == 3500)
        ? 1750
        : commission;
    final int netDeduction = scaledBid - scaledCommission;
    final int netPool = totalPool - netDeduction;
    final double monthDue = memberCount > 0 ? netPool / memberCount : 0;

    return ChitMonthSummary(
      bidAmount: scaledBid,
      commission: scaledCommission,
      netDeduction: netDeduction,
      netPool: netPool,
      monthDue: monthDue,
    );
  }
}
