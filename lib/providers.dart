import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/models.dart';
import 'data/repository.dart';

final productSearchProvider = StateProvider<String>((ref) => '');

final productsProvider = FutureProvider<List<Product>>((ref) {
  final q = ref.watch(productSearchProvider);
  return Repo.getProducts(q);
});

final salesProvider = FutureProvider<List<Sale>>((ref) => Repo.getSales());

final summaryProvider = FutureProvider<Summary>((ref) => Repo.getSummary());

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void add(Product p) {
    final idx = state.indexWhere((i) => i.product.id == p.id);
    if (idx == -1) {
      if (p.stock <= 0) return;
      state = [...state, CartItem(p, 1)];
    } else {
      final item = state[idx];
      if (item.qty >= p.stock) return; // do not exceed stock
      final copy = [...state];
      copy[idx] = item.copyWith(qty: item.qty + 1);
      state = copy;
    }
  }

  void decrease(Product p) {
    final idx = state.indexWhere((i) => i.product.id == p.id);
    if (idx == -1) return;
    final item = state[idx];
    final copy = [...state];
    if (item.qty <= 1) {
      copy.removeAt(idx);
    } else {
      copy[idx] = item.copyWith(qty: item.qty - 1);
    }
    state = copy;
  }

  void clear() => state = [];
}

final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

String money(double v) => '\$${v.toStringAsFixed(2)}';
