class Product {
  final int? id;
  final String name;
  final String brand;
  final String category;
  final String imei;
  final String storage; // e.g. 256GB
  final String ram; // e.g. 8GB
  final String color; // e.g. ខ្មៅ
  final double costPrice;
  final double sellPrice;
  final int stock;

  const Product({
    this.id,
    required this.name,
    this.brand = '',
    this.category = 'ទូរស័ព្ទ',
    this.imei = '',
    this.storage = '',
    this.ram = '',
    this.color = '',
    required this.costPrice,
    required this.sellPrice,
    required this.stock,
  });

  /// Short spec text, e.g. "8GB/256GB • ខ្មៅ". Empty if nothing is set.
  String get specs {
    final parts = <String>[];
    final mem = [ram, storage].where((e) => e.isNotEmpty).join('/');
    if (mem.isNotEmpty) parts.add(mem);
    if (color.isNotEmpty) parts.add(color);
    return parts.join(' • ');
  }

  /// Name including specs, used in the cart and on invoices.
  String get displayName => specs.isEmpty ? name : '$name ($specs)';

  factory Product.fromMap(Map<String, Object?> m) => Product(
        id: m['id'] as int?,
        name: m['name'] as String,
        brand: (m['brand'] as String?) ?? '',
        category: (m['category'] as String?) ?? '',
        imei: (m['imei'] as String?) ?? '',
        storage: (m['storage'] as String?) ?? '',
        ram: (m['ram'] as String?) ?? '',
        color: (m['color'] as String?) ?? '',
        costPrice: (m['cost_price'] as num).toDouble(),
        sellPrice: (m['sell_price'] as num).toDouble(),
        stock: m['stock'] as int,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'brand': brand,
        'category': category,
        'imei': imei,
        'storage': storage,
        'ram': ram,
        'color': color,
        'cost_price': costPrice,
        'sell_price': sellPrice,
        'stock': stock,
      };
}

class CartItem {
  final Product product;
  final int qty;
  const CartItem(this.product, this.qty);

  double get total => product.sellPrice * qty;
  CartItem copyWith({int? qty}) => CartItem(product, qty ?? this.qty);
}

class Sale {
  final int id;
  final String customerName;
  final double total;
  final double discount;
  final DateTime createdAt;

  const Sale({
    required this.id,
    required this.customerName,
    required this.total,
    required this.discount,
    required this.createdAt,
  });

  factory Sale.fromMap(Map<String, Object?> m) => Sale(
        id: m['id'] as int,
        customerName: (m['customer_name'] as String?) ?? '',
        total: (m['total'] as num).toDouble(),
        discount: (m['discount'] as num).toDouble(),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

class Summary {
  final double todaySales;
  final double todayProfit;
  final int todayCount;
  final List<Product> lowStock;
  const Summary(this.todaySales, this.todayProfit, this.todayCount, this.lowStock);
}

class AppUser {
  final int id;
  final String username;
  final String role; // 'admin' or 'cashier'
  const AppUser({required this.id, required this.username, required this.role});

  bool get isAdmin => role == 'admin';

  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
        id: m['id'] as int,
        username: m['username'] as String,
        role: m['role'] as String,
      );
}

class InvoiceItem {
  final String name;
  final int qty;
  final double price;
  const InvoiceItem({required this.name, required this.qty, required this.price});

  double get total => qty * price;
}

class Invoice {
  final int id;
  final String customerName;
  final String cashier;
  final DateTime createdAt;
  final List<InvoiceItem> items;
  final double discount;
  final double total;

  const Invoice({
    required this.id,
    required this.customerName,
    required this.cashier,
    required this.createdAt,
    required this.items,
    required this.discount,
    required this.total,
  });

  String get number => 'INV-${id.toString().padLeft(6, '0')}';
  double get subtotal => items.fold<double>(0, (s, i) => s + i.total);
}
