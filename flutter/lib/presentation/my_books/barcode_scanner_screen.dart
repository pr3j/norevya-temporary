import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A transient utility screen — pushed directly via Navigator (not
/// go_router) since it isn't a bookmarkable destination, just a modal
/// camera view that returns a scanned ISBN string via Navigator.pop.
///
/// This captures the ISBN number only. There's no metadata-lookup API
/// wired in yet, so it doesn't fill in title/author/cover — the user
/// still enters those, same as manual entry.
class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (digitsOnly.length != 10 && digitsOnly.length != 13) return;
    _handled = true;
    Navigator.of(context).pop(digitsOnly);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan ISBN barcode')),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Point the camera at the barcode on the back of the book',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
