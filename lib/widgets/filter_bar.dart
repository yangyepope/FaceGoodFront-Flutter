import 'package:flutter/material.dart';

/// 筛选栏代理类
/// 继承自 SliverPersistentHeaderDelegate 以实现吸顶效果
class FilterBarDelegate extends SliverPersistentHeaderDelegate {
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return const FilterBar();
  }

  @override
  double get maxExtent => 50.0; // 最大高度

  @override
  double get minExtent => 50.0; // 最小高度

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false; // 不需要重新构建
  }
}

/// 筛选栏组件 (StatefulWidget)
/// 包含左侧的可切换 Tabs 和右侧的定位信息
class FilterBar extends StatefulWidget {
  const FilterBar({super.key});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  // 当前选中的 Tab 索引
  int _selectedIndex = 0;
  
  // Tab 标题列表
  final List<String> _tabs = ['热门', '最新', '同城'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0E1A), // 背景色与 Scaffold 一致
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center, // 确保整体垂直居中
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center, // 确保左右两部分垂直居中对齐
        children: [
          // 左侧：筛选 Tabs
          Row(
            mainAxisSize: MainAxisSize.min,
            children: _tabs.asMap().entries.map((entry) {
              int idx = entry.key;
              String text = entry.value;
              bool isSelected = idx == _selectedIndex;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = idx;
                  });
                },
                // 使用 Container 包裹以增加点击区域，并处理间距
                child: Container(
                  color: Colors.transparent, // 透明背景
                  padding: const EdgeInsets.only(right: 24), // Tab 之间的间距
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tab 文本
                      Text(
                        text,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
                          fontSize: 16,
                          // 选中时加粗，未选中时普通
                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.normal,
                          height: 1.2, // 控制行高
                        ),
                      ),
                      const SizedBox(height: 4), // 文本与下划线的间距
                      
                      // 下划线
                      // 注意：即使未选中也保留占位空间，以保证垂直对齐一致，不会出现跳动
                      Container(
                        width: 20, // 下划线宽度
                        height: 3, // 下划线高度
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFF6339A) : Colors.transparent,
                          borderRadius: BorderRadius.circular(1.5), // 圆角
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          
          // 右侧：位置信息
          // 使用 Padding 调整垂直位置，使其文字与左侧 Tab 文字在同一水平线上
          // 左侧 Tab 结构为: Text + SizedBox(4) + Underline(3) -> 底部有 7px 的空间
          // 因此这里给右侧也添加 7px 的底部 Padding，使文字基线对齐
          Padding(
            padding: const EdgeInsets.only(bottom: 7), 
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 定位图标
                const Icon(
                  Icons.place, // 实心定位图标
                  color: Colors.white, // 改为白色 (或灰色)
                  size: 14,
                ),
                const SizedBox(width: 4), // 图标与文字间距
                // 城市名称
                const Text(
                  '杭州',
                  style: TextStyle(
                    color: Colors.white, // 改为白色
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    height: 1.2, 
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
