import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:share_plus/share_plus.dart';
import 'package:in_app_review/in_app_review.dart';
import '../widgets/menu_tile.dart';
import 'about_screen.dart';
import 'contact_screen.dart';
import 'donate_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _shareApp() {
    String shareText;
    
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS) {
      shareText = 'Check out Beat Timer - simple workout timer!\n\nhttps://apps.apple.com/us/app/beat-timer-workout-timer/id6834075968';
    } else {
      shareText = 'Check out Beat Timer - simple workout timer!\n\nhttps://play.google.com/store/apps/details?id=com.marijapetrovic.beattimer';
    }
    
    SharePlus.instance.share(ShareParams(text: shareText));
  }

  Future<void> _rateApp() async {
    final inAppReview = InAppReview.instance;
    
    if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    } else {
      // Fallback - open store listing
      inAppReview.openStoreListing(
        appStoreId: '6834075968',
        microsoftStoreId: null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          title: Text('More'),
          centerTitle: false,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              MenuTile(
                icon: Icons.favorite_outline,
                title: 'Support the App',
                subtitle: 'Leave a donation',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const DonateScreen(),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 12),
              
              MenuTile(
                icon: Icons.star_outline,
                title: 'Rate the App',
                subtitle: 'Leave a review on the store',
                onTap: () => _rateApp(),
              ),
              
              const SizedBox(height: 12),
              
              MenuTile(
                icon: Icons.share_outlined,
                title: 'Share',
                subtitle: 'Tell your friends about Beat Timer',
                onTap: () => _shareApp(),
              ),
              
              const SizedBox(height: 12),
              
              MenuTile(
                icon: Icons.mail_outline,
                title: 'Contact',
                subtitle: 'Send feedback or report a bug',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ContactScreen(),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 12),
              
              MenuTile(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'Version 1.0.0',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
