import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 底部导航栏 Widget
/// 包含 4 个 Tab 图标和一个中间的悬浮操作按钮 (FAB)
class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0; // 默认选中首页

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80, // 导航栏高度
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A).withOpacity(0.95), // 背景色，略微透明
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1), // 顶部细分割线
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround, // 平均分布
        children: [
          // 首页 Tab (Index 0)
          _buildNavItem(
            icon: SvgPicture.asset(
              'assets/images/home.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(
                _selectedIndex == 0 ? const Color(0xFFF6339A) : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: '首页',
            index: 0,
          ),
          // 热门 Tab (Index 1) - 使用 SVG 图标
          _buildNavItem(
            icon: SvgPicture.asset(
              'assets/images/hot.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(
                _selectedIndex == 1 ? const Color(0xFFF6339A) : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: '热门',
            index: 1,
          ),
          
          // 中间的 FAB (悬浮按钮)
          const SizedBox(width: 40), // 占位，为 FAB 留出空间
          
          // 收藏 Tab (Index 2)
          _buildNavItem(
            icon: Icon(
              Icons.favorite_border,
              size: 26,
              color: _selectedIndex == 2 ? const Color(0xFFF6339A) : Colors.grey,
            ),
            label: '收藏',
            index: 2,
          ),
          // 我的 Tab (Index 3)
          _buildNavItem(
            icon: Icon(
              Icons.person_outline,
              size: 26,
              color: _selectedIndex == 3 ? const Color(0xFFF6339A) : Colors.grey,
            ),
            label: '我的',
            index: 3,
          ),
        ],
      ),
    );
  }

  /// 构建单个导航项
  Widget _buildNavItem({required Widget icon, required String label, required int index}) {
    final bool isActive = _selectedIndex == index;
    
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque, // 确保点击区域覆盖整个 Column
      child: SizedBox( // 增加点击区域大小
        width: 60,
        height: 60,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFFF6339A) : Colors.grey,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

