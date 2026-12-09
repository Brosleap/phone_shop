import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_page.dart';
import 'features/settings/settings_provider.dart';
import 'data/db_init.dart';
import 'home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Chooses the database implementation for web / desktop / mobile.
  initDatabaseFactory();

  runApp(const ProviderScope(child: PhoneShopApp()));
}

class PhoneShopApp extends ConsumerWidget {
  const PhoneShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(authProvider);

    return MaterialApp(
      title: 'Phone Shop',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: settings.seedColor,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: settings.seedColor,
        brightness: Brightness.dark,
      ),
      home: user == null ? const LoginPage() : const HomePage(),
    );
  }
}
