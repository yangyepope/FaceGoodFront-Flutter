import 'package:flutter/material.dart';
import 'dart:math' as math;

/// 顶部导航栏 Widget (TopNavBar)
///
/// 这是一个自定义的顶部导航组件，主要功能包括：
/// 1. 展示一系列可滚动的 Tab 标签（推荐、变美、穿搭等）。
/// 2. 选中状态高亮显示（白色加粗文字 + 底部粉色圆点）。
/// 3. 右侧包含一个渐变遮罩的搜索图标，确保留白和视觉美感。
/// 4. 完美还原设计稿的像素级对齐（特别是文字与圆点的垂直位置）。
/// 5. 当有内容被遮挡时，显示一个白色圆圈箭头提示，点击可快速滚动到最右侧。
/// 6. 包含点击抖动动画和鼠标悬停效果。
class TopNavBar extends StatefulWidget {
  const TopNavBar({super.key});

  @override
  State<TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends State<TopNavBar> with SingleTickerProviderStateMixin {
  /// 当前选中的 Tab 索引，默认为 0（第一个 Tab）
  int _selectedIndex = 0;

  /// 当前鼠标悬停的 Tab 索引，用于处理 Hover 效果
  int? _hoveredIndex;

  /// 滚动控制器，用于实现点击 Tab 时的自动滚动效果及监听滚动状态
  final ScrollController _scrollController = ScrollController();

  /// 抖动动画控制器
  late AnimationController _shakeController;

  /// 是否显示右侧滚动提示箭头
  bool _showScrollHint = false;

  /// Tab 标签文本列表
  final List<String> _tabs = ['推荐', '变美', '穿搭', '发型', '面相', 'PK', '榜单'];

  @override
  void initState() {
    super.initState();
    // 初始化抖动动画控制器
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // 监听滚动事件，动态更新提示箭头显隐
    _scrollController.addListener(_checkScroll);
    // 初始化完成后检查一次滚动状态
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkScroll());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_checkScroll);
    _scrollController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  /// 检查滚动位置，决定是否显示右侧提示箭头
  void _checkScroll() {
    if (!_scrollController.hasClients) return;

    // 如果当前滚动位置 + 阈值 < 最大滚动范围，说明右侧还有内容
    // 阈值设为 10，避免在极边缘时的闪烁
    final bool canScrollRight = _scrollController.offset < _scrollController.position.maxScrollExtent - 10;
    
    if (_showScrollHint != canScrollRight) {
      setState(() {
        _showScrollHint = canScrollRight;
      });
    }
  }

