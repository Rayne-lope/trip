import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:trip/models/transaction.dart';
import 'package:trip/services/country_info_service.dart';

const Color kPrimary = Color(0xFF00B686);
const Color kAccent = Color(0xFF4ADE80);
const Color kError = Color(0xFFEF4444);
const Color kBg = Color(0xFFF9FAFB);
const Color kSurface = Color(0xFFFFFFFF);
const Color kTextPrimary = Color(0xFF1F2937);
const Color kTextSecondary = Color(0xFF6B7280);
const Color kBorder = Color(0xFFE5E7EB);

class TransactionDetailScreen extends StatelessWidget {
  final Transaction transaction;
  final CountryInfoService _countryService = CountryInfoService();

  TransactionDetailScreen({super.key, required this.transaction});

  final Map<String, String> _timezones = const {
    'WIB (Jakarta)': 'Asia/Jakarta',
    'WITA (Makassar)': 'Asia/Makassar',
    'WIT (Jayapura)': 'Asia/Jayapura',
    'London (UK)': 'Europe/London',
  };

  String _getConvertedTime(DateTime time, String locationName) {
    try {
      final location = tz.getLocation(locationName);
      final tzTime = tz.TZDateTime.from(time, location);
      final format = DateFormat('d MMM y, HH:mm');
      return format.format(tzTime);
    } catch (e) {
      return "Error";
    }
  }

  // Enhanced country info dialog dengan bendera dan info lengkap
  void _showCountryInfo(BuildContext context, String countryName) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: kPrimary),
              SizedBox(height: 16),
              Text(
                'Memuat info negara...',
                style: TextStyle(color: kTextSecondary),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final info = await _countryService.getCountryInfo(countryName);

      if (!context.mounted) return;
      Navigator.pop(context); // Tutup dialog loading

      // Tampilkan dialog hasil 
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header dengan bendera (tanpa gradient)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: kSurface,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Bendera negara
                      Container(
                        width: 120,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: kBorder,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: info.flagUrl.isNotEmpty
                              ? Image.network(
                                  info.flagUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    color: kBg,
                                    child: const Icon(
                                      Icons.flag,
                                      size: 40,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                )
                              : Container(
                                  color: kBg,
                                  child: const Icon(
                                    Icons.flag,
                                    size: 40,
                                    color: kTextSecondary,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        countryName,
                        style: const TextStyle(
                          color: kTextPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          info.countryCode,
                          style: const TextStyle(
                            color: kPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

         
                Divider(height: 1, thickness: 1, color: kBorder),

              
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        icon: Icons.location_city,
                        label: 'Ibukota',
                        value: info.capital,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.people_outline,
                        label: 'Populasi',
                        value: NumberFormat.decimalPattern()
                            .format(info.population),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.language,
                        label: 'Bahasa',
                        value: info.language,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.public,
                        label: 'Region',
                        value: '${info.region} - ${info.subregion}',
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        icon: Icons.attach_money,
                        label: 'Mata Uang',
                        value: '${info.currency} ${info.currencySymbol}',
                      ),
                      if (info.timezones.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: Icons.access_time,
                          label: 'Timezone',
                          value: info.timezones.join(', '),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Close button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'TUTUP',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // Tutup dialog loading

      // Dialog error 
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.error_outline, color: kError),
              SizedBox(width: 12),
              Text('Gagal Memuat Info'),
            ],
          ),
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
            style: const TextStyle(color: kTextSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(color: kPrimary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPrimary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: kPrimary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: kTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text(
          'Detail Transaksi',
          style: TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: kSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: kPrimary),
            tooltip: 'Lihat Info Negara',
            onPressed: () {
              _showCountryInfo(context, transaction.country);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          
          _buildSummaryCard(currencyFormat),
          const SizedBox(height: 20),

          
          _buildInfoCard(context),
          const SizedBox(height: 24),

         
          _buildTimeConversionSection(context),
        ],
      ),
    );
  }

  //  Summary card 
  Widget _buildSummaryCard(NumberFormat currencyFormat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPrimary, kAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon dengan proper spacing
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          // Label
          Text(
            'Total Transaksi',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          // Amount IDR
          Text(
            currencyFormat.format(transaction.amountIdr),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          // Original amount
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Asli: ${transaction.amount} ${transaction.currency}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoTile(
            icon: Icons.description_outlined,
            title: 'Catatan',
            subtitle: transaction.note.isEmpty
                ? 'Tidak ada catatan'
                : transaction.note,
          ),
          Divider(thickness: 0.5, height: 0, indent: 72, color: kBorder),
          _buildInfoTile(
            icon: Icons.public_outlined,
            title: 'Negara',
            subtitle: transaction.country,
          ),
          Divider(thickness: 0.5, height: 0, indent: 72, color: kBorder),
          _buildInfoTile(
            icon: Icons.calendar_today_outlined,
            title: 'Waktu Asli',
            subtitle:
                '${DateFormat.yMd().add_jm().format(transaction.createdAt)} (${transaction.timezone})',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: kPrimary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: kPrimary, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: kTextSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildTimeConversionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12.0, left: 4.0),
          child: Text(
            'Waktu Transaksi (Dikonversi)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kTextPrimary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: _timezones.entries.map((entry) {
              final String zoneName = entry.key;
              final String locationName = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      zoneName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: kPrimary,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _getConvertedTime(transaction.createdAt, locationName),
                      style: const TextStyle(
                        color: kTextPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
