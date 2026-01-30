import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'animated_face_logo.dart';

/// 1:1 Replica of the React Custom Floating Action Button (Refined Version)
///
/// Features:
/// 1. Concentric Layout (Ring 70px & Button 64px - Tight Gap).
/// 2. Masked Face Animation: SVG eyes are masked out, replaced by custom animated eyes.
/// 3. Tuned Particle System: Particles fly up to the tooltip.
/// 4. Shockwave Effect: Two intense energy waves diffusing outward.
class CustomFloatingActionButton extends StatefulWidget {
  final VoidCallback? onPressed;

  const CustomFloatingActionButton({super.key, this.onPressed});

  @override
  State<CustomFloatingActionButton> createState() => _CustomFloatingActionButtonState();
}

class _CustomFloatingActionButtonState extends State<CustomFloatingActionButton> with TickerProviderStateMixin {
  late AnimationController _rotateController;
  late AnimationController _bounceController;
  late AnimationController _shockwaveController;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    // 1. Rotate: 8s loop
    _rotateController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    // 2. Bounce: 2s loop (reverse)
    _bounceController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    // 3. Shockwave: 2s loop (Faster for impact)
    _shockwaveController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    // 4. Sparkle: 3s loop
    _sparkleController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _rotateController.dispose();
    _bounceController.dispose();
    _shockwaveController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Increase height to accommodate higher tooltip
    return SizedBox(
      width: 120,
      height: 160, 
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // --- 1. Shockwaves (Energy Waves) ---
          // Wave 1
          IgnorePointer(child: _buildShockwave(delay: 0.0)),
          // Wave 2 (Close gap)
          IgnorePointer(child: _buildShockwave(delay: 0.15)),

          // --- 2. Rotating Dashed Ring & Satellite ---
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _rotateController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotateController.value * 2 * math.pi,
                  child: SizedBox(
                    width: 70, height: 70, // Tight gap (Button 64, Ring 70 -> 3px gap)
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Dashed Ring
                        CustomPaint(
                          size: const Size(70, 70),
                          painter: _DashedRingPainter(
                            color: Colors.white.withOpacity(0.2), // Dimmer/Lighter
                            strokeWidth: 1.5,
                            dashWidth: 4,
                            dashSpace: 6,
                          ),
                        ),
                        // Orbiting Satellite
                        Transform.translate(
                          offset: const Offset(0, -35), // Radius 35
                          child: Container(
                            width: 6, height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.white.withOpacity(0.8), blurRadius: 10, spreadRadius: 3),
                                const BoxShadow(color: Color(0xFFD946EF), blurRadius: 15, spreadRadius: 5),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- 3. Main Button (Static Body) ---
          GestureDetector(
            onTap: widget.onPressed,
            child: Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFFC026D3), Color(0xFF7E22CE)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFD946EF).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Top Shine
                  Positioned(
                    top: 0, left: 0, right: 0, height: 32,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.white.withOpacity(0.4), Colors.transparent],
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                    ),
                  ),

                  // Sparkles (Floating light spots) - Inside button
                  const Positioned.fill(
                     child: _Sparkles(),
                  ),

