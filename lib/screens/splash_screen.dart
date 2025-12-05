import 'package:flutter/material.dart';
import 'package:trip/main.dart'; // Untuk memanggil getInitialScreen()

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  _navigateToNextScreen() async {
    // Durasi Splash Screen
    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    // Navigasi ke Halaman Login/Home
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => getInitialScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
     
      backgroundColor: const Color(0xFF00B686),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
           
            Image.asset(
              'assets/images/pg_launcher.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
            Text(
              'TripSaver',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 40),

            
            const CircularProgressIndicator(
              color: Colors.white, // Loading putih
            ),
          ],
        ),
      ),
    );
  }
}
