import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../sales/invoice_page.dart';

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(summaryProvider);
    final sales = ref.watch(salesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('របាយការណ៍'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(summaryProvider);
              ref.invalidate(salesProvider);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          summary.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('កំហុស: $e'),
            data: (s) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatCard('លក់ថ្ងៃនេះ', money(s.todaySales), Icons.attach_money),
                    _StatCard('ចំណេញ', money(s.todayProfit), Icons.trending_up),
                    _StatCard('វិក្កយបត្រ', '${s.todayCount}', Icons.receipt_long),
                  ],
                ),
                const SizedBox(height: 16),
                Text('ស្តុកជិតអស់ (≤ 2)',
                    style: Theme.of(context).textTheme.titleMedium),
                if (s.lowStock.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('មិនមានទំនិញជិតអស់'),
                  ),
                for (final p in s.lowStock)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    title: Text(p.displayName),
                    trailing: Text('${p.stock}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('ប្រវត្តិលក់ចុងក្រោយ',
              style: Theme.of(context).textTheme.titleMedium),
          sales.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('កំហុស: $e'),
            data: (list) => Column(
              children: [
                for (final s in list)
                  ListTile(
                    dense: true,
                    onTap: () async {
                      final inv = await Repo.getInvoice(s.id);
                      if (inv != null && context.mounted) {
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => InvoicePage(invoice: inv)));
                      }
                    },
                    title: Text('#${s.id}  ${s.customerName}'),
                    subtitle: Text(_fmt(s.createdAt)),
                    trailing: Text(money(s.total),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