                  // Animated Face (Masked SVG + Custom Eyes)
                  const AnimatedFaceLogo(size: 36, color: Colors.white),
                ],
              ),
            ),
          ),
          
          // --- 4. Tooltip (Bounce & Higher) ---
          Positioned(
            top: 0, // Stack height increased, relative top
            child: Transform.translate(
              offset: const Offset(0, -10), // Push up further
              child: IgnorePointer(child: _Tooltip(controller: _bounceController)),
            ),
          ),

          // --- 5. Particles (Global - Flies to Tooltip & Above) ---
          // Rendered LAST to be on TOP of everything (unblocked)
          const Positioned.fill(
            child: IgnorePointer(child: _ParticleSystem()),
          ),
        ],
      ),
    );
  }

  Widget _buildShockwave({required double delay}) {
    return AnimatedBuilder(
      animation: _shockwaveController,
      builder: (context, child) {
        final double rawT = (_shockwaveController.value + delay) % 1.0;
        final double t = Curves.easeOutQuad.transform(rawT); // Slower ease for better visibility
        
        // Scale: 1.0 -> 2.8 (Larger expansion to separate from button)
        final double scale = 1.0 + (1.8 * t); 
        final double opacity = (1.0 - t).clamp(0.0, 1.0);

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // Stronger, more visible gradient pushed to the edge
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD946EF).withOpacity(0.0), // Center transparent
                  const Color(0xFFF0ABFC).withOpacity(opacity * 0.25), // Reduced from 0.4 to 0.25 for fainter effect
                  const Color(0xFFD946EF).withOpacity(0.0), // Edge transparent
                ],
                // Pushed stops to [0.7, 0.95] so it's not hidden behind the button (which covers center)
                stops: const [0.6, 0.9, 1.0], 
              ),
            ),
          ),
        );
      },
    );
  }
}

// --- Sparkles Widget ---
class _Sparkles extends StatefulWidget {
  const _Sparkles();
  @override
  State<_Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<_Sparkles> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildSingleSparkle(align: const Alignment(-0.5, -0.6), delay: 0.0, color: Colors.white, size: 3),
        _buildSingleSparkle(align: const Alignment(0.6, -0.4), delay: 0.3, color: const Color(0xFFE879F9), size: 4),
        _buildSingleSparkle(align: const Alignment(-0.4, 0.5), delay: 0.6, color: const Color(0xFFD8B4FE), size: 3),
        _buildSingleSparkle(align: const Alignment(0.5, 0.4), delay: 0.8, color: const Color(0xFFF9A8D4), size: 3),
      ],
    );
  }

  Widget _buildSingleSparkle({required Alignment align, required double delay, required Color color, required double size}) {
    return Align(
      alignment: align,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double rawT = (_controller.value + delay) % 1.0;
          final double t = Curves.easeInOut.transform(rawT);
          final double dy = -20.0 * t; // Gentle float up
          final double rotation = math.pi * t;
          double opacity = 0.0;
          if (rawT < 0.2) opacity = rawT * 5;
          else if (rawT > 0.8) opacity = (1.0 - rawT) * 5;
          else opacity = 1.0;

          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: rotation,
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: size, height: size,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: color, blurRadius: 4, spreadRadius: 1)],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}





// --- Particle System (Flying High & Ambient) ---
class _ParticleSystem extends StatefulWidget {
  const _ParticleSystem();
  @override
  State<_ParticleSystem> createState() => _ParticleSystemState();
}

class _Particle {
  double x, y;
  double vx, vy;
  double life;
  bool isDropper;
  Color color; // Add color property
  double size; // Add size for "energy" variation

  _Particle({
    required this.x, required this.y,
    this.vx = 0, this.vy = 0,
    this.life = 1.0,
    this.isDropper = false,
    this.color = Colors.white,
    this.size = 2.0,
  });
}

