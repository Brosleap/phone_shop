import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../auth/auth_provider.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final isAdmin = ref.watch(authProvider)?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('ស្តុកទំនិញ')),
      floatingActionButton: !isAdmin
          ? null
          : FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែម'),
      ),
      body: Column(
        children: [
          if (!isAdmin)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.lock_outline,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'មើលស្តុកបានតែប៉ុណ្ណោះ។ មានតែ Admin ទេដែលអាចបន្ថែម កែ ឬលុបទំនិញ។',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ស្វែងរក ឈ្មោះ / ម៉ាក / IMEI',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) =>
                  ref.read(productSearchProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('កំហុស: $e')),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(child: Text('មិនទាន់មានទំនិញ'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final p = list[i];
                    return ListTile(
                      title: Text(p.name),
                      subtitle: Text(
                        '${[p.brand, p.specs].where((e) => e.isNotEmpty).join(' • ')}'
                        '${p.imei.isEmpty ? '' : '\nIMEI: ${p.imei}'}\n'
                        'ទិញ ${money(p.costPrice)}  |  លក់ ${money(p.sellPrice)}',
                      ),
                      isThreeLine: true,
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${p.stock}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: p.stock <= 2 ? Colors.red : null,
                              )),
                          const Text('ក្នុងស្តុក',
                              style: TextStyle(fontSize: 10)),
                        ],
                      ),
                      onTap: isAdmin
                          ? () => _openForm(context, ref, product: p)
                          : null,
                      onLongPress:
                          isAdmin ? () => _confirmDelete(context, ref, p) : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, WidgetRef ref,
      {Product? product}) async {
    if (!(ref.read(authProvider)?.isAdmin ?? false)) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ProductForm(product: product),
    );
    if (saved == true) {
      ref.invalidate(productsProvider);
      ref.invalidate(summaryProvider);
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Product p) async {
    if (!(ref.read(authProvider)?.isAdmin ?? false)) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុបទំនិញ?'),
        content: Text(p.name),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('បោះបង់')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('លុប')),
        ],
      ),
    );
    if (ok == true) {
      await Repo.deleteProduct(p.id!);
      ref.invalidate(productsProvider);
      ref.invalidate(summaryProvider);
    }
  }
}

class _ProductForm extends StatefulWidget {
  final Product? product;
  const _ProductForm({this.product});

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _imei;
  late final TextEditingController _cost;
  late final TextEditingController _sell;
  late final TextEditingController _stock;
  late final TextEditingController _color;
  String _ram = '';
  String _storage = '';

  static const _ramOptions = ['2GB', '3GB', '4GB', '6GB', '8GB', '12GB', '16GB'];
  static const _storageOptions = ['32GB', '64GB', '128GB', '256GB', '512GB', '1TB'];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _brand = TextEditingController(text: p?.brand ?? '');
    _imei = TextEditingController(text: p?.imei ?? '');
    _cost = TextEditingController(text: p == null ? '' : '${p.costPrice}');
    _sell = TextEditingController(text: p == null ? '' : '${p.sellPrice}');
    _stock = TextEditingController(text: p == null ? '' : '${p.stock}');
    _color = TextEditingController(text: p?.color ?? '');
    _ram = p?.ram ?? '';
    _storage = p?.storage ?? '';
  }

  @override
  void dispose() {
    for (final c in [_name, _brand, _imei, _color, _cost, _sell, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'ត្រូវបំពេញ' : null;

  String? _number(String? v) =>
      (double.tryParse(v ?? '') == null) ? 'ត្រូវជាលេខ' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await Repo.saveProduct(Product(
      id: widget.product?.id,
      name: _name.text.trim(),
      brand: _brand.text.trim(),
      imei: _imei.text.trim(),
      ram: _ram,
      storage: _storage,
      color: _color.text.trim(),
      costPrice: double.parse(_cost.text),
      sellPrice: double.parse(_sell.text),
      stock: int.parse(_stock.text),
    ));
    if (mounted) Navigator.pop(context, true);
  }

  Widget _dropdown(String label, String value, List<String> options,
      ValueChanged<String> onChanged) {
    final items = [...options];
    if (value.isNotEmpty && !items.contains(value)) items.add(value);
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('មិនបញ្ជាក់')),
        for (final o in items) DropdownMenuItem(value: o, child: Text(o)),
      ],
      onChanged: (v) => onChanged(v ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'បន្ថែមទំនិញ' : 'កែទំនិញ'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'ឈ្មោះម៉ូដែល'),
                  validator: _required),
              TextFormField(
                  controller: _brand,
                  decoration: const InputDecoration(labelText: 'ម៉ាក')),
              _dropdown('RAM', _ram, _ramOptions,
                  (v) => setState(() => _ram = v)),
              _dropdown('ទំហំ Storage', _storage, _storageOptions,
                  (v) => setState(() => _storage = v)),
              TextFormField(
                  controller: _color,
                  decoration: const InputDecoration(
                      labelText: 'ពណ៌', hintText: 'ឧ. ខ្មៅ, ស, ខៀវ')),
              TextFormField(
                  controller: _imei,
                  decoration: const InputDecoration(labelText: 'IMEI')),
              TextFormField(
                  controller: _cost,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'តម្លៃទិញ (\$)'),
                  validator: _number),
              TextFormField(
                  controller: _sell,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'តម្លៃលក់ (\$)'),
                  validator: _number),
              TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'ចំនួនក្នុងស្តុក'),
                  validator: (v) =>
                      int.tryParse(v ?? '') == null ? 'ត្រូវជាលេខគត់' : null),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('បោះបង់')),
        FilledButton(onPressed: _save, child: const Text('រក្សាទុក')),
      ],
    );
  }
}
