import 'dart:convert'; 
import 'package:flutter/foundation.dart'; 
import 'package:file_picker/file_picker.dart';
import 'package:trip/models/transaction.dart';
import 'package:trip/main.dart'; // 
import 'dart:io'; // 

class BackupService {
  
  Future<String> exportTransactions() async {
  

    try {
      
      final transactions = transactionRepo.getTransactionsBox().values.toList();

   
      final List<Map<String, dynamic>> jsonData =
          transactions.map((tx) => tx.toJson()).toList();
      final String jsonString = jsonEncode(jsonData);

    
      final Uint8List fileBytes = utf8.encode(jsonString);

   
      final String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan Backup Anda',
        fileName:
            'tripsaver_backup_${DateTime.now().millisecondsSinceEpoch}.json',
        bytes: fileBytes,
      );

      if (outputFile == null) {
        // User menekan "Batal" di dialog "Save As..."
        throw Exception("Proses export dibatalkan.");
      }

      debugPrint("Backup disimpan di: $outputFile");
      return outputFile; // Kembalikan path yang dipilih user
    } catch (e) {
      throw Exception("Gagal export data: ${e.toString()}");
    }
  }

 
  Future<int> importTransactions() async {
    try {
      // 1. Buka File Picker 
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return 0; // User membatalkan picker
      }

     
      final File file = File(result.files.single.path!);
      final String jsonString = await file.readAsString();

      
      final List<dynamic> jsonData = jsonDecode(jsonString);

      //Konversi ke Objek Transaction
      final List<Transaction> newTransactions = jsonData
          .map((data) => Transaction.fromJson(data as Map<String, dynamic>))
          .toList();

      if (newTransactions.isEmpty) {
        throw Exception("File JSON kosong atau format tidak valid.");
      }

      // 5. Simpan ke Hive 
      final existingTimestamps = transactionRepo
          .getTransactionsBox()
          .values
          .map((tx) => tx.createdAt.toIso8601String())
          .toSet();

      int importedCount = 0;
      for (final tx in newTransactions) {
        if (!existingTimestamps.contains(tx.createdAt.toIso8601String())) {
          await transactionRepo.addTransaction(tx);
          importedCount++;
        }
      }

      return importedCount;
    } catch (e) {
      throw Exception("Gagal import data: ${e.toString()}");
    }
  }
}
