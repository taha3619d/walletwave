import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../models/transaction.dart';
import 'sample_transactions.dart';

/// Local persistence for WalletWave transactions (Week 3).
///
/// Android/iOS/desktop use a real SQLite database through sqflite.
/// Flutter web cannot use sqflite, so the web build stores the same
/// transaction maps as JSON in browser local storage through
/// shared_preferences. The UI only talks to this class, so the rest
/// of the app does not care which storage backend is underneath.
class TransactionDatabase {
  TransactionDatabase._();

  static final TransactionDatabase instance = TransactionDatabase._();

  static const _table = 'transactions';
  static const _webKey = 'walletwave_transactions_v1';

  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final databasesPath = await getDatabasesPath();
    _database = await openDatabase(
      p.join(databasesPath, 'walletwave.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE $_table('
          'id TEXT PRIMARY KEY, '
          'title TEXT NOT NULL, '
          'amount REAL NOT NULL, '
          'category TEXT NOT NULL, '
          'date TEXT NOT NULL, '
          'is_income INTEGER NOT NULL)',
        );
      },
    );
    return _database!;
  }

  /// Loads every transaction, newest first.
  ///
  /// On first launch the database is empty, so the Week 1 sample
  /// transactions are inserted as starter data. After that, whatever
  /// the user adds, edits or deletes is what comes back on restart.
  Future<List<Transaction>> loadTransactions() async {
    if (kIsWeb) return _loadWebTransactions();

    final db = await _db;
    var rows = await db.query(_table, orderBy: 'date DESC');
    if (rows.isEmpty) {
      final batch = db.batch();
      for (final transaction in sampleTransactions) {
        batch.insert(_table, transaction.toMap());
      }
      await batch.commit(noResult: true);
      rows = await db.query(_table, orderBy: 'date DESC');
    }
    return rows.map(Transaction.fromMap).toList();
  }

  Future<void> insertTransaction(
    Transaction transaction,
    List<Transaction> currentTransactions,
  ) async {
    if (kIsWeb) {
      await _saveWebTransactions(currentTransactions);
      return;
    }
    final db = await _db;
    await db.insert(
      _table,
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTransaction(
    Transaction transaction,
    List<Transaction> currentTransactions,
  ) async {
    if (kIsWeb) {
      await _saveWebTransactions(currentTransactions);
      return;
    }
    final db = await _db;
    await db.update(
      _table,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(
    String id,
    List<Transaction> currentTransactions,
  ) async {
    if (kIsWeb) {
      await _saveWebTransactions(currentTransactions);
      return;
    }
    final db = await _db;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Transaction>> _loadWebTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webKey);
    if (raw == null) {
      await _saveWebTransactions(sampleTransactions);
      return List.of(sampleTransactions);
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    final transactions = decoded
        .map(
          (item) => Transaction.fromMap(
            Map<String, Object?>.from(item as Map),
          ),
        )
        .toList();
    transactions.sort((a, b) => b.date.compareTo(a.date));
    return transactions;
  }

  Future<void> _saveWebTransactions(
    List<Transaction> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _webKey,
      jsonEncode(transactions.map((t) => t.toMap()).toList()),
    );
  }
}
