import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/constants.dart';

class CreatorAvatar extends StatefulWidget {
  final Map<String, dynamic> creator;
  final VoidCallback onTap;

  const CreatorAvatar({
    super.key,
    required this.creator,
    required this.onTap,
  });

  @override
  State<CreatorAvatar> createState() => _CreatorAvatarState();
}

class _CreatorAvatarState extends State<CreatorAvatar> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          width: isTablet ? 200 * fontScale : 160 * fontScale,
          margin: EdgeInsets.only(
            right: 16 * paddingScale,
            bottom: 20 * paddingScale,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8 * fontScale),
                    child: CachedNetworkImage(
                      imageUrl: widget.creator['avatar_url'] ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: kLightGrey),
                      errorWidget: (context, url, error) => Container(
                        color: kLightGrey,
                        child: Center(
                          child: Icon(
                            Icons.music_note,
                            color: kGrey,
                            size: 50 * fontScale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12 * paddingScale),
              Text(
                widget.creator['name'],
                style: GoogleFonts.montserrat(
                  fontSize: 14 * fontScale,
                  fontWeight: FontWeight.w600,
                  color: kWhite,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}