import 'package:flutter/material.dart';

class MemberPaymentCard extends StatelessWidget {
  final int index;
  final String name;
  final String? badgeText;
  final String phone;
  final String? amountText;
  final String? dateText;
  final bool isPaid;
  final VoidCallback? onRecord;
  final String? diffText;
  final bool? onlinePayment;
  final String? noteText;

  const MemberPaymentCard({
    super.key,
    required this.index,
    required this.name,
    this.badgeText,
    required this.phone,
    this.amountText,
    this.dateText,
    required this.isPaid,
    this.onRecord,
    this.diffText,
    this.onlinePayment,
    this.noteText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E5DF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: number, name, badge, phone, pending note
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '$index. $name',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141816),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badgeText != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF0E3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  phone,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5C635E),
                    letterSpacing: 0.3,
                  ),
                ),
                if (noteText != null)
                  Text(
                    noteText!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFD97706),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Right: paid details, or pending + record
          if (isPaid) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onlinePayment == true) ...[
                      const _PayBadge(size: 18),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      amountText ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF141816),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onlinePayment == false) ...[
                      const Icon(Icons.payments_outlined,
                          size: 13, color: Color(0xFF5C635E)),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      dateText ?? '',
                      style: const TextStyle(
                          fontSize: 12.5, color: Color(0xFF5C635E)),
                    ),
                  ],
                ),
                if (diffText != null)
                  Text(
                    diffText!,
                    style: const TextStyle(
                        fontSize: 12.5, color: Color(0xFF5C635E)),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              children: [
                const Icon(Icons.check_circle,
                    color: Color(0xFF157A52), size: 18),
                const SizedBox(height: 3),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4EC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Paid',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF157A52),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0E3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Pending',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD97706),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onRecord,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF157A52),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '+ Record',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PayBadge extends StatelessWidget {
  final double size;
  const _PayBadge({this.size = 18});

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