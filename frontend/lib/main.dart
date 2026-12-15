import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:frontend/screens/ledger_screen.dart';
import 'package:frontend/screens/members_screen.dart';
import 'package:flutter/foundation.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: kIsWeb, // Runs ONLY on web (Chrome, Edge, etc.)
      builder: (context) => const ChittiBookApp(),
    ),
  );
}

class ChittiBookApp extends StatelessWidget {
  const ChittiBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chitti Book',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF157A52),
          primary: const Color(0xFF157A52),
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      LedgerScreen(),
      const Center(child: Text('Auctions Screen (Static Placeholder)')),
      const MembersScreen(),
      const Center(child: Text('Summary Screen (Static Placeholder)')),
    ];

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: pages[selectedIndex],
        ),
      ),
    );
  }
}

//     return Scaffold(
//       body: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 460),
//           child: pages[selectedIndex],
//         ),
//       ),
//       bottomNavigationBar: Center(
//         heightFactor: 1,
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 460),
//           child: FloatingPillNavBar(
//             currentIndex: selectedIndex,
//             onTap: (index) {
//               setState(() {
//                 selectedIndex = index;
//               });
//             },
//             items: const [
//               PillNavItem(icon: Icons.receipt_long_outlined, label: 'Ledger'),
//               PillNavItem(icon: Icons.gavel_outlined, label: 'Auctions'),
//               PillNavItem(icon: Icons.people_outline, label: 'Members'),
//               PillNavItem(icon: Icons.pie_chart_outline, label: 'Summary'),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
