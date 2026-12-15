import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String boldValue;
  final String? suffixText;
  final bool muted;

  const StatCard({
    super.key,
    required this.label,
    required this.boldValue,
    this.suffixText,
    this.muted = false, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E5DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF4A504C),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 19,
                color: Color(0xFF141816),
                fontWeight: FontWeight.w700,
              ),
              children: [
                TextSpan(text: boldValue),
                if (suffixText != null)
                  TextSpan(
                    text: ' $suffixText',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4A504C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}