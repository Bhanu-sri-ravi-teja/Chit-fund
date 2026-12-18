import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:frontend/models/ledger_model.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/widgets/member_payment_card.dart';
import 'package:frontend/widgets/record_sheets.dart';
import 'package:frontend/widgets/stat_card.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  static const int totalMonths = 20;

  int pool = 100000;

  // Month 1 start date for each pool (50000 date is a guess, change it)
  DateTime get chitStart =>
      pool == 100000 ? DateTime(2026, 8, 9) : DateTime(2026, 8, 5);

  final _api = ApiService();
  final _money = NumberFormat.decimalPattern('en_IN');
  final _dateFmt = DateFormat('dd MMM yy');
  final _monthScroll = ScrollController();

  late int selectedMonth = _currentChitMonth();
  late Future<Ledger> _future;

  @override
  void initState() {
    super.initState();
    ApiService.pool = pool;
    _future = _api.getLedger(selectedMonth);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToMonth());
  }

  @override
  void dispose() {
    _monthScroll.dispose();
    super.dispose();
  }

  void _scrollToMonth() {
    if (!_monthScroll.hasClients) return;
    final target = ((selectedMonth - 1) * 78.0).clamp(
      0.0,
      _monthScroll.position.maxScrollExtent,
    );
    _monthScroll.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  int _currentChitMonth() {
    final now = DateTime.now();
    var months =
        (now.year - chitStart.year) * 12 + (now.month - chitStart.month);
    if (now.day < chitStart.day) months -= 1;
    return (months + 1).clamp(1, totalMonths);
  }

  void _reload([int? month]) {
    setState(() {
      if (month != null) selectedMonth = month;
      _future = _api.getLedger(selectedMonth);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToMonth());
  }

  void _switchPool() {
    setState(() {
      pool = pool == 100000 ? 50000 : 100000;
      ApiService.pool = pool;
      selectedMonth = _currentChitMonth();
    });
    _reload();
  }

  void _toast(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  Future<void> _record(MemberRow m) async {
    final r = await showPaymentSheet(
      context,
      name: m.name,
      expected: m.expected,
    );
    if (r == null) return;
    try {
      await _api.recordPayment(m.memberNo, selectedMonth, r.amount, r.online);
      _reload();
    } catch (e) {
      _toast(e);
    }
  }

  Future<void> _edit(MemberRow m) async {
    final r = await showPaymentSheet(
      context,
      name: m.name,
      expected: m.expected,
      initialAmount: m.amount,
      initialOnline: m.onlinePayment ?? false,
      editing: true,
    );
    if (r == null) return;
    try {
      await _api.updatePayment(m.memberNo, selectedMonth, r.amount, r.online);
      _reload();
    } catch (e) {
      _toast(e);
    }
  }

  Future<void> _recordMonth(Ledger l) async {
    final r = await showMonthSheet(
      context,
      month: selectedMonth,
      total: l.chitPool,
      commission: l.commission,
      size: l.chitSize,
    );
    if (r == null) return;
    try {
      await _api.saveMonth(selectedMonth, r.bid, r.due);
      _reload();
    } catch (e) {
      _toast(e);
    }
  }

  String _rs(int v) => '₹${_money.format(v)}';

  String? _diffText(MemberRow m) {
    if (m.diff == 0) return null;
    return m.diff > 0 ? '(+${m.diff})' : '(${m.diff})';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<Ledger>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snap.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => _reload(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final l = snap.data!;
          const dash = '—';

          return SizedBox.expand(
            child: RefreshIndicator(
              onRefresh: () async => _reload(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Chitti Book',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF141816),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.search, size: 26),
                          color: const Color(0xFF141816),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          onPressed: _switchPool,
                          icon: const Icon(
                            Icons.swap_horiz,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            '₹$pool',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF157A52),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF0E6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${l.totalMembers} Members',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF157A52),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Chit Pool:',
                            boldValue: l.recorded ? _rs(l.chitPool) : dash,
                            muted: !l.recorded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            label: 'Month ${l.month} Due:',
                            boldValue: l.recorded ? _rs(l.duePerShare!) : dash,
                            muted: !l.recorded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Collected:',
                            boldValue: l.recorded
                                ? '${l.paidCount} / ${l.totalMembers}'
                                : dash,
                            suffixText: l.recorded ? 'Paid' : null,
                            muted: !l.recorded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            label: 'Month ${l.month} Bid:',
                            boldValue: l.recorded ? _rs(l.bidAmount!) : dash,
                            muted: !l.recorded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        controller: _monthScroll,
                        scrollDirection: Axis.horizontal,
                        itemCount: totalMonths,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, i) {
                          final m = i + 1;
                          final isSelected = m == selectedMonth;
                          return GestureDetector(
                            onTap: () => _reload(m),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF157A52)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF157A52)
                                      : const Color(0xFFD6DBD5),
                                ),
                              ),
                              child: Text(
                                isSelected ? 'Month $m' : 'M$m',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF141816),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!l.recorded) ...[
                      const SizedBox(height: 24),
                      Center(
                        child: Text(
                          'Month ${l.month} details not recorded yet',
                          style: const TextStyle(
                            color: Color(0xFF9AA09B),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 90),
                      Center(
                        child: SizedBox(
                          width: 190,
                          child: ElevatedButton.icon(
                            onPressed: () => _recordMonth(l),
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: Text(
                              'Record Month ${l.month}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF157A52),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else
                      ...l.members.map(
                        (m) => MemberPaymentCard(
                          index: m.memberNo,
                          name: m.name,
                          badgeText: m.shares > 1 ? '${m.shares}x' : null,
                          phone: m.phone,
                          amountText: m.isPaid ? _rs(m.amount) : null,
                          dateText: (m.isPaid && m.paidDate != null)
                              ? _dateFmt.format(m.paidDate!)
                              : null,
                          diffText: m.isPaid ? _diffText(m) : null,
                          onlinePayment: m.isPaid ? m.onlinePayment : null,
                          isPaid: m.isPaid,
                          onRecord: m.isPaid ? null : () => _record(m),
                          onEdit: m.isPaid ? () => _edit(m) : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
