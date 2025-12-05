import 'package:hive_flutter/hive_flutter.dart';
import 'package:trip/main.dart'; // Untuk akses transactionsBox
import 'package:trip/models/transaction.dart';

class TransactionRepository {
  
  Future<void> addTransaction(Transaction transaction) async {
    await transactionsBox.add(transaction);
  }

  
  Box<Transaction> getTransactionsBox() {
    return transactionsBox;
  }

  
  double getTodayTotal() {
    final now = DateTime.now();

    final todayTransactions = transactionsBox.values.where((tx) {
      return tx.createdAt.year == now.year &&
          tx.createdAt.month == now.month &&
          tx.createdAt.day == now.day;
    });

    if (todayTransactions.isEmpty) {
      return 0.0;
    }

    return todayTransactions.fold(
        0.0, (previousValue, tx) => previousValue + tx.amountIdr);
  }

  

  
  double getOverallTotal() {
    final allTransactions = transactionsBox.values;

    if (allTransactions.isEmpty) {
      return 0.0;
    }

    
    return allTransactions.fold(
        0.0, (previousValue, tx) => previousValue + tx.amountIdr);
  }
}
