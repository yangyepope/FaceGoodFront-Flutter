import 'dart:async'; // 引入 Timer 所需的库
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 自定义状态栏 Widget
/// 模拟手机顶部的状态信息，包括动态时间、信号强度、WiFi 和电池电量
/// 
/// 修改记录:
/// - 更新了信号栏样式，匹配原型设计
/// - 增加了电量百分比显示
/// - 调整了布局和间距
class CustomStatusBar extends StatefulWidget {
  const CustomStatusBar({super.key});

  @override
  State<CustomStatusBar> createState() => _CustomStatusBarState();
}

/// 状态栏的状态类
/// 负责维护当前时间并定时更新
class _CustomStatusBarState extends State<CustomStatusBar> {
  late String _timeString; // 用于存储当前格式化后的时间字符串
  late Timer _timer; // 定时器，用于每分钟更新时间

  @override
  void initState() {
    super.initState();
    // 初始化时先获取一次当前时间
    _timeString = _formatTime(DateTime.now());
    // 启动定时器，每秒检查一次
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _getTime());
  }

  /// 获取并更新当前时间
  void _getTime() {
    final String formattedDateTime = _formatTime(DateTime.now());
    if (_timeString != formattedDateTime) {
      setState(() {
        _timeString = formattedDateTime;
      });
    }
  }

  /// 格式化时间为 HH:mm 格式
  String _formatTime(DateTime dateTime) {
    String hour = dateTime.hour.toString(); 
    String minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44, // 状态栏高度
      padding: const EdgeInsets.symmetric(horizontal: 20), // 左右内边距
      color: Colors.transparent, // 背景透明
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // 两端对齐
        crossAxisAlignment: CrossAxisAlignment.center, // 垂直居中
        children: [
          // 左侧：动态时间显示
          Text(
            _timeString,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13, // 调整为 13
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w500, // 调整字重
              height: 1.5,
            ),
          ),
          
          // 右侧：状态图标组 (信号、5G、WiFi、电量)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. 信号条区域 (固定宽度 18)
              SizedBox(
                width: 18,
                height: 11,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end, // 底部对齐
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // 平均分布
                  children: [
                    _buildSignalBar(5),
                    _buildSignalBar(7),
                    _buildSignalBar(9),
                    _buildSignalBar(11),
                  ],
                ),
              ),
              
              const SizedBox(width: 8), // 间距
              
              // 2. 5G 文本
              const Text(
                '5G',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              
              const SizedBox(width: 8), // 间距
              
              // 3. WiFi 图标 (自定义 SVG)
              SizedBox(
                width: 14,
                height: 14,
                child: SvgPicture.asset(
                  'assets/images/wifi.svg',
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  fit: BoxFit.contain,
                ),
              ),
              
              const SizedBox(width: 8), // 间距
              
              // 4. 电量百分比
              const Text(
                '98%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              
              const SizedBox(width: 4), // 间距
              
              // 5. 电池图标 (自定义 SVG)
              SizedBox(
                width: 18,
                height: 18,
                child: SvgPicture.asset(
                  'assets/images/battery.svg',
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建单个信号条
  /// [height] 信号条的高度
  Widget _buildSignalBar(double height) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6), // 圆角
      ),
    );
  }
}
