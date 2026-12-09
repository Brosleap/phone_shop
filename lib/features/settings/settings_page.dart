import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import 'settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ការកំណត់')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user?.username ?? ''),
              subtitle: Text(user?.isAdmin == true
                  ? 'អ្នកគ្រប់គ្រង (Admin)'
                  : 'អ្នកគិតលុយ (Cashier)'),
              trailing: IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'ចាកចេញ',
                onPressed: () => ref.read(authProvider.notifier).logout(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('ពណ៌ app', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < kColorChoices.length; i++)
                GestureDetector(
                  onTap: () => notifier.setColor(i),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: kColorChoices[i],
                    child: settings.colorIndex == i
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('ម៉ូដ', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('ស្វ័យប្រវត្តិ')),
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('ភ្លឺ')),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('ងងឹត')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => notifier.setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          Text('ឧទាហរណ៍', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('iPhone 15',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('ស្តុក 5  |  \$799.00',
                      style: TextStyle(color: scheme.primary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      FilledButton(onPressed: () {}, child: const Text('គិតលុយ')),
                      const SizedBox(width: 8),
                      OutlinedButton(onPressed: () {}, child: const Text('សម្អាត')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: notifier.reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('កំណត់ឡើងវិញ'),
          ),
        ],
      ),
    );
  }
}
