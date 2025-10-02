import 'package:flutter/material.dart';
import 'package:minimuse_frontend/providers/creator_provider.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:palette_generator_master/palette_generator_master.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/track.dart';
import '../providers/subscription_provider.dart';
import '../providers/user_provider.dart';
import '../providers/audio_provider.dart';

class CreatorDetailScreen extends StatefulWidget {
  final int creatorId;
  final String creatorName;
  final VoidCallback onBack;
  final List<Track> tracks;

  const CreatorDetailScreen({
    super.key,
    required this.creatorId,
    required this.creatorName,
    required this.tracks,
    required this.onBack,
  });

  @override
  _CreatorDetailScreenState createState() => _CreatorDetailScreenState();
}

class _CreatorDetailScreenState extends State<CreatorDetailScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Color _dominantColor = kDarkGrey;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animationController.forward();
    _updateDominantColor();
  }

  Future<void> _updateDominantColor() async {
    final creatorProvider = Provider.of<CreatorProvider>(context, listen: false);
    final creatorData = creatorProvider.creators.firstWhere(
      (c) => c['creator_id'] == widget.creatorId,
      orElse: () => {},
    );
    final imageUrl = creatorData['avatar_url'] ??
        'https://placehold.co/400x400/1DB954/FFFFFF/png?text=${widget.creatorName[0]}';

    final provider = CachedNetworkImageProvider(imageUrl);
    final palette = await PaletteGeneratorMaster.fromImageProvider(provider);
    if (palette.dominantColor != null && mounted) {
      setState(() {
        _dominantColor = palette.dominantColor!.color;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _toggleSubscription() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    final subProvider = Provider.of<SubscriptionProvider>(context, listen: false);
    final creatorProvider = Provider.of<CreatorProvider>(context, listen: false);
    
    final isCurrentlySubscribed = subProvider.isSubscribed(widget.creatorId);

    await subProvider.toggleSubscription(user.id, widget.creatorId);
    creatorProvider.updateSubscriptionStatus(widget.creatorId, !isCurrentlySubscribed);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCurrentlySubscribed ? 'Unsubscribed' : 'Subscribed',
            style: GoogleFonts.montserrat(
              fontSize: 14 * (MediaQuery.of(context).size.width / 360),
              color: kWhite,
            ),
          ),
          backgroundColor: kGreen,
        ),
      );
    }
  }

  void _playTrack(Track track, {bool shuffle = false}) {
    List<Track> queue = List.from(widget.tracks);
    if (shuffle) {
      queue.shuffle();
    }
    int startIndex = shuffle ? 0 : queue.indexWhere((t) => t.id == track.id);
    
    Provider.of<AudioProvider>(context, listen: false).playPlaylist(
      queue,
      startIndex,
      widget.creatorName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Material(
      child: Consumer2<SubscriptionProvider, CreatorProvider>(
        builder: (context, subProvider, creatorProvider, child) {
          final isSubscribed = subProvider.isSubscribed(widget.creatorId);
          final creatorData = creatorProvider.creators.firstWhere(
            (c) => c['creator_id'] == widget.creatorId,
            orElse: () => {},
          );
          final avatarUrl = creatorData['avatar_url'] ??
              'https://placehold.co/400x400/1DB954/FFFFFF/png?text=${widget.creatorName[0]}';
          final subscriberCount = creatorData['subscriber_count'];

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_dominantColor.withOpacity(0.6), kBlack],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.4],
              ),
            ),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: isTablet ? 450 : 350 * fontScale,
                  pinned: true,
                  stretch: true,
                  backgroundColor: _dominantColor,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      size: 24 * fontScale,
                    ),
                    onPressed: widget.onBack,
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, kBlack.withOpacity(0.8)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.5, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 20 * paddingScale,
                          left: 16 * paddingScale,
                          right: 16 * paddingScale,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.creatorName,
                                style: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 34 * fontScale,
                                  color: kWhite,
                                  shadows: [Shadow(blurRadius: 10 * fontScale, color: Colors.black)],
                                ),
                              ),
                              SizedBox(height: 8 * paddingScale),
                              Text(
                                '$subscriberCount ${subscriberCount == 1 ? "subscriber" : "subscribers"}',
                                style: GoogleFonts.montserrat(
                                  color: kGrey,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16 * fontScale,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16 * paddingScale,
                      vertical: 24 * paddingScale,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _toggleSubscription,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24 * paddingScale,
                              vertical: 10 * paddingScale,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(30 * fontScale),
                              border: Border.all(
                                color: isSubscribed ? kGreen : kGrey,
                                width: 1 * fontScale,
                              ),
                            ),
                            child: Text(
                              isSubscribed ? 'SUBSCRIBED' : 'SUBSCRIBE',
                              style: GoogleFonts.montserrat(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.bold,
                                color: isSubscribed ? kGreen : kWhite,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _playTrack(widget.tracks.first, shuffle: true),
                          child: CircleAvatar(
                            radius: isTablet ? 32 : 28 * fontScale,
                            backgroundColor: kGreen,
                            child: Icon(
                              Icons.shuffle,
                              color: kBlack,
                              size: 28 * fontScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16 * paddingScale,
                      vertical: 8 * paddingScale,
                    ),
                    child: Text(
                      'Popular',
                      style: GoogleFonts.montserrat(
                        fontSize: 20 * fontScale,
                        fontWeight: FontWeight.bold,
                        color: kWhite,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final track = widget.tracks[index];
                      return ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16 * paddingScale,
                          vertical: 4 * paddingScale,
                        ),
                        leading: SizedBox(
                          width: 30 * fontScale,
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: GoogleFonts.montserrat(
                                fontSize: 16 * fontScale,
                                color: kGrey,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          track.title,
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.w600,
                            fontSize: 16 * fontScale,
                            color: kWhite,
                          ),
                        ),
                        onTap: () => _playTrack(track),
                      );
                    },
                    childCount: widget.tracks.length > 5 ? 5 : widget.tracks.length,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}