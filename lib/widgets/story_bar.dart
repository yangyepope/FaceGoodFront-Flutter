import 'package:flutter/material.dart';

/// 故事栏 Widget
/// 显示用户头像列表，第一个为添加按钮，后续为其他用户的故事
class StoryBar extends StatelessWidget {
  const StoryBar({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> users = [
      {'name': 'Cyber_V', 'image': 'assets/images/user1.png'},
      {'name': 'NeonGirl', 'image': 'assets/images/user2.png'},
      {'name': 'Glitch01', 'image': 'assets/images/user3.png'},
      {'name': 'Alita', 'image': 'assets/images/user4.png'},
      {'name': 'User5', 'image': 'assets/images/user5.png'},
      {'name': 'User6', 'image': 'assets/images/user6.png'},
    ];

    return SizedBox(
      height: 90, // 故事栏高度
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // 水平滚动
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: users.length + 1, // +1 是因为第一个是 Me 按钮
        itemBuilder: (context, index) {
          // 第一个项为"添加故事"按钮
          if (index == 0) {
            return _buildAddStory();
          }
          // 后续项为用户头像
          final user = users[index - 1];
          return _buildStoryAvatar(user['name']!, index);
        },
      ),
    );
  }

  /// 构建"添加故事"按钮 (Me)
  Widget _buildAddStory() {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          // 暗色背景圆形，中间有加号
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1F2232), // 暗色背景
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: const Center(
              child: Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(height: 6),
          // 文本标签
          const Text(
            'Me',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// 构建其他用户的故事头像
  /// [name] 用户名
  /// [index] 索引，用于生成不同的模拟颜色
  Widget _buildStoryAvatar(String name, int index) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(2), // 边框与头像的间距
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // 渐变边框 (紫色 -> 粉色)
              gradient: const LinearGradient(
                colors: [Color(0xFF9C2CF3), Color(0xFFF6339A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1F2232), // 内层背景，防止透明图片透底
              ),
              child: ClipOval(
                child: Container(
                  color: Colors.grey[(index % 5 + 1) * 100], // 模拟不同颜色的头像背景
                  // 这里应该加载真实图片 Image.asset(image)
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // 用户名
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFF539DF3), // 名字颜色似乎是偏蓝色的
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
