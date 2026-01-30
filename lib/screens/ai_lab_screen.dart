import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AiLabScreen extends StatefulWidget {
  const AiLabScreen({super.key});

  @override
  State<AiLabScreen> createState() => _AiLabScreenState();
}

class _AiLabScreenState extends State<AiLabScreen> with TickerProviderStateMixin {
  late AnimationController _scanLineController;
  late ScrollController _scrollController;
  Timer? _scrollTimer;
  String _scanSubject = 'SELF'; // SELF or TARGET

  @override
  void initState() {
    super.initState();
    // Scan line animation (2.5s loop)
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();

    // Auto-scroll for live scans
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  void _startAutoScroll() {
    const double scrollSpeed = 0.5; // pixels per tick
    const int tickDuration = 16; // ~60fps

    _scrollTimer = Timer.periodic(const Duration(milliseconds: tickDuration), (timer) {
      if (!_scrollController.hasClients) return;
      
      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.offset;
      
      if (currentScroll >= maxScroll) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(currentScroll + scrollSpeed);
      }
    });
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.5, -0.2), // center-top
                  radius: 1.0,
                  colors: [
                    const Color(0xFF701A75).withOpacity(0.3), // fuchsia-900/30
                    const Color(0xFF0F172A), // slate-900
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF701A75).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFF0ABFC).withOpacity(0.3)),
                            ),
                            child: const Text(
                              'AI LAB',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF34D399), // emerald-400
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'SYSTEM ONLINE',
                            style: TextStyle(
                              color: Color(0xFF34D399),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      // Activity Icon
                      const Icon(Icons.hub, color: Colors.white54, size: 20),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        
                        // Hero Card
                        _HeroCard(scanLineController: _scanLineController),
                        
                        const SizedBox(height: 24),
                        
                        // Live Scans Ticker
                        _LiveScansTicker(scrollController: _scrollController),
                        
                        const SizedBox(height: 32),
                        
                        // Feature Grid
                        const Text(
                          'AVAILABLE MODULES',
                          style: TextStyle(
                            color: Color(0xFF94A3B8), // slate-400
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureGrid(),
                        
                        const SizedBox(height: 100), // Bottom padding
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Action Area
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomActionArea(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    final features = [
      {
        'name': '黄金比例',
        'icon': Icons.architecture,
        'from': const Color(0xFFD946EF), // fuchsia-500
        'to': const Color(0xFF8B5CF6), // violet-500
        'border': const Color(0xFFF0ABFC), // fuchsia-300
        'delay': 0,
      },
      {
        'name': '皮肤分析',
        'icon': Icons.face,
        'from': const Color(0xFFEC4899), // pink-500
        'to': const Color(0xFFD946EF), // fuchsia-500
        'border': const Color(0xFFF472B6), // pink-400
        'delay': 100,
      },
      {
        'name': '骨相识别',
        'icon': Icons.grid_4x4,
        'from': const Color(0xFF8B5CF6), // violet-500
        'to': const Color(0xFF6366F1), // indigo-500
        'border': const Color(0xFFA78BFA), // violet-400
        'delay': 200,
      },
      {
        'name': '更多',
        'icon': Icons.add,
        'from': const Color(0xFF64748B), // slate-500
        'to': const Color(0xFF475569), // slate-600
        'border': const Color(0xFF94A3B8), // slate-400
        'delay': 300,
        'isMore': true,
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.8,
      children: features.map((item) => _FeatureItem(item: item)).toList(),
    );
  }

  Widget _buildBottomActionArea() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withOpacity(0.8),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle Switch
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B), // slate-800
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Stack(
                    children: [
                      // Sliding Background
                      AnimatedAlign(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        alignment: _scanSubject == 'SELF' 
                            ? Alignment.centerLeft 
                            : Alignment.centerRight,
                        child: FractionallySizedBox(
                          widthFactor: 0.5,
                          child: Container(
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildToggleButton('分析本体', Icons.person, 'SELF'),
                          ),
                          Expanded(
                            child: _buildToggleButton('分析目标', Icons.gps_fixed, 'TARGET'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Start Button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD946EF), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD946EF).withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.qr_code_scanner, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            '启动 AI 检测',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String label, IconData icon, String value) {
    final isSelected = _scanSubject == value;
    return GestureDetector(
      onTap: () => setState(() => _scanSubject = value),
      child: Container(
        height: 32,
        alignment: Alignment.center,
        color: Colors.transparent, // Hit test
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatefulWidget {
  final AnimationController scanLineController;

  const _HeroCard({super.key, required this.scanLineController});

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  bool _isHovering = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            height: 192,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF701A75).withOpacity(0.2),
                  blurRadius: 25,
                  offset: const Offset(0, 25),
                ),
              ],
              color: const Color(0xFF0F172A),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Image with Hover Scale
                  AnimatedScale(
                    scale: _isHovering ? 1.1 : 1.0,
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?q=80&w=1000&auto=format&fit=crop',
                      fit: BoxFit.cover,
                      color: Colors.white.withOpacity(0.6),
                      colorBlendMode: BlendMode.modulate,
                    ),
                  ),
                  
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          const Color(0xFF701A75).withOpacity(0.8),
                          const Color(0xFF0F172A).withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // Scanning Line
                  AnimatedBuilder(
                    animation: widget.scanLineController,
                    builder: (context, child) {
                      return Positioned(
                        top: 192 * widget.scanLineController.value,
                        left: 0,
                        right: 0,
                        child: Opacity(
                          opacity: widget.scanLineController.value < 0.1 || widget.scanLineController.value > 0.9 ? 0 : 1,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE879F9).withOpacity(0.8),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFE879F9).withOpacity(0.8),
                                  blurRadius: 15,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 300),
                      padding: _isHovering 
                          ? const EdgeInsets.only(bottom: 4)
                          : EdgeInsets.zero,
                      curve: Curves.easeOut,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD946EF),
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD946EF).withOpacity(0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Text(
                              'TRENDING',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                          
                          const Spacer(),
                          
                          const Text(
                            '深度面部\n美学解析',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              height: 1.0,
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          const Text(
                            'AI 正在解构你的五官比例...',
                            style: TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Chevron Button
                  Positioned(
                    right: 24,
                    bottom: 24,
                    child: ClipOval(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _isHovering 
                              ? const Color(0xFFD946EF)
                              : Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isHovering 
                                ? const Color(0xFFE879F9)
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: _isHovering 
                          ? const Icon(Icons.chevron_right, color: Colors.white, size: 20)
                          : BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveScansTicker extends StatefulWidget {
  final ScrollController scrollController;

  const _LiveScansTicker({super.key, required this.scrollController});

  @override
  State<_LiveScansTicker> createState() => _LiveScansTickerState();
}

class _LiveScansTickerState extends State<_LiveScansTicker> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.5).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recentScans = [
      {'avatar': 'https://i.pravatar.cc/150?u=10', 'score': 92},
      {'avatar': 'https://i.pravatar.cc/150?u=20', 'score': 88},
      {'avatar': 'https://i.pravatar.cc/150?u=30', 'score': 95},
      {'avatar': 'https://i.pravatar.cc/150?u=40', 'score': 84},
      {'avatar': 'https://i.pravatar.cc/150?u=50', 'score': 98},
    ];

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _pulseAnimation.value,
                    child: const Icon(Icons.graphic_eq, color: Color(0xFF34D399), size: 14),
                  );
                },
              ),
              const SizedBox(width: 6),
              const Text(
                'LIVE SCANS',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            width: 1,
            height: 16,
            color: Colors.white.withOpacity(0.1),
          ),
          
          Expanded(
            child: ListView.builder(
              controller: widget.scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: 1000,
              itemBuilder: (context, index) {
                final item = recentScans[index % recentScans.length];
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: _buildLiveScanItem(
                    item['avatar'] as String,
                    item['score'] as int,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveScanItem(String avatarUrl, int score) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            image: DecorationImage(
              image: NetworkImage(avatarUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          score.toString(),
          style: const TextStyle(
            color: Color(0xFFF0ABFC),
            fontSize: 10,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _FeatureItem extends StatefulWidget {
  final Map<String, dynamic> item;

  const _FeatureItem({super.key, required this.item});

  @override
  State<_FeatureItem> createState() => _FeatureItemState();
}

class _FeatureItemState extends State<_FeatureItem> {
  bool _isHovering = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isMore = widget.item['isMore'] == true;
    final Color fromColor = widget.item['from'] as Color;
    final Color toColor = widget.item['to'] as Color;
    final Color borderColor = widget.item['border'] as Color;
    final String name = widget.item['name'] as String;
    final IconData icon = widget.item['icon'] as IconData;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : (_isHovering ? 1.05 : 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [fromColor, toColor],
                  ),
                  border: Border.all(
                    color: _isHovering 
                        ? borderColor 
                        : Colors.white.withOpacity(0.05),
                    width: _isHovering ? 1.5 : 1.0,
                  ),
                  boxShadow: _isHovering
                      ? [
                          BoxShadow(
                            color: fromColor.withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 1,
                          )
                        ]
                      : [],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
