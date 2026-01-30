import 'package:flutter/material.dart';

/// 周挑战横幅 Widget
/// 显示"Weekly Challenge"活动信息，包含标题、背景图和参与人数
class BannerCard extends StatelessWidget {
  const BannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // 占满宽度
      height: 180, // 高度
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24), // 更大的圆角
        // 黄色/橙色渐变背景
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFFFB300), Color(0xFFFB8C00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // 背景图片 (叠加)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Opacity(
                opacity: 0.3, // 稍微降低透明度，让背景色更显眼
                child: Image.asset(
                  'assets/images/banner_bg.png', // 假设的背景图
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(color: Colors.transparent),
                ),
              ),
            ),
          ),
          
          // 内容区域
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 顶部行：标签 + 参与人数
                Row(
                  children: [
                    // Weekly Challenge 标签
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'WEEKLY CHALLENGE',
                        style: TextStyle(
                          color: Color(0xFF8D6E63), // 棕色文字
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // 闪电图标和人数
                    const Icon(Icons.flash_on, color: Colors.black87, size: 16),
                    const SizedBox(width: 2),
                    const Text(
                      '2.4k joined',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                
                const Spacer(),
                
                // 主标题
                const Text(
                  'CYBER\nGOTH VIBE',
                  style: TextStyle(
                    color: Colors.black, // 黑色文字
                    fontSize: 28,
                    fontWeight: FontWeight.w900, // 极粗字体
                    height: 1.0,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                
                // 副标题
                Text(
                  'Upload your best cyberpunk makeover.\nWinner gets Pro Status.',
                  style: TextStyle(
                    color: Colors.black.withOpacity(0.7),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          
          // 右侧的装饰图片 (人物)
          // 实际开发中，这里应该是一张透明背景的 PNG 人物图
          Positioned(
            right: -20,
            bottom: -10,
            child: SizedBox(
              height: 180,
              width: 160,
              child: Opacity(
                opacity: 0.8,
                child: Image.asset(
                  'assets/images/cyber_girl.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.person,
                    size: 120,
                    color: Colors.black12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
