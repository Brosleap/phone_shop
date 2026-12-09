import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

class Repo {
  static Future<Database>? _dbFuture;

  /// Opens the database once. Concurrent callers share the same Future, and a
  /// failed open can be retried on the next call.
  static Future<Database> get _database async {
    try {
      return await (_dbFuture ??= _open());
    } catch (_) {
      _dbFuture = null;
      rethrow;
    }
  }

  static Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'phone_shop.db');
    debugPrint('Database path: $path');
    return openDatabase(path, version: 4, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE products(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          brand TEXT,
          category TEXT,
          imei TEXT,
          storage TEXT,
          ram TEXT,
          color TEXT,
          cost_price REAL NOT NULL DEFAULT 0,
          sell_price REAL NOT NULL DEFAULT 0,
          stock INTEGER NOT NULL DEFAULT 0
        )''');
      await db.execute('''
        CREATE TABLE sales(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_name TEXT,
          cashier TEXT,
          total REAL NOT NULL,
          discount REAL NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )''');
      await db.execute('''
        CREATE TABLE sale_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sale_id INTEGER NOT NULL,
          product_id INTEGER NOT NULL,
          product_name TEXT NOT NULL,
          qty INTEGER NOT NULL,
          price REAL NOT NULL,
          cost REAL NOT NULL
        )''');
      await _createUsers(db);
    }, onUpgrade: (db, oldV, newV) async {
      if (oldV < 2) await _createUsers(db);
      if (oldV < 3) {
        await db.execute('ALTER TABLE sales ADD COLUMN cashier TEXT');
      }
      if (oldV < 4) {
        await db.execute('ALTER TABLE products ADD COLUMN storage TEXT');
        await db.execute('ALTER TABLE products ADD COLUMN ram TEXT');
        await db.execute('ALTER TABLE products ADD COLUMN color TEXT');
      }
    });
  }

  // ---------- Users ----------
  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  static Future<void> _createUsers(Database db) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL
      )''');
    await db.insert('users', {
      'username': 'admin',
      'password_hash': hashPassword('admin123'),
      'role': 'admin',
    });
    await db.insert('users', {
      'username': 'cashier',
      'password_hash': hashPassword('cashier123'),
      'role': 'cashier',
    });
  }

  static Future<AppUser?> login(String username, String password) async {
    final db = await _database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, hashPassword(password)],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  // ---------- Products ----------
  static Future<List<Product>> getProducts([String query = '']) async {
    final db = await _database;
    final q = query.trim();
    final rows = q.isEmpty
        ? await db.query('products', orderBy: 'name')
        : await db.query(
            'products',
            where: 'name LIKE ? OR brand LIKE ? OR imei LIKE ? OR '
                'storage LIKE ? OR ram LIKE ? OR color LIKE ?',
            whereArgs: ['%$q%', '%$q%', '%$q%', '%$q%', '%$q%', '%$q%'],
            orderBy: 'name',
          );
    return rows.map(Product.fromMap).toList();
  }

  static Future<void> saveProduct(Product p) async {
    final db = await _database;
    if (p.id == null) {
      await db.insert('products', p.toMap());
    } else {
      await db.update('products', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
    }
  }

  static Future<void> deleteProduct(int id) async {
    final db = await _database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Sales ----------
  static Future<int> checkout({
    required List<CartItem> items,
    required double discount,
    required String customerName,
    required String cashier,
  }) async {
    final db = await _database;
    final subtotal = items.fold<double>(0, (s, i) => s + i.total);
    final total = (subtotal - discount).clamp(0, double.infinity).toDouble();

    return db.transaction<int>((txn) async {
      final saleId = await txn.insert('sales', {
        'customer_name': customerName,
        'cashier': cashier,
        'total': total,
        'discount': discount,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (final i in items) {
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': i.product.id,
          'product_name': i.product.displayName,
          'qty': i.qty,
          'price': i.product.sellPrice,
          'cost': i.product.costPrice,
        });
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [i.qty, i.product.id],
        );
      }
      return saleId;
    });
  }

  static Future<Invoice?> getInvoice(int saleId) async {
    final db = await _database;
    final sale = await db.query('sales',
        where: 'id = ?', whereArgs: [saleId], limit: 1);
    if (sale.isEmpty) return null;
    final rows = await db
        .query('sale_items', where: 'sale_id = ?', whereArgs: [saleId]);
    final m = sale.first;
    return Invoice(
      id: m['id'] as int,
      customerName: (m['customer_name'] as String?) ?? '',
      cashier: (m['cashier'] as String?) ?? '',
      createdAt: DateTime.parse(m['created_at'] as String),
      discount: (m['discount'] as num).toDouble(),
      total: (m['total'] as num).toDouble(),
      items: rows
          .map((r) => InvoiceItem(
                name: r['product_name'] as String,
                qty: r['qty'] as int,
                price: (r['price'] as num).toDouble(),
              ))
          .toList(),
    );
  }

  static Future<List<Sale>> getSales() async {
    final db = await _database;
    final rows = await db.query('sales', orderBy: 'created_at DESC', limit: 100);
    return rows.map(Sale.fromMap).toList();
  }

  static Future<Summary> getSummary() async {
    final db = await _database;
    final today = '${DateTime.now().toIso8601String().substring(0, 10)}%';

    final s = await db.rawQuery(
      'SELECT COALESCE(SUM(total),0) AS t, COALESCE(SUM(discount),0) AS d, COUNT(*) AS c '
      'FROM sales WHERE created_at LIKE ?',
      [today],
    );
    final p = await db.rawQuery(
      'SELECT COALESCE(SUM((si.price - si.cost) * si.qty),0) AS p '
      'FROM sale_items si JOIN sales s ON s.id = si.sale_id WHERE s.created_at LIKE ?',
      [today],
    );
    final low = await db.query('products',
        where: 'stock <= 2', orderBy: 'stock, name');

    final total = (s.first['t'] as num).toDouble();
    final discount = (s.first['d'] as num).toDouble();
    final grossProfit = (p.first['p'] as num).toDouble();
    return Summary(
      total,
      grossProfit - discount,
      s.first['c'] as int,
      low.map(Product.fromMap).toList(),
    );
  }
}
