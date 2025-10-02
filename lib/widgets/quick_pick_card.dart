import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/constants.dart';

class QuickPickCard extends StatefulWidget {
  final String imageUrl;
  final String title;
  final VoidCallback onTap;

  const QuickPickCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.onTap,
  });

  @override
  State<QuickPickCard> createState() => _QuickPickCardState();
}

class _QuickPickCardState extends State<QuickPickCard> {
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
          child: Card(
            color: kLightGrey,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6 * fontScale),
            ),
            child: Row(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: CachedNetworkImage(
                    imageUrl: widget.imageUrl,
                    fit: BoxFit.cover,
                    width: isTablet ? 80 * fontScale : 60 * fontScale,
                    height: isTablet ? 80 * fontScale : 60 * fontScale,
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        Icons.music_note,
                        color: kGrey,
                        size: 30 * fontScale,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12 * paddingScale),
                Expanded(
                  child: Text(
                    widget.title,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * fontScale,
                      color: kWhite,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}