import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/types.dart';

class FeedDetailScreen extends StatefulWidget {
  final FeedItem item;
  const FeedDetailScreen({super.key, required this.item});

  @override
  State<FeedDetailScreen> createState() => _FeedDetailScreenState();
}

class _FeedDetailScreenState extends State<FeedDetailScreen> {
  int _currentIndex = 0;
  late List<String> _images;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _images = widget.item.images ?? [widget.item.imageUrl];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Top Bar (Author & Close)
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black87, Colors.transparent])),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: NetworkImage(widget.item.avatar ?? 'https://robohash.org/default'),
                        radius: 18,
                        backgroundColor: Colors.purple,
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.item.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(widget.item.author ?? '@FaceGood', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
                      child: Icon(Icons.close, color: Colors.white, size: 20),
                    ),
                  )
                ],
              ),
            ),
          ),

          // Main Image Carousel
          Center(
            child: Container(
              height: MediaQuery.of(context).size.height * 0.65,
              margin: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 20)],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  PageView.builder(
                    itemCount: _images.length,
                    onPageChanged: (idx) => setState(() => _currentIndex = idx),
                    itemBuilder: (ctx, idx) {
                      return CachedNetworkImage(
                        imageUrl: _images[idx],
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Center(child: CircularProgressIndicator(color: Colors.purple)),
                      );
                    },
                  ),
                  // Counter Pill
                  if (_images.length > 1)
                    Positioned(
                      top: 12, right: 12,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
                        child: Text("${_currentIndex + 1} / ${_images.length}", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  // Navigation Arrows (simplified)
                  if (_images.length > 1) ...[
                    if (_currentIndex > 0)
                      Positioned(left: 10, top: 0, bottom: 0, child: Center(child: Icon(Icons.chevron_left, color: Colors.white70, size: 32))),
                    if (_currentIndex < _images.length - 1)
                      Positioned(right: 10, top: 0, bottom: 0, child: Center(child: Icon(Icons.chevron_right, color: Colors.white70, size: 32))),
                  ]
                ],
              ),
            ),
          ),

          // Bottom Actions
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(24, 40, 24, 40),
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black, Colors.transparent])),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Actions
                  Row(
                    children: [
                      _buildActionBtn(icon: LucideIcons.heart, label: "点赞", isActive: _isLiked, onTap: () => setState(() => _isLiked = !_isLiked)),
                      SizedBox(width: 24),
                      _buildActionBtn(icon: LucideIcons.messageCircle, label: "评论"),
                      SizedBox(width: 24),
                      _buildActionBtn(icon: LucideIcons.share2, label: "分享"),
                    ],
                  ),
                  // Score
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("${widget.item.score}", style: TextStyle(color: Colors.purpleAccent, fontSize: 60, fontWeight: FontWeight.w900, height: 1.0)),
                      Text("AI 颜值评分", style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionBtn({required IconData icon, required String label, bool isActive = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white10),
            child: Icon(icon, color: isActive ? Colors.pinkAccent : Colors.white, size: 24),
          ),
          SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}