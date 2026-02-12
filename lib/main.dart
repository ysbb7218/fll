import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'services/tflite_service.dart';
import 'pages/artifact_detail_page.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Archeo Scan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: const Color(0xFFD4AF37), // Antique Gold
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFFC0C0C0), // Silver
          surface: Color(0xFF1E1E1E),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.latoTextTheme(ThemeData.dark().textTheme),
      ),
      home: const ArtifactIdentifierPage(),
    );
  }
}

class ArtifactIdentifierPage extends StatefulWidget {
  const ArtifactIdentifierPage({super.key});

  @override
  State<ArtifactIdentifierPage> createState() => _ArtifactIdentifierPageState();
}

class _ArtifactIdentifierPageState extends State<ArtifactIdentifierPage>
    with SingleTickerProviderStateMixin {
  final TfliteService _tfliteService = TfliteService();
  final ImagePicker _picker = ImagePicker();
  File? _image;
  List<dynamic>? _recognitions;
  bool _isLoading = false;
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _loadModel();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _loadModel() async {
    await _tfliteService.loadModel();
  }

  @override
  void dispose() {
    _tfliteService.dispose();
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _recognitions = null;
      });
      _classifyImage(File(pickedFile.path));
    }
  }

  Future<void> _classifyImage(File image) async {
    setState(() {
      _isLoading = true;
    });
    _scanController.repeat(reverse: true); // Start scanning animation

    // Simulate a slight delay for dramatic effect if needed, or just run model
    await Future.delayed(const Duration(milliseconds: 800));

    var recognitions = await _tfliteService.classifyImage(image);

    if (mounted) {
      setState(() {
        _recognitions = recognitions;
        _isLoading = false;
      });
      _scanController.stop();
      _scanController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F0F0F), // Deep black
                  Color(0xFF2C2C2C), // Dark Charcoal
                  Color(0xFF1A1A1A), // Graphite
                ],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child:
                      Text(
                            "ARCHEO SCAN",
                            style: GoogleFonts.cinzel(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                              color: const Color(0xFFD4AF37), // Gold
                              shadows: [
                                Shadow(
                                  blurRadius: 10.0,
                                  color: Colors.black.withOpacity(0.5),
                                  offset: const Offset(2.0, 2.0),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 800.ms)
                          .slideY(begin: -0.5, end: 0),
                ),

                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Frame / Image Container
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: double.infinity,
                                height: 400, // Fixed height for consistency
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFD4AF37,
                                    ).withOpacity(0.3),
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFD4AF37,
                                      ).withOpacity(0.1),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: _image != null
                                      ? Image.file(_image!, fit: BoxFit.cover)
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                                  Icons.museum_outlined,
                                                  size: 80,
                                                  color: Colors.white
                                                      .withOpacity(0.2),
                                                )
                                                .animate(
                                                  onPlay: (loop) => loop.repeat(
                                                    reverse: true,
                                                  ),
                                                )
                                                .scaleXY(
                                                  begin: 1,
                                                  end: 1.1,
                                                  duration: 2000.ms,
                                                ),
                                            const SizedBox(height: 20),
                                            Text(
                                              "Kalıntıyı Seçin",
                                              style: GoogleFonts.cinzel(
                                                color: Colors.white54,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                              // Scanning Animation Overlay
                              if (_isLoading)
                                AnimatedBuilder(
                                  animation: _scanController,
                                  builder: (context, child) {
                                    return Positioned(
                                      top: _scanController.value * 350,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 4,
                                        width: double.infinity,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD4AF37),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFD4AF37),
                                              blurRadius: 15,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),

                          // Space between image and result
                          const SizedBox(height: 24),

                          // Result Panel (Below Image)
                          if (_recognitions != null && !_isLoading)
                            ..._recognitions!.map((res) {
                              double conf = res["confidence"] * 100;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFD4AF37,
                                    ).withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "${res["label"]}".toUpperCase(),
                                            style: GoogleFonts.lato(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFFD4AF37),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          "%${conf.toStringAsFixed(1)}",
                                          style: GoogleFonts.lato(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: res["confidence"],
                                        backgroundColor: Colors.white10,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.getConfidenceColor(
                                                conf,
                                              ),
                                            ),
                                        minHeight: 6,
                                      ),
                                    ),
                                    if (conf > 50) ...[
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ArtifactDetailPage(
                                                      label: "${res["label"]}",
                                                      confidence:
                                                          res["confidence"],
                                                      image: _image!,
                                                    ),
                                              ),
                                            );
                                          },
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: const Color(
                                                0xFFD4AF37,
                                              ).withOpacity(0.5),
                                            ),
                                            foregroundColor: const Color(
                                              0xFFD4AF37,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                          ),
                                          child: Text(
                                            "DETAYLI İNCELE",
                                            style: GoogleFonts.cinzel(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ).animate().fadeIn().slideY(begin: 0.2, end: 0);
                            }).toList(),
                        ],
                      ),
                    ),
                  ),
                ),

                // Controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(30, 0, 30, 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPremiumButton(
                        context,
                        icon: Icons.photo_library_outlined,
                        label: "GALERİ",
                        onTap: () => _pickImage(ImageSource.gallery),
                      ),
                      const SizedBox(width: 20),
                      _buildPremiumButton(
                        context,
                        icon: Icons.camera_alt_outlined,
                        label: "KAMERA",
                        onTap: () => _pickImage(ImageSource.camera),
                        isPrimary: true,
                      ),
                    ],
                  ).animate().fadeIn(delay: 500.ms).moveY(begin: 50, end: 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: isPrimary ? const Color(0xFFD4AF37) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isPrimary ? Colors.black : const Color(0xFFD4AF37),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.cinzel(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isPrimary ? Colors.black : const Color(0xFFD4AF37),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppColors {
  static Color getConfidenceColor(double confidence) {
    if (confidence > 80) return const Color(0xFF4CAF50); // High - Green
    if (confidence > 50) return const Color(0xFFFFC107); // Medium - Amber
    return const Color(0xFFF44336); // Low - Red
  }
}
