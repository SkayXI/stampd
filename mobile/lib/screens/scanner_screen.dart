// Stampd — Main scanner screen
// Barista points camera at customer's wallet card QR/barcode → stamp added → result shown.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

const String apiBase = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://stampd.com',
);

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;
  String? _lastResult;
  bool _isSuccess = false;

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() => _isProcessing = true);
    _controller.stop();

    try {
      final res = await http.post(
        Uri.parse('$apiBase/api/stamp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'passSerialNo': barcode!.rawValue}),
      );

      final data = jsonDecode(res.body);

      setState(() {
        _isSuccess = res.statusCode == 200 && data['success'] == true;
        _lastResult = _isSuccess
            ? data['message']
            : data['error'] ?? 'Something went wrong';
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _lastResult = 'Network error — check connection';
      });
    }

    // Show result for 2.5s then reset
    await Future.delayed(const Duration(milliseconds: 2500));
    setState(() {
      _isProcessing = false;
      _lastResult = null;
    });
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1B4B), // Stampd Midnight
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  const Text(
                    'Stamp·d',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Barista Scanner',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Scanner viewport
            Expanded(
              child: _isProcessing && _lastResult != null
                  ? _buildResult()
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: MobileScanner(
                        controller: _controller,
                        onDetect: _onBarcodeDetected,
                      ),
                    ),
            ),

            // Instruction
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _isProcessing ? '' : 'Point camera at customer\'s wallet card',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _isSuccess
            ? const Color(0xFF4F46E5) // Indigo
            : const Color(0xFFDC2626), // Red
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                color: Colors.white,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                _lastResult ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
