import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../auth/auth_provider.dart';
import 'invoice_page.dart';

class PosPage extends ConsumerStatefulWidget {
  const PosPage({super.key});

  @override
  ConsumerState<PosPage> createState() => _PosPageState();
}

class _PosPageState extends ConsumerState<PosPage> {
  final _discount = TextEditingController(text: '0');
  final _customer = TextEditingController();

  @override
  void dispose() {
    _discount.dispose();
    _customer.dispose();
    super.dispose();
  }

  Future<void> _checkout() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;
    final discount = double.tryParse(_discount.text) ?? 0;

    final saleId = await Repo.checkout(
      items: cart,
      discount: discount,
      customerName: _customer.text.trim(),
      cashier: ref.read(authProvider)?.username ?? '',
    );

    ref.read(cartProvider.notifier).clear();
    _discount.text = '0';
    _customer.clear();
    ref.invalidate(productsProvider);
    ref.invalidate(salesProvider);
    ref.invalidate(summaryProvider);

    final invoice = await Repo.getInvoice(saleId);
    if (mounted && invoice != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => InvoicePage(invoice: invoice)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final cart = ref.watch(cartProvider);
    final subtotal = cart.fold<double>(0, (s, i) => s + i.total);
    final discount = double.tryParse(_discount.text) ?? 0;
    final total = (subtotal - discount).clamp(0, double.infinity).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('លក់ (POS)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ស្វែងរកទំនិញ',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) =>
                  ref.read(productSearchProvider.notifier).state = v,
            ),
          ),
          Expanded(
            flex: 3,
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('កំហុស: $e')),
              data: (list) => ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final p = list[i];
                  final out = p.stock <= 0;
                  return ListTile(
                    enabled: !out,
                    title: Text(p.name),
                    subtitle: Text(
                        '${[p.brand, p.specs].where((e) => e.isNotEmpty).join(' • ')}'
                        ' • ស្តុក ${p.stock}'),
                    trailing: Text(money(p.sellPrice),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    onTap: () => ref.read(cartProvider.notifier).add(p),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1, thickness: 2),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: cart.isEmpty
                      ? const Center(child: Text('កន្ត្រកទទេ'))
                      : ListView(
                          children: [
                            for (final item in cart)
                              ListTile(
                                dense: true,
                                title: Text(item.product.displayName),
                                subtitle: Text(money(item.product.sellPrice)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline),
                                      onPressed: () => ref
                                          .read(cartProvider.notifier)
                                          .decrease(item.product),
                                    ),
                                    Text('${item.qty}'),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline),
                                      onPressed: () => ref
                                          .read(cartProvider.notifier)
                                          .add(item.product),
                                    ),
                                    SizedBox(
                                      width: 70,
                                      child: Text(money(item.total),
                                          textAlign: TextAlign.right),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _customer,
                          decoration: const InputDecoration(
                              labelText: 'អតិថិជន (ស្រេចចិត្ត)'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _discount,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration:
                              const InputDecoration(labelText: 'បញ្ចុះតម្លៃ'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Text('សរុប: ${money(total)}',
                          style: Theme.of(context).textTheme.titleLarge),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: cart.isEmpty
                            ? null
                            : () => ref.read(cartProvider.notifier).clear(),
                        child: const Text('សម្អាត'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: cart.isEmpty ? null : _checkout,
                        icon: const Icon(Icons.check),
                        label: const Text('គិតលុយ'),
                      ),
                    ],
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
