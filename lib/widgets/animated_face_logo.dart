import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A reusable animated face logo that blinks and looks around.
/// The internal logic uses a 36x36 coordinate system (matching the original SVG).
/// It scales up/down to fit the provided size.
class AnimatedFaceLogo extends StatefulWidget {
  final double size;
  final Color color;

  const AnimatedFaceLogo({
    super.key, 
    this.size = 36.0, 
    this.color = Colors.white
  });

  @override
  State<AnimatedFaceLogo> createState() => _AnimatedFaceLogoState();
}

class _AnimatedFaceLogoState extends State<AnimatedFaceLogo> with SingleTickerProviderStateMixin {
  late AnimationController _eyeController;
  Timer? _animTimer;
  int _animState = 0; // 0: Normal, 1: Blink, 2: Left, 3: Right

  @override
  void initState() {
    super.initState();
    _eyeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _startAnimLoop();
  }

  void _startAnimLoop() {
    _animTimer = Timer.periodic(const Duration(milliseconds: 3000), (timer) {
      if (!mounted) return;
      int next = math.Random().nextInt(10);
      if (next < 4) _blink();
      else if (next < 7) _look(2);
      else _look(3);
    });
  }

  void _blink() async {
    if (!mounted) return;
    setState(() => _animState = 1);
    await _eyeController.forward();
    await _eyeController.reverse();
    if (mounted) setState(() => _animState = 0);
  }

  void _look(int direction) async {
    if (!mounted) return;
    setState(() => _animState = direction);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _animState = 0);
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    _eyeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scale the 36x36 content to fit the requested size
    final double scale = widget.size / 36.0;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.center, // Scale from center
        child: SizedBox(
          width: 36, height: 36, // Internal coordinate system
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Masked SVG: Shows everything EXCEPT the eyes
              ClipPath(
                clipper: _EyeMaskClipper(),
                child: SvgPicture.asset(
                  'assets/images/Icon.svg',
                  width: 36, height: 36,
                  colorFilter: ColorFilter.mode(widget.color, BlendMode.srcIn),
                ),
              ),
              
              // 2. Custom Animated Eyes (Drawn in the gaps)
              Positioned(
                left: 12, top: 13.5,
                child: _buildCustomEye(),
              ),
              Positioned(
                left: 21, top: 13.5,
                child: _buildCustomEye(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomEye() {
    return AnimatedBuilder(
      animation: _eyeController,
      builder: (context, child) {
        double scaleY = 1.0;
        double transX = 0.0;
        
        if (_animState == 1) { // Blink
          scaleY = (1.0 - _eyeController.value).clamp(0.1, 1.0);
        } else if (_animState == 2) { // Look Left
          transX = -1.5;
        } else if (_animState == 3) { // Look Right
          transX = 1.5;
        }

        return Transform.translate(
          offset: Offset(transX, 0),
          child: Transform.scale(
            scaleY: scaleY,
            alignment: Alignment.center,
            child: Container(
              width: 3, height: 3,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(1.5),
                boxShadow: [
                   BoxShadow(color: widget.color.withOpacity(0.5), blurRadius: 2, spreadRadius: 1)
                ]
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EyeMaskClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // Hardcoded for 36x36 based on original implementation
    final Path path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final Path leftEye = Path()..addOval(Rect.fromCenter(center: const Offset(13.5, 15), width: 6, height: 6));
    final Path rightEye = Path()..addOval(Rect.fromCenter(center: const Offset(22.5, 15), width: 6, height: 6));
    return Path.combine(PathOperation.difference, path, Path.combine(PathOperation.union, leftEye, rightEye));
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