  /// 滚动到指定索引的 Tab 并使其居中
  void _scrollToIndex(int index) {
    // 假设每个 Tab 的总宽度（包含间距）
    // Tab 宽度 30 + 间距 24 = 54
    const double itemWidth = 30.0;
    const double separatorWidth = 24.0;
    const double totalItemWidth = itemWidth + separatorWidth;

    // 获取视口宽度 (屏幕宽度 - 左右 padding 16*2)
    // 注意：这里是一个估算，更精确的方法是使用 LayoutBuilder，但在定宽场景下通常足够
    final double viewportWidth = MediaQuery.of(context).size.width - 32;

    // 计算目标滚动偏移量：
    // (index * totalItemWidth) -> 目标 Item 的左边界位置
    // + (itemWidth / 2) -> 目标 Item 的中心点位置
    // - (viewportWidth / 2) -> 减去视口一半宽度，使 Item 中心与视口中心对齐
    double targetOffset = (index * totalItemWidth) + (itemWidth / 2) - (viewportWidth / 2);

    // 边界检查：确保不超出滚动范围
    if (targetOffset < 0) {
      targetOffset = 0;
    } else if (_scrollController.hasClients && targetOffset > _scrollController.position.maxScrollExtent) {
       targetOffset = _scrollController.position.maxScrollExtent;
    }

    // 执行平滑滚动
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// 滚动到最右侧
  void _scrollToEnd() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuart,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 54, // 固定高度 54，与设计稿一致
      padding: const EdgeInsets.symmetric(horizontal: 16), // 左右内边距 16
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A), // 背景色
        // 添加上下边框以增强层次感，颜色为微透明的白色，模拟细线分割效果
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1.0,
          ),
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1.0,
          ),
        ),
      ),
      // 使用 Stack 布局，为了在列表层之上覆盖右侧的搜索图标层
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          // ==========================================================
          // 1. 底部滚动列表层 (Scrollable List Layer)
          // ==========================================================
          Positioned.fill(
            child: ListView.separated(
              controller: _scrollController, // 绑定滚动控制器
              scrollDirection: Axis.horizontal, // 水平滚动
              // 右侧预留 50 的内边距，增加空间以适应搜索图标和箭头
              padding: const EdgeInsets.only(right: 50),
              itemCount: _tabs.length,
              // item 之间的间距：54(原容器宽) - 30(实际内容宽) = 24
              separatorBuilder: (context, index) => const SizedBox(width: 24),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedIndex;
                final isHovered = index == _hoveredIndex;
                final text = _tabs[index];

                return MouseRegion(
                  // 鼠标进入/移出事件，用于控制悬停效果
                  onEnter: (_) => setState(() => _hoveredIndex = index),
                  onExit: (_) => setState(() => _hoveredIndex = null),
                  child: GestureDetector(
                    // 点击事件：更新选中索引并滚动
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                      _scrollToIndex(index);
                      // 触发抖动动画
                      _shakeController.forward(from: 0);
                    },
                    behavior: HitTestBehavior.opaque, // 确保点击区域覆盖整个 Container
                    child: AnimatedBuilder(
                      animation: _shakeController,
                      builder: (context, child) {
                        // 仅对当前选中的 Tab 应用缩放脉冲动画
                        if (isSelected) {
                          // 使用正弦函数生成“由内而外变大再恢复”的脉冲效果 (Scale Pulse)
                          // value 0 -> 1
                          // sin(0..pi) -> 0 -> 1 -> 0
                          // scale: 1.0 -> 1.15 -> 1.0
                          final double scale = 1.0 + math.sin(_shakeController.value * math.pi) * 0.15;
                          return Transform.scale(
                            scale: scale,
                            child: child,
                          );
                        }
                        return child!;
                      },
                      child: Container(
                        width: 30, // 限制点击区域宽度为 30
                        height: 54, // 高度占满
                        alignment: Alignment.center,
                        child: Stack(
                          clipBehavior: Clip.none, // 允许子组件（如文字或圆点）溢出容器边界
                          alignment: Alignment.center,
                          children: [
                            // ------------------------------------------------
                            // A. 文字容器
                            // ------------------------------------------------
                            Container(
                              width: 30,
                              alignment: Alignment.center,
                              // 使用 OverflowBox 允许文字宽度超过 30 的限制
                              child: OverflowBox(
                                maxWidth: 60, // 允许最大宽度 60
                                child: AnimatedScale(
                                  // 悬停时放大 1.1 倍，增加交互感
                                  scale: isHovered ? 1.15 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOut,
                                  // 针对 "PK" 特殊调整垂直位置，使其视觉上与其他中文对齐
                                  child: Transform.translate(
                                    offset: Offset(0, text == 'PK' ? 2.0 : 0.0),
                                    child: Text(
                                      text,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                      // 选中时白色，未选中时灰色；悬停时也稍微变亮
                                      color: isSelected 
                                          ? Colors.white 
                                          : (isHovered ? Colors.white.withValues(alpha: 0.8) : const Color(0xFF697282)),
                                      fontSize: 14, // 缩小字体至 14
                                      // 不指定 fontFamily，让 Flutter 根据平台自动选择系统默认字体
                                      // Android -> Roboto, iOS -> SF Pro / SF UI
                                      // fontFamily: 'Roboto', 
                                      // 选中时使用 w900 (Heavy)，未选中时使用 w600 (SemiBold) 稍微加粗
                                      fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                      height: 1.50, // 行高 1.5
                                      // 选中时添加微弱阴影模拟更粗的字体效果
                                      shadows: isSelected
                                          ? [
                                              Shadow(
                                                offset: const Offset(0, 0),
                                                blurRadius: 0.5,
                                                color: Colors.white.withValues(alpha: 0.8),
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            ),
                            // ------------------------------------------------
                            // B. 底部粉色圆点 (仅选中时显示)
                            // ------------------------------------------------
                            if (isSelected)
                              Positioned(
                                // 文字居中时，bottom: 8 恰好位于文字下方
                                bottom: 8,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const ShapeDecoration(
                                    color: Color(0xFFF6339A), // 选中指示器颜色
                                    shape: CircleBorder(), // 圆形
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ==========================================================
          // 2. 固定搜索图标层 (Fixed Search Icon Layer)
          // ==========================================================
          // 调整层级：先放搜索图标层（背景），再放上面的提示图标，
          // 确保提示图标在最上层，可以被点击。
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 64, // 增加宽度以适应新的布局
            child: Container(
              decoration: BoxDecoration(
                // 渐变背景：从透明到黑色
                // 确保右侧是完全不透明的背景色，以实现 "彻底压住" 下方滚动的 Tab
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF0A0E1A).withValues(alpha: 0.0), // 左侧透明
                    const Color(0xFF0A0E1A), // 中间开始变为实色
                    const Color(0xFF0A0E1A), // 右侧完全实色
                  ],
                  // 调整停顿点，让实色区域更宽一点，确保覆盖效果
                  stops: const [0.0, 0.4, 1.0], 
                ),
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 0.0), // 移除右侧间距，使其靠右
                  child: Container(
                    width: 20, // 再次缩小：从 22 改为 20
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // 深色背景，带有轻微的透明度
                      color: const Color(0xFF1E2432).withValues(alpha: 0.8),
                      // 淡淡的白色边框
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.search,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: 12, // 再次缩小：从 14 改为 12
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ==========================================================
          // 3. 滚动提示箭头 (Scroll Hint Icon)
          // ==========================================================
          // 放在最后（最顶层），确保不被搜索图标层的渐变背景遮挡点击事件
          // 当右侧有内容被遮挡时显示
          if (_showScrollHint)
            Positioned(
              right: 34, // 向左微调：从 30 增加到 34，平衡左右间隙
              top: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: _scrollToEnd, // 点击滚动到最右侧
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: Container(
                    width: 16, // 缩小：从 20 改为 16
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9), // 白色半透明背景
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_right, // 箭头图标
                      color: Colors.black,
                      size: 12, // 缩小：从 16 改为 12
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
