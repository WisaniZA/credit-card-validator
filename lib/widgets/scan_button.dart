
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ScanButton extends StatelessWidget {
  final Function(String cardNumber, String cardType) onScanComplete;
  final VoidCallback onScanPressed; // For the main form button

  const ScanButton({
    Key? key,
    required this.onScanComplete,
    required this.onScanPressed,
  }) : super(key: key);

  Future<void> _showScanOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _chooseFromGallery(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _takePhoto(BuildContext context) async {
    final picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (pickedFile != null) {
        _processImage(File(pickedFile.path), context);
      }
    } catch (e) {
      _showError(context, 'Failed to take photo: $e');
    }
  }

  Future<void> _chooseFromGallery(BuildContext context) async {
    final picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (pickedFile != null) {
        _processImage(File(pickedFile.path), context);
      }
    } catch (e) {
      _showError(context, 'Failed to choose image: $e');
    }
  }

  void _processImage(File imageFile, BuildContext context) {
    // In a real app, you would integrate with an OCR library here
    // For this example, we'll simulate OCR processing with a delay

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return  AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Processing card image...'),
            ],
          ),
        );
      },
    );

    // Simulate OCR processing delay
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context); // Close the loading dialog

      // Simulate OCR results - in a real app, this would come from OCR processing
      final simulatedResults = _simulateOcrResults();

      onScanComplete(simulatedResults['cardNumber']!, simulatedResults['cardType']!);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Card scanned successfully!'),
          duration: Duration(seconds: 2),
        ),
      );
    });
  }

  Map<String, String> _simulateOcrResults() {
    // Simulate different card types for demonstration
    final cards = [
      {'number': '4574487405351567', 'type': 'Visa'},
      {'number': '5212345678901234', 'type': 'Mastercard'},
      {'number': '341234567890123', 'type': 'American Express'},
      {'number': '6011123456789012', 'type': 'Discover'},
    ];

    // Return a random card for simulation
    return cards[DateTime.now().millisecond % cards.length];
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _showScanOptions(context),
      icon: const Icon(Icons.camera_alt),
      label: const Text('Scan Card'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

// Alternative: Simple scan button without options
class SimpleScanButton extends StatelessWidget {
  final Function(String cardNumber, String cardType) onScanComplete;

  const SimpleScanButton({
    Key? key,
    required this.onScanComplete,
  }) : super(key: key);

  Future<void> _scanCard(BuildContext context) async {
    final picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (pickedFile != null) {
        // Simulate OCR processing
        final simulatedResults = _simulateOcrResults();
        onScanComplete(simulatedResults['cardNumber']!, simulatedResults['cardType']!);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Card scanned successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to scan card: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Map<String, String> _simulateOcrResults() {
    return {'number': '4574487405351567', 'type': 'Visa'};
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _scanCard(context),
      child: const Text('Scan Card'),
    );
  }
}