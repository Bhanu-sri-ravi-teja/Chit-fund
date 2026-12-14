import 'package:flutter/material.dart';
import 'package:frontend/widgets/member_payment_card.dart';
import 'package:frontend/widgets/stat_card.dart';

class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> months = ['M1', 'M2', 'Month 3', 'M4', 'M5'];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row: Title + Search + "+ Pay" button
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
                  onPressed: () {},
                  icon: const Icon(Icons.add, size: 18, color: Colors.white),
                  label: const Text(
                    'Pay',
                    style: TextStyle(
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

            // "20 Members" pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF0E6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '20 Members',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF157A52),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Row 1 of Summary Cards
            const Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Chit Pool:',
                    boldValue: '₹1,00,000',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Month 3 Due:',
                    boldValue: '₹3,825',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Row 2 of Summary Cards
            const Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Collected:',
                    boldValue: '16 / 20',
                    suffixText: 'Paid',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Month 3 Bid:',
                    boldValue: '₹27,000',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Month selector pills (M1 .. M5)
            Row(
              children: months.map((month) {
                final bool isSelected = month == 'Month 3';
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 9),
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
                      month,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              }).toList(),
            ),

            const SizedBox(height: 14),

            // Static member cards matching the image
            const MemberPaymentCard(
              index: 1,
              name: 'Pavan Kalyan',
              badgeText: '2x',
              phone: '9963460440',
              amountText: '₹7,650',
              dateText: '17 Oct 26',
              isPaid: true,
            ),
            const MemberPaymentCard(
              index: 2,
              name: 'Bhavani',
              phone: '7382334279',
              amountText: '₹3,825',
              dateText: '18 Oct 26',
              isPaid: true,
            ),
            const MemberPaymentCard(
              index: 3,
              name: 'S.K. Raju',
              phone: '9121708392',
              amountText: '₹3,825',
              dateText: '18 Oct 26',
              isPaid: true,
            ),
            const MemberPaymentCard(
              index: 4,
              name: 'S.K. Shalini',
              phone: '9618822789',
              amountText: '₹3,825',
              dateText: '18 Oct 26',
              isPaid: true,
            ),
            const MemberPaymentCard(
              index: 5,
              name: 'Member 5',
              phone: '7095624732',
              isPaid: false,
            ),
            const MemberPaymentCard(
              index: 6,
              name: 'Torlapati Raju',
              phone: '8886183167',
              amountText: '₹3,825',
              dateText: '16 Oct 26',
              isPaid: true,
            ),
            const MemberPaymentCard(
              index: 7,
              name: 'Sumalatha',
              phone: '8886183167',
              amountText: '₹3,825',
              dateText: '15 Oct 26',
              isPaid: true,
            ),
          ],
        ),
      ),
    );
  }
}