import 'package:hive/hive.dart';

part 'transaction.g.dart'; 

@HiveType(typeId: 0) 
class Transaction extends HiveObject {
  @HiveField(0)
  double amount; 

  @HiveField(1)
  String currency; 

  @HiveField(2)
  double amountIdr; 

  @HiveField(3)
  String note;

  @HiveField(4)
  String country; 

  @HiveField(5)
  String timezone; 

  @HiveField(6)
  double latitude;

  @HiveField(7)
  double longitude;

  @HiveField(8)
  DateTime createdAt;

  Transaction({
    required this.amount,
    required this.currency,
    required this.amountIdr,
    required this.note,
    required this.country,
    required this.timezone,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
  });

  
  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'currency': currency,
      'amountIdr': amountIdr,
      'note': note,
      'country': country,
      'timezone': timezone,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt.toIso8601String(), 
    };
  }

  /// Konversi Map (dari JSON Decode) ke Objek Transaction
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      amountIdr: (json['amountIdr'] as num).toDouble(),
      note: json['note'] as String,
      country: json['country'] as String,
      timezone: json['timezone'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      createdAt:
          DateTime.parse(json['createdAt'] as String), 
    );
  }
}
