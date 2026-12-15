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
  }) {
    final int netDeduction = bidAmount - commission;
    final int netPool = totalPool - netDeduction;
    final double monthDue = memberCount > 0 ? netPool / memberCount : 0;

    return ChitMonthSummary(
      bidAmount: bidAmount,
      commission: commission,
      netDeduction: netDeduction,
      netPool: netPool,
      monthDue: monthDue,
    );
  }
}