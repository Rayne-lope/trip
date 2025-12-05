import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
// (BARU) Impor package dotenv
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Impor Model
import 'package:trip/models/transaction.dart';
import 'package:trip/models/user.dart';

// Impor Service & Repo
import 'package:trip/services/exchange_service.dart';
import 'package:trip/repositories/transaction_repository.dart';
import 'package:trip/services/notification_service.dart';
import 'package:trip/services/auth_service.dart';

// Impor Screen
import 'package:trip/screens/login_screen.dart';
import 'package:trip/screens/app_shell.dart';
import 'package:trip/screens/splash_screen.dart';

// === Variabel Global ===
late Box<Transaction> transactionsBox;
late Box<dynamic> settingsBox;
late Box<User> userBox;
late TransactionRepository transactionRepo;
late ExchangeService exchangeService;
late NotificationService notificationService;
late AuthService authService;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  await dotenv.load(fileName: ".env");

  // Initialize timezone
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

  // Initialize Hive
  await Hive.initFlutter();

  const secureStorage = FlutterSecureStorage();
  String? encryptionKeyBase64 = await secureStorage.read(key: 'hive_key');
  late List<int> encryptionKey;

  if (encryptionKeyBase64 == null) {
    encryptionKey = Hive.generateSecureKey();
    await secureStorage.write(
      key: 'hive_key', // Fixed: changed from 'key' to 'hive_key'
      value: base64UrlEncode(encryptionKey),
    );
  } else {
    encryptionKey = base64Url.decode(encryptionKeyBase64);
  }

  // Register adapters
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(UserAdapter());

  // Open boxes
  transactionsBox = await Hive.openBox<Transaction>(
    'transactionsBox',
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

 


  settingsBox = await Hive.openBox<dynamic>(
    'settingsBox',
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  userBox = await Hive.openBox<User>(
    'userBox',
    encryptionCipher: HiveAesCipher(encryptionKey),
  );

  // Initialize services
  transactionRepo = TransactionRepository();
  exchangeService = ExchangeService();
  notificationService = NotificationService();
  authService = AuthService();

  // Initialize notification service
  await notificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // (Palet Warna dan Tema Anda tetap sama)
    final ColorScheme appColorScheme = ColorScheme.light(
      primary: const Color(0xFF00B686),
      primaryContainer: const Color(0xFF00A173),
      secondary: const Color(0xFF4ADE80),
      background: const Color(0xFFF9FAFB),
      surface: const Color(0xFFFFFFFF),
      error: const Color(0xFFEF4444),
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onBackground: const Color(0xFF1F2937),
      onSurface: const Color(0xFF1F2937),
      onError: Colors.white,
    );

    final ThemeData appTheme = ThemeData.from(
      colorScheme: appColorScheme,
      useMaterial3: true,
    ).copyWith(
      scaffoldBackgroundColor: appColorScheme.background,
      textTheme: Theme.of(context).textTheme.apply(
            bodyColor: const Color(0xFF1F2937),
            displayColor: const Color(0xFF1F2937),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: appColorScheme.surface,
        foregroundColor: appColorScheme.onSurface,
        elevation: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: appColorScheme.primary,
          foregroundColor: appColorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 1,
        color: appColorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: appColorScheme.primary,
        unselectedItemColor: const Color(0xFF6B7280),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        labelStyle: const TextStyle(color: Color(0xFF6B7280)),
      ),
    );

    return MaterialApp(
      title: 'TripSaver',
      theme: appTheme,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

Widget getInitialScreen() {
  final String? loggedInUser = authService.getSession();
  if (loggedInUser != null) {
    return const AppShell();
  } else {
    return const LoginScreen();
  }
}
