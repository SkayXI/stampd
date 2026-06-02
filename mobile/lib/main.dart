// Stampd Barista Scanner App
// Barista opens app, scans customer's wallet card barcode, stamp is added instantly.
// Distributed via direct APK link (Android) or TestFlight (iOS) — no App Store needed.

import 'package:flutter/material.dart';
import 'screens/scanner_screen.dart';

void main() {
  runApp(const StampdScannerApp());
}

class StampdScannerApp extends StatelessWidget {
  const StampdScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stampd Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5), // Stampd Indigo
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
      ),
      home: const ScannerScreen(),
    );
  }
}
