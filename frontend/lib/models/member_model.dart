class Member {
  final int memberNo, shares, paidMonths;
  final String name, phone, notes;

  Member.fromJson(Map<String, dynamic> j)
      : memberNo = (j['memberNo'] as num?)?.toInt() ?? 0,
        name = j['name'] ?? '',
        phone = j['phone'] ?? '',
        shares = (j['shares'] as num?)?.toInt() ?? 1,
        notes = j['notes'] ?? '',
        paidMonths = (j['paidMonths'] as num?)?.toInt() ?? 0;
}