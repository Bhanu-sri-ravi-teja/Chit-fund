import 'package:flutter/material.dart';
import 'package:frontend/models/member_model.dart';
import 'package:frontend/services/api_service.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  static const _green = Color(0xFF157A52);
  static const _gray = Color(0xFF5C635E);
  static const _ink = Color(0xFF141816);

  final _api = ApiService();
  late Future<List<Member>> _future = _api.getMembers();
  String _query = '';

  void _reload() => setState(() => _future = _api.getMembers());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Member>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(snap.error.toString().replaceFirst('Exception: ', '')),
                  TextButton(onPressed: _reload, child: const Text('Retry')),
                ],
              ),
            );
          }

          final all = snap.data!;
          final q = _query.toLowerCase();
          final list = all
              .where((m) =>
                  m.name.toLowerCase().contains(q) || m.phone.contains(q))
              .toList();

          return SizedBox.expand(
            child: RefreshIndicator(
              onRefresh: () async => _reload(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        const Text('Members',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: _ink)),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: () {}, // add-member sheet comes next
                          icon: const Icon(Icons.add,
                              size: 18, color: Colors.white),
                          label: const Text('Add',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF0E6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${all.length} Members',
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _green)),
                    ),
                    const SizedBox(height: 16),

                    // Search box
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search name or phone',
                        prefixIcon: const Icon(Icons.search, color: _gray),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E5DF)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _green),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (list.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(
                          child: Text('No members found',
                              style: TextStyle(color: Color(0xFF9AA09B))),
                        ),
                      )
                    else
                      ...list.map(_card),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _card(Member m) {
    final initial = m.name.isNotEmpty ? m.name[0].toUpperCase() : '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E5DF)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Color(0xFFE6F4EC), shape: BoxShape.circle),
            child: Text(initial,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _green)),
          ),
          const SizedBox(width: 12),

          // Name, phone, notes
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text('${m.memberNo}. ${m.name}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: _ink)),
                    ),
                    if (m.shares > 1) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF0E3),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('${m.shares}x',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFD97706))),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(m.phone,
                    style: const TextStyle(
                        fontSize: 13.5, color: _gray, letterSpacing: 0.3)),
                if (m.notes.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(m.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: _gray)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Months paid
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${m.paidMonths}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: _ink)),
              const Text('months paid',
                  style: TextStyle(fontSize: 11.5, color: _gray)),
            ],
          ),
        ],
      ),
    );
  }
}