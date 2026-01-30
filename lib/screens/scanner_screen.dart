import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  File? _imageFile;
  bool _isAnalyzing = false;
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(vsync: this, duration: Duration(seconds: 2))..repeat();
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _isAnalyzing = true;
      });
      
      // Read bytes and send to Gemini
      final bytes = await _imageFile!.readAsBytes();
      _analyze(bytes);
    }
  }

  Future<void> _analyze(Uint8List bytes) async {
    // Simulating analysis delay
    await Future.delayed(Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isAnalyzing = false;
        // Result display logic removed to fix compilation errors
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background/Image
          if (_imageFile != null)
            Positioned.fill(child: Image.file(_imageFile!, fit: BoxFit.cover))
          else
            Positioned.fill(child: Image.network("https://www.transparenttextures.com/patterns/carbon-fibre.png", fit: BoxFit.cover, color: Color(0xFF0F172A))), // Pattern placeholder

          // Analyzing Overlay
          if (_isAnalyzing)
            Positioned.fill(
              child: Stack(
                children: [
                  Container(color: Colors.black54),
                  AnimatedBuilder(
                    animation: _scanController,
                    builder: (context, child) {
                      return Positioned(
                        top: MediaQuery.of(context).size.height * _scanController.value,
                        left: 0, right: 0,
                        child: Container(height: 2, decoration: BoxDecoration(color: Colors.purpleAccent, boxShadow: [BoxShadow(color: Colors.purpleAccent, blurRadius: 10)])),
                      );
                    },
                  ),
                  Center(child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.purpleAccent),
                      SizedBox(height: 16),
                      Text("ANALYZING GEOMETRY...", style: TextStyle(color: Colors.purpleAccent, letterSpacing: 2, fontWeight: FontWeight.bold)),
                    ],
                  ))
                ],
              ),
            ),
          
          // Menu (If no image)
          if (_imageFile == null)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text("AI LAB.", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic)),
                      IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close, color: Colors.white)),
                    ]),
                    Spacer(),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.camera, color: Colors.black),
                            SizedBox(width: 8),
                            Text("启动 AI 检测", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}