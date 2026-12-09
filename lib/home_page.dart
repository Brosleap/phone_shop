import 'package:material_ui/material_ui.dart';
import 'features/products/products_page.dart';
import 'features/reports/reports_page.dart';
import 'features/sales/pos_page.dart';
import 'features/settings/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  final _pages = const [
    PosPage(),
    ProductsPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'លក់'),
          NavigationDestination(icon: Icon(Icons.phone_android), label: 'ស្តុក'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'របាយការណ៍'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'ការកំណត់'),
        ],
      ),
    );
  }
}
