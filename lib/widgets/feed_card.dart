import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/types.dart';

class FeedCard extends StatelessWidget {
  final FeedItem item;
  final VoidCallback onTap;

  const FeedCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: item.aspectRatio,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: Colors.grey[900]),
              ),
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
            // Score Ring (Top Right)
            Positioned(
              top: 12,
              right: 12,
              child: _buildScoreRing(item.score),
            ),
            // Multi Image Indicator
            if ((item.images?.length ?? 0) > 1)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(4)),
                  child: Row(
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white38, shape: BoxShape.circle)),
                    ],
                  ),
                ),
              ),
            // Bottom Info
            Positioned(
              bottom: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.flame, size: 12, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(item.views, style: TextStyle(color: Colors.orange[100], fontSize: 10, fontWeight: FontWeight.bold)),
                    Container(height: 10, width: 1, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 6)),
                    const Icon(LucideIcons.heart, size: 12, color: Colors.pinkAccent),
                    const SizedBox(width: 4),
                    Text(item.likes, style: TextStyle(color: Colors.pink[100], fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    ),
  );
}

  Widget _buildScoreRing(int score) {
    Color ringColor = score >= 90 ? Colors.pinkAccent : (score >= 80 ? Colors.cyanAccent : Colors.grey);
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.black45,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white10),
        boxShadow: [BoxShadow(color: ringColor.withValues(alpha: 0.4), blurRadius: 8)],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 2.5,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
            ),
          ),
          Text("$score", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}