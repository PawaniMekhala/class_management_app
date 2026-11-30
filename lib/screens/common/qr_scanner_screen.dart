// import 'package:flutter/material.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';

// import '../../core/theme/app_colors.dart';

// class QrScannerScreen extends StatefulWidget {
//   final String title;

//   const QrScannerScreen({super.key, this.title = 'Scan QR Code'});

//   @override
//   State<QrScannerScreen> createState() => _QrScannerScreenState();
// }

// class _QrScannerScreenState extends State<QrScannerScreen> {
//   bool _hasScanned = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.profileBackground,

//       appBar: AppBar(
//         title: Text(widget.title),
//         backgroundColor: AppColors.profileBackground,
//         foregroundColor: AppColors.authHeading,
//       ),

//       body: MobileScanner(
//         onDetect: (capture) {
//           // Prevent processing the same QR multiple times.
//           if (_hasScanned) return;

//           for (final barcode in capture.barcodes) {
//             final value = barcode.rawValue;

//             if (value == null || value.trim().isEmpty) {
//               continue;
//             }

//             _hasScanned = true;

//             // Return scanned QR value to the previous screen.
//             Navigator.pop(context, value);
//             break;
//           }
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/app_colors.dart';

class QrScannerScreen extends StatefulWidget {
  final String title;

  const QrScannerScreen({super.key, this.title = 'Scan QR Code'});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _hasScanned = false;

  late final MobileScannerController _controller;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;

      if (value == null || value.trim().isEmpty) continue;

      _hasScanned = true;

      Navigator.pop(context, value.trim());
      return;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          MobileScanner(controller: _controller, onDetect: _onDetect),

          // Dark overlay with a transparent scanning window
          CustomPaint(painter: _ScannerOverlayPainter()),

          // Scanning instructions
          Positioned(
            top: 45,
            left: 20,
            right: 20,
            child: Column(
              children: [
                const Text(
                  'Scan Student QR Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Place the QR code inside the frame',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Scanning frame
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 3),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          // Bottom instruction
          Positioned(
            bottom: 55,
            left: 20,
            right: 20,
            child: const Text(
              'Keep the QR code steady until it is detected.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const frameSize = 260.0;

    final frameRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: frameSize,
      height: frameSize,
    );

    final background = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final transparentWindow = Path()
      ..addRRect(RRect.fromRectAndRadius(frameRect, const Radius.circular(18)));

    final overlay = Path.combine(
      PathOperation.difference,
      background,
      transparentWindow,
    );

    canvas.drawPath(
      overlay,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
