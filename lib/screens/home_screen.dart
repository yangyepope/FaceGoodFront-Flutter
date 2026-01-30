import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/types.dart';
import '../widgets/feed_card.dart';
import '../widgets/top_nav_bar.dart';
import '../widgets/bottom_nav_bar.dart';
import 'feed_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Mock Data
  final List<FeedItem> _feedItems = [
    FeedItem(id: '1', imageUrl: 'https://images.unsplash.com/photo-1620641788421-7a1c342ea42e', images: ['https://images.unsplash.com/photo-1620641788421-7a1c342ea42e', 'https://images.unsplash.com/photo-1605806616949-1e87b487bc2a'], title: 'Neon Angel', subtitle: 'Cyber', score: 95, views: '12.5w', likes: '3.2k', aspectRatio: 3/5, author: '@FaceGood', avatar: 'https://robohash.org/1'),
    FeedItem(id: '2', imageUrl: 'https://images.unsplash.com/photo-1535295972055-1c762f4483e5', title: 'Digital Soul', subtitle: 'Holo', score: 88, views: '6.7w', likes: '1.8k', aspectRatio: 3/4, author: '@Soul', avatar: 'https://robohash.org/2'),
    FeedItem(id: '3', imageUrl: 'https://images.unsplash.com/photo-1615813967515-e1838c1c5116', title: 'Chrome', subtitle: 'Night', score: 100, views: '28.6w', likes: '8.9k', aspectRatio: 4/5),
    FeedItem(id: '4', imageUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d', title: 'Rogue', subtitle: 'Undg', score: 91, views: '11.4w', likes: '3.6k', aspectRatio: 1.0),
    FeedItem(id: '5', imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330', title: 'Ethereal', subtitle: 'Dream', score: 87, views: '13.7w', likes: '4.1k', aspectRatio: 3/4),
    FeedItem(id: '6', imageUrl: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97', title: 'Radiant', subtitle: 'Glow', score: 92, views: '8.3w', likes: '2.1k', aspectRatio: 3/5),
    FeedItem(id: '7', imageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80', title: 'Mystical', subtitle: 'Vibe', score: 94, views: '15.2w', likes: '4.5k', aspectRatio: 3/4),
    FeedItem(id: '8', imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d', title: 'Sonic', subtitle: 'Edge', score: 85, views: '9.8w', likes: '2.5k', aspectRatio: 3/4),
    FeedItem(id: '9', imageUrl: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e', title: 'Phoenix', subtitle: 'Rise', score: 76, views: '5.2w', likes: '1.3k', aspectRatio: 3/5),
    FeedItem(id: '10', imageUrl: 'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937', title: 'Stellar', subtitle: 'Space', score: 82, views: '7.9w', likes: '2.2k', aspectRatio: 3/4),
    FeedItem(id: '11', imageUrl: 'https://images.unsplash.com/photo-1541580621-5ce2dadde0b0', title: 'Cosmic', subtitle: 'Wave', score: 73, views: '4.8w', likes: '1.1k', aspectRatio: 3/4),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Color(0xFF0A0E1A),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Top Navigation Bar
                const TopNavBar(),
                // Masonry Grid
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12, right: 12, top: 9, bottom: 90),
                      child: MasonryGridView.count(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        itemCount: _feedItems.length,
                        itemBuilder: (context, index) {
                          return FeedCard(
                            item: _feedItems[index],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FeedDetailScreen(item: _feedItems[index]),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Bottom Navigation Bar
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNavBar(),
            ),
          ],
        ),
      ),
    );
  }
}


