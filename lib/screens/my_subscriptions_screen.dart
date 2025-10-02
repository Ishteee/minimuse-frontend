import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/creator_provider.dart';
import '../providers/user_provider.dart';
import '../providers/subscription_provider.dart';
import '../theme/constants.dart';
import '../widgets/shimmer_widgets.dart';

class MySubscriptionsScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> creator) onCreatorSelected;
  const MySubscriptionsScreen({super.key, required this.onCreatorSelected});

  @override
  _MySubscriptionsScreenState createState() => _MySubscriptionsScreenState();
}

class _MySubscriptionsScreenState extends State<MySubscriptionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleRefresh();
    });
  }

  Future<void> _handleRefresh() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      await Provider.of<SubscriptionProvider>(context, listen: false).fetchSubscriptions(user.id);
      await Provider.of<CreatorProvider>(context, listen: false).fetchCreators(user.id);
    }
  }

  Future<void> _unsubscribe(int creatorId, String creatorName) async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kDarkGrey,
        title: Text(
          'Unfollow $creatorName?',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 20 * fontScale,
            color: kWhite,
          ),
        ),
        content: Text(
          'You will no longer see updates from this creator.',
          style: GoogleFonts.montserrat(
            fontSize: 16 * fontScale,
            color: kWhite,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'CANCEL',
              style: GoogleFonts.montserrat(
                fontSize: 14 * fontScale,
                color: kGrey,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * paddingScale,
                vertical: 8 * paddingScale,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'UNFOLLOW',
              style: GoogleFonts.montserrat(
                fontSize: 14 * fontScale,
                color: Colors.red.shade300,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * paddingScale,
                vertical: 8 * paddingScale,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final subProvider = Provider.of<SubscriptionProvider>(context, listen: false);
      final creatorProvider = Provider.of<CreatorProvider>(context, listen: false);

      subProvider.toggleSubscription(user.id, creatorId);
      creatorProvider.updateSubscriptionStatus(creatorId, false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unsubscribed successfully',
              style: GoogleFonts.montserrat(
                fontSize: 14 * fontScale,
                color: kWhite,
              ),
            ),
            backgroundColor: kGreen,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Consumer2<SubscriptionProvider, CreatorProvider>(
      builder: (context, subProvider, creatorProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Following',
              style: GoogleFonts.montserrat(
                fontSize: 24 * fontScale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: RefreshIndicator(
            onRefresh: _handleRefresh,
            color: kGreen,
            child: _buildBody(
              subProvider,
              creatorProvider,
              fontScale,
              paddingScale,
              isTablet,
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    SubscriptionProvider subProvider,
    CreatorProvider creatorProvider,
    double fontScale,
    double paddingScale,
    bool isTablet,
  ) {
    if (subProvider.isLoading && subProvider.subscriptions.isEmpty) {
      return ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: 8 * paddingScale,
          vertical: 8 * paddingScale,
        ),
        itemCount: 8,
        itemBuilder: (context, index) => const ShimmerListTile(),
      );
    }

    if (subProvider.error != null) {
      return Center(
        child: Text(
          subProvider.error!,
          style: GoogleFonts.montserrat(
            fontSize: 16 * fontScale,
            color: Colors.redAccent,
          ),
        ),
      );
    }

    if (subProvider.subscriptions.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24 * paddingScale),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_add_disabled_outlined,
                size: 80 * fontScale,
                color: kGrey,
              ),
              SizedBox(height: 24 * paddingScale),
              Text(
                'Artists you follow will appear here',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 20 * fontScale,
                  fontWeight: FontWeight.bold,
                  color: kWhite,
                ),
              ),
              SizedBox(height: 8 * paddingScale),
              Text(
                'Subscribe to your favorite creators from the home feed or search.',
                textAlign: TextAlign.center,
                style: GoogleFonts.montserrat(
                  fontSize: 16 * fontScale,
                  color: kGrey,
                ),
              )
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8 * paddingScale),
      itemCount: subProvider.subscriptions.length,
      itemBuilder: (context, index) {
        final subscription = subProvider.subscriptions[index];
        final creatorData = creatorProvider.creators.firstWhere(
          (c) => c['creator_id'] == subscription['creator_id'],
          orElse: () => {},
        );
        final avatarUrl = creatorData['avatar_url'];

        return ListTile(
          onTap: () {
            if (creatorData.isNotEmpty) {
              widget.onCreatorSelected(creatorData);
            }
          },
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16 * paddingScale,
            vertical: 8 * paddingScale,
          ),
          leading: CircleAvatar(
            radius: isTablet ? 35 : 30 * fontScale,
            backgroundImage: avatarUrl != null ? CachedNetworkImageProvider(avatarUrl) : null,
            backgroundColor: kLightGrey,
            child: avatarUrl == null
                ? Icon(
                    Icons.person,
                    color: kGrey,
                    size: 24 * fontScale,
                  )
                : null,
          ),
          title: Text(
            subscription['name'],
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
              color: kWhite,
              fontSize: 16 * fontScale,
            ),
          ),
          subtitle: Text(
            'Creator',
            style: GoogleFonts.montserrat(
              color: kGrey,
              fontSize: 14 * fontScale,
            ),
          ),
          trailing: OutlinedButton(
            onPressed: () => _unsubscribe(subscription['creator_id'], subscription['name']),
            style: OutlinedButton.styleFrom(
              foregroundColor: kGrey,
              side: BorderSide(color: kGrey, width: 1.5 * fontScale),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20 * fontScale),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 12 * paddingScale,
                vertical: 6 * paddingScale,
              ),
            ),
            child: Text(
              'FOLLOWING',
              style: GoogleFonts.montserrat(
                fontSize: 12 * fontScale,
                color: kGrey,
              ),
            ),
          ),
        ).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms);
      },
    );
  }
}