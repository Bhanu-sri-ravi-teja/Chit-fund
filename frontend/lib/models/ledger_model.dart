class MemberRow {
  final int memberNo, shares, amount, expected, diff;
  final String name, phone, status;
  final DateTime? paidDate;
  final bool? onlinePayment;
  final int carry;

  MemberRow.fromJson(Map<String, dynamic> j)
    : memberNo = (j['memberNo'] as num?)?.toInt() ?? 0,
      name = j['name'] ?? '',
      phone = j['phone'] ?? '',
      shares = (j['shares'] as num?)?.toInt() ?? 1,
      amount = (j['amount'] as num?)?.toInt() ?? 0,
      expected =
          (j['expected'] as num?)?.toInt() ??
          (j['amount'] as num?)?.toInt() ??
          0,
      diff = (j['diff'] as num?)?.toInt() ?? 0,
      status = j['status'] ?? 'Pending',
      paidDate = j['paidDate'] != null
          ? DateTime.parse(j['paidDate']).toLocal()
          : null,
      carry = (j['carry'] as num?)?.toInt() ?? 0,
      onlinePayment = j['onlinePayment'];

  bool get isPaid => status == 'Paid';
}

class Ledger {
  final int month, chitPool, totalMembers, paidCount, commission, chitSize;
  final int? duePerShare, bidAmount;
  final bool recorded;
  final List<MemberRow> members;

  Ledger.fromJson(Map<String, dynamic> j)
    : month = (j['month'] as num).toInt(),
      recorded = j['recorded'] ?? true,
      duePerShare = (j['duePerShare'] as num?)?.toInt(),
      bidAmount = (j['bidAmount'] as num?)?.toInt(),
      chitPool = (j['chitPool'] as num).toInt(),
      totalMembers = (j['totalMembers'] as num).toInt(),
      paidCount = (j['paidCount'] as num).toInt(),
      commission = (j['commission'] as num?)?.toInt() ?? 3500,
      chitSize = (j['chitSize'] as num?)?.toInt() ?? 20,
      members = (j['members'] as List)
      
          .map((e) => MemberRow.fromJson(e))
          .toList();
}
