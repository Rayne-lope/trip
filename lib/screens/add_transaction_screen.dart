import 'package:flutter/material.dart';
import 'package:trip/main.dart'; // Untuk akses repo & service
import 'package:trip/models/transaction.dart';
// Impor LocationService dan DTO-nya
import 'package:trip/services/location_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // Instance LocationService
  final LocationService _locationService = LocationService();

  // Peta Mata Uang Manual (Tetap ada)
  final Map<String, String> _currencyMap = {
    'IDR': 'Indonesia (Rupiah)',
    'SGD': 'Singapore (Dollar)',
    'MYR': 'Malaysia (Ringgit)',
    'USD': 'USA (Dollar)',
    'GBP': 'UK (Pound)',
    'JPY': 'Japan (Yen)',
    'THB': 'Thailand (Baht)',
    'AUD': 'Australia (Dollar)',
    'SAR': 'Saudi Arabia (Riyal)',
    'EUR': 'Eropa (Euro)',
  };

  // State untuk Form
  String? _selectedCurrency = 'IDR';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isLoading = false;
  // State untuk LBS
  bool _isDetectingLocation = false;
  LocationData? _detectedLocationData;

  /// Fungsi untuk deteksi lokasi otomatis
  Future<void> _detectLocation() async {
    setState(() {
      _isDetectingLocation = true;
    });
    try {
      final locationData = await _locationService.getCurrentLocationData();
      setState(() {
        _detectedLocationData = locationData;
        if (_currencyMap.containsKey(locationData.currency)) {
          _selectedCurrency = locationData.currency;
        } else {
          _selectedCurrency = null; // Reset ke hint jika tidak ada
          _showInfo(
              'Mata uang (${locationData.currency}) tidak terdaftar, pilih manual.');
        }
        _isDetectingLocation = false;
      });
      _showInfo('Lokasi terdeteksi: ${locationData.country}');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDetectingLocation = false;
      });
      _showError("Gagal deteksi lokasi: ${e.toString()}");
    }
  }

  /// Alur Simpan Transaksi 
  Future<void> _saveTransaction() async {
    // Validasi input
    if (_selectedCurrency == null) {
      _showError('Pilih mata uang terlebih dahulu.');
      return;
    }
    final double? amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showError('Masukkan jumlah (amount) yang valid.');
      return;
    }
    final String note = _noteController.text;

    setState(() {
      _isLoading = true;
    });

    try {
      final rate = await exchangeService.getRate(_selectedCurrency!);
      final amountIdr = amount * rate;

      String country;
      String timezone;
      double latitude;
      double longitude;

      // Gunakan data LBS jika ada
      if (_detectedLocationData != null) {
        country = _detectedLocationData!.country;
        timezone = _detectedLocationData!.timezone;
        latitude = _detectedLocationData!.latitude;
        longitude = _detectedLocationData!.longitude;
        debugPrint(
            "Menyimpan dengan data LBS: $country, $timezone, $latitude, $longitude");
      } else {
        // Fallback manual
        country =
            _currencyMap[_selectedCurrency!]?.split(' (').first ?? "Unknown";
        timezone = DateTime.now().timeZoneName;
        latitude = 0.0;
        longitude = 0.0;
        debugPrint(
            "Menyimpan dengan data Fallback Manual: $country, $timezone");
      }

      final newTransaction = Transaction(
        amount: amount,
        currency: _selectedCurrency!,
        amountIdr: amountIdr,
        note: note,
        country: country,
        timezone: timezone,
        latitude: latitude,
        longitude: longitude,
        createdAt: DateTime.now(),
      );

      await transactionRepo.addTransaction(newTransaction);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Transaksi berhasil disimpan!'),
            backgroundColor: Colors.green),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _showError("Gagal menyimpan: ${e.toString()}");
    }
  }

  // Helper SnackBar Error
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // Helper SnackBar Info
  void _showInfo(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.blue),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final illustrationHeight = screenHeight * 0.28;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onBackground),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Tambah Transaksi',
          style: TextStyle(
            color: colorScheme.onBackground,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: IgnorePointer(
        ignoring: _isLoading || _isDetectingLocation,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ilustrasi Atas
              Container(
                height: illustrationHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary.withOpacity(0.05),
                      colorScheme.secondary.withOpacity(0.02),
                    ],
                  ),
                ),
                child: ClipRect(
                  child: Image.asset(
                    'assets/images/nature.png', 
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),
              ),

              // Form Utama
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul Section
                    Text(
                      'Informasi Transaksi',
                      style: TextStyle(
                        color: colorScheme.onBackground,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Form Container Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Tombol Deteksi Lokasi
                          OutlinedButton.icon(
                            icon: _isDetectingLocation
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : Icon(Icons.my_location,
                                    color: colorScheme.primary, size: 20),
                            label: Text(
                              _isDetectingLocation
                                  ? 'Mendeteksi...'
                                  : 'Deteksi Lokasi Otomatis',
                              style: TextStyle(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: colorScheme.primary.withOpacity(0.5)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              minimumSize: const Size(double.infinity, 48),
                            ),
                            onPressed: _detectLocation,
                          ),
                          // Tampilkan hasil deteksi
                          if (_detectedLocationData != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Terdeteksi: ${_detectedLocationData!.country}',
                                style: TextStyle(
                                    color: theme.colorScheme.secondary,
                                    fontSize: 12),
                              ),
                            ),
                          const SizedBox(height: 16),

                          // Dropdown Mata Uang
                          DropdownButtonFormField<String>(
                            value: _selectedCurrency,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: 'Mata Uang',
                              labelStyle: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14),
                              hintText: 'Pilih Negara (Mata Uang)',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: Icon(Icons.language,
                                  color: colorScheme.primary),
                              filled: true,
                              fillColor: colorScheme.background, // Off-white
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.grey[300]!, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: colorScheme.primary, width: 2),
                              ),
                            ),
                            items: _currencyMap.entries.map((entry) {
                              return DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value,
                                    style: TextStyle(
                                        color: colorScheme.onBackground,
                                        fontSize: 15)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCurrency = value;
                                _detectedLocationData =
                                    null; // Reset LBS jika pilih manual
                              });
                            },
                          ),
                          const SizedBox(height: 16),

                          // Input Amount
                          TextField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            style: TextStyle(
                                color: colorScheme.onBackground,
                                fontSize: 15,
                                fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              labelText: 'Jumlah (Amount)',
                              labelStyle: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14),
                              hintText: 'Masukkan jumlah',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: Icon(Icons.attach_money,
                                  color: colorScheme.primary),
                              filled: true,
                              fillColor: colorScheme.background,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.grey[300]!, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: colorScheme.primary, width: 2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Input Note
                          TextField(
                            controller: _noteController,
                            maxLines: 3,
                            style: TextStyle(
                                color: colorScheme.onBackground, fontSize: 15),
                            decoration: InputDecoration(
                              labelText: 'Catatan (Opsional)',
                              labelStyle: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: 14),
                              hintText: 'Tambahkan catatan...',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(
                                    bottom: 50), // Adjust alignment
                                child: Icon(Icons.note_outlined,
                                    color: colorScheme.primary),
                              ),
                              filled: true,
                              fillColor: colorScheme.background,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.grey[300]!, width: 1),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: colorScheme.primary, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Tombol Simpan
                    if (_isLoading)
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.primary.withOpacity(0.7),
                              colorScheme.secondary.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                            child:
                                CircularProgressIndicator(color: Colors.white)),
                      )
                    else
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              colorScheme.primary,
                              colorScheme.secondary
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _saveTransaction,
                            borderRadius: BorderRadius.circular(16),
                            child: const Center(
                              child: Text(
                                'SIMPAN TRANSAKSI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