class _ParticleSystemState extends State<_ParticleSystem> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_Particle> _particles = [];
  final math.Random _rnd = math.Random();
  bool _dropping = false;

  // Define a palette of colors for particles
  final List<Color> _particleColors = [
    Colors.white,
    Colors.white, // Higher weight for white
    const Color(0xFFEC4899), // Pink
    const Color(0xFFA855F7), // Purple
    const Color(0xFF4F46E5), // Indigo
    Colors.cyanAccent,       // Cyan for contrast
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _spawnDropper();
  }

  void _spawnDropper() {
    _particles.add(_Particle(
      x: 0, y: -32,
      vy: 0.1, 
      isDropper: true,
      color: Colors.white,
      size: 3.0,
    ));
    _dropping = true;
  }

  void _tick(Duration elapsed) {
    if (!mounted) return;
    
    // 1. Ambient Particle Spawning (Random Upward Floaters)
    if (_rnd.nextDouble() < 0.05) { // Increased slightly from 0.03 to 0.05
      double startX = (_rnd.nextDouble() - 0.5) * 50; 
      double speed = 0.15 + _rnd.nextDouble() * 0.25; // Speed variation
      Color pColor = _particleColors[_rnd.nextInt(_particleColors.length)];
      // Random transparency for some particles
      if (_rnd.nextBool()) pColor = pColor.withOpacity(0.5 + _rnd.nextDouble() * 0.5);

      _particles.add(_Particle(
        x: startX,
        y: 10 + _rnd.nextDouble() * 10, 
        vx: (_rnd.nextDouble() - 0.5) * 0.4, 
        vy: -speed, 
        life: 1.0,
        isDropper: false,
        color: pColor,
        size: 1.5 + _rnd.nextDouble() * 2.0, // Size 1.5 - 3.5
      ));
    }

    // 2. Update existing particles
    for (int i = _particles.length - 1; i >= 0; i--) {
      var p = _particles[i];
      
      if (p.isDropper) {
        p.y += p.vy;
        p.vy += 0.005; 
        
        if (p.y >= 10) {
          _explode(p.x, p.y);
          _particles.removeAt(i);
        }
      } else {
        // Floaters (Explosion + Ambient)
        p.x += p.vx;
        p.y += p.vy;
        
        // Very slow fade to allow reaching high
        p.life -= 0.003; 
        
        // Kill if too high or dead
        if (p.life <= 0 || p.y < -150) { 
          _particles.removeAt(i);
        }
      }
    }

    if (_particles.isEmpty && !_dropping) {
       _spawnDropper();
    }

    setState(() {});
  }

  void _explode(double x, double y) {
    _dropping = false;
    for (int i = 0; i < 5; i++) { // Increased to 5
      double angle = -math.pi/2 + (_rnd.nextDouble() - 0.5) * 2;
      double speed = 0.4 + _rnd.nextDouble() * 0.4;
      Color pColor = _particleColors[_rnd.nextInt(_particleColors.length)];
      
      _particles.add(_Particle(
        x: x, y: y,
        vx: math.cos(angle) * speed * 0.3,
        vy: -speed, 
        life: 1.0,
        isDropper: false,
        color: pColor,
        size: 2.0 + _rnd.nextDouble() * 1.5,
      ));
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ParticlePainter(_particles));
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  _ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final center = Offset(size.width / 2, size.height / 2);

    for (var p in particles) {
      double opacity = p.life.clamp(0.0, 1.0);
      paint.color = Colors.white.withOpacity(opacity * 0.6); // Slightly more transparent
      // Ambient/Exploded particles are small, Dropper is larger
      double radius = p.isDropper ? 2.5 : (1.0 + math.Random(p.hashCode).nextDouble()); 
      canvas.drawCircle(center + Offset(p.x, p.y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

class _Tooltip extends StatelessWidget {
  final AnimationController controller;
  const _Tooltip({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final double t = Curves.easeInOut.transform(controller.value);
        final double offsetY = -8.0 * t;
        return Transform.translate(offset: Offset(0, offsetY), child: child);
      },
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                const Color(0xFFEC4899).withOpacity(0.95),
                const Color(0xFFA855F7).withOpacity(0.95),
                const Color(0xFF4F46E5).withOpacity(0.95),
              ]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 0.5),
              boxShadow: [BoxShadow(color: const Color(0xFFEC4899).withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text("✨ ", style: TextStyle(fontSize: 12)),
                Text("立即测一测你的颜值上限", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
              ],
            ),
          ),
          Positioned(
            bottom: 2,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: Color(0xFF4F46E5)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  _DashedRingPainter({required this.color, required this.strokeWidth, required this.dashWidth, required this.dashSpace});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = strokeWidth;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Draw dashed circle
    double circumference = 2 * math.pi * radius;
    double dashAngle = (dashWidth / circumference) * 2 * math.pi;
    double gapAngle = (dashSpace / circumference) * 2 * math.pi;
    
    double currentAngle = -math.pi / 2;
    while (currentAngle < 1.5 * math.pi) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), currentAngle, dashAngle, false, paint);
      currentAngle += dashAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => true;
}
