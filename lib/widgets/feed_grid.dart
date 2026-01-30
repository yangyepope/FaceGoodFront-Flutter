import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

/// 瀑布流内容网格 Widget
/// 使用 flutter_staggered_grid_view 实现不等高的卡片布局
class FeedGrid extends StatelessWidget {
  const FeedGrid({super.key});

  @override
  Widget build(BuildContext context) {
    // 模拟的数据列表
    final List<Map<String, dynamic>> items = [
      {'height': 240.0, 'title': '妆容教程', 'score': 95, 'hot': '12.5w', 'likes': '3.2k', 'type': 'image'},
      {'height': 200.0, 'title': 'OOTD', 'score': 92, 'hot': '8.3w', 'likes': '2.1k', 'type': 'image'},
      {'height': 180.0, 'title': '美妆测试', 'score': 88, 'hot': '', 'likes': '', 'type': 'promo'}, // 促销卡片
      {'height': 220.0, 'title': '街拍', 'score': 94, 'hot': '10w', 'likes': '5k', 'type': 'image'},
      {'height': 240.0, 'title': '每日穿搭', 'score': 90, 'hot': '1.5w', 'likes': '1.5w', 'type': 'video'},
      {'height': 190.0, 'title': '护肤心得', 'score': 89, 'hot': '9k', 'likes': '9k', 'type': 'image'},
    ];

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: 2, // 两列
        mainAxisSpacing: 16, // 主轴间距
        crossAxisSpacing: 16, // 交叉轴间距
        childCount: items.length,
        itemBuilder: (context, index) {
          return _buildFeedCard(items[index]);
        },
      ),
    );
  }

  /// 构建单个内容卡片
  /// [item] 数据项，包含评分、热度、点赞数等
  Widget _buildFeedCard(Map<String, dynamic> item) {
    final height = item['height'] as double;
    final isPromo = item['type'] == 'promo'; // 是否为促销卡片
    final score = item['score'] as int;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF1F2232), // 卡片背景色
        borderRadius: BorderRadius.circular(20), // 圆角
      ),
      child: Stack(
        children: [
          // 1. 背景内容 (图片或渐变)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: isPromo
                  ? Stack(
                      children: [
                        // Promo 卡片背景
                        Container(color: const Color(0xFF2C2F40)),
                        // Promo 按钮 (底部浮动)
                        Positioned(
                          bottom: 20,
                          left: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF9C2CF3), Color(0xFFF6339A)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: Text(
                                '立即测一测你的颜值上限',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: Colors.blueGrey[(score % 3 + 1) * 100], // 模拟不同图片背景
                      // child: Image.network(...) // 实际开发用图片
                    ),
            ),
          ),
          
          // 2. 右上角评分圆圈
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isPromo ? Colors.blue : const Color(0xFFF6339A), // Promo是蓝色圈，其他粉色
                  width: 2,
                ),
                color: Colors.black.withValues(alpha: 0.3), // 半透明底色
              ),
              child: Center(
                child: Text(
                  '$score',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          
          // 3. 底部信息栏 (仅非Promo卡片显示)
          if (!isPromo)
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  // 热度 (火苗图标)
                  const Icon(Icons.local_fire_department, color: Color(0xFFF68033), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    item['hot'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 点赞 (心形图标)
                  const Icon(Icons.favorite_border, color: Color(0xFFF6339A), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    item['likes'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
