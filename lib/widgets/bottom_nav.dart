import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/types.dart';
import '../providers/app_provider.dart';


class BottomNav extends StatelessWidget {
  final Function() onScanClick;

  const BottomNav({super.key, required this.onScanClick});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final activeTab = provider.activeTab;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Gradient Fade
        Container(
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Color(0xFF0F172A), Colors.transparent],
            ),
          ),
        ),
        // Glass Bar
        Container(
          height: 80,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: androidx.ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: EdgeInsets.fromLTRB(24, 12, 24, 24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                ),
                child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildNavItem(context, TabItem.home, LucideIcons.home, "首页", provider),
                _buildNavItem(context, TabItem.trending, LucideIcons.activity, "热门", provider),
                SizedBox(width: 48), // Spacer for Scan button
                _buildNavItem(context, TabItem.favorites, LucideIcons.heart, "收藏", provider),
                _buildNavItem(context, TabItem.profile, LucideIcons.user, "我的", provider),
              ],
            ),
        // Scan Button (Floating)
        Positioned(
          bottom: 30,
          child: _buildScanButton(context, activeTab),
        ),
      ],
    );
  }

  Widget _buildScanButton(BuildContext context, TabItem activeTab) {
    return Column(
      children: [
        if (activeTab != TabItem.profile)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Container( // Tooltip
               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
               decoration: BoxDecoration(
                 gradient: LinearGradient(colors: [Colors.purpleAccent, Colors.purple]),
                 borderRadius: BorderRadius.circular(20),
                 boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 15)],
               ),
               child: Text("立即测一测你的颜值上限", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        GestureDetector(
          onTap: onScanClick,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF0F172A), // Border color simulation
              border: Border.all(color: Color(0xFF0F172A), width: 4),
              boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.5), blurRadius: 20)],
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [Colors.purple, Colors.purpleAccent],
                ),
              ),
              child: Icon(LucideIcons.scanFace, color: Colors.white, size: 32),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(BuildContext context, TabItem item, IconData icon, String label, AppProvider provider) {
    final isActive = provider.activeTab == item;
    return GestureDetector(
      onTap: () => provider.setActiveTab(item),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isActive ? Colors.purpleAccent : Colors.grey, size: 24),
          SizedBox(height: 4),
          Text(label, style: TextStyle(color: isActive ? Colors.purpleAccent : Colors.grey, fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}