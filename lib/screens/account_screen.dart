import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:minimuse_frontend/models/track.dart';
import 'package:provider/provider.dart';

import '../providers/audio_provider.dart';
import '../providers/user_provider.dart';
import '../theme/constants.dart';
import 'profile_selection_screen.dart';

class AccountScreen extends StatefulWidget {
  final VoidCallback onBack;

  const AccountScreen({super.key, required this.onBack});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late Color _avatarColor;

  @override
  void initState() {
    super.initState();
    _avatarColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
  }

  Future<void> _logout(BuildContext context) async {
    await Provider.of<AudioProvider>(context, listen: false).stopTrack();
    await Provider.of<UserProvider>(context, listen: false).logout();

    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const ProfileSelectionScreen()),
      (route) => false,
    );
  }

  Future<void> _clearHistory(BuildContext context) async {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kDarkGrey,
        title: Text(
          'Clear History?',
          style: GoogleFonts.montserrat(
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.bold,
            color: kWhite,
          ),
        ),
        content: Text(
          'This will permanently delete your listening history from this device.',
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
              'CLEAR',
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

    if (confirm == true && context.mounted) {
      await Hive.box<Track>('historyBox').clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Listening history cleared',
            style: GoogleFonts.montserrat(
              fontSize: 14 * fontScale,
              color: kWhite,
            ),
          ),
          backgroundColor: kGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 360;
    final paddingScale = screenWidth / 360;
    final isTablet = screenWidth >= 600;

    final user = Provider.of<UserProvider>(context).user;

    return Material(
      color: kBlack,
      child: Column(
        children: [
          AppBar(
            title: Text(
              'Account',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.bold,
                fontSize: 24 * fontScale,
              ),
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                size: 24 * fontScale,
              ),
              onPressed: widget.onBack,
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 32 * paddingScale),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 60 : 50 * fontScale,
                        backgroundColor: _avatarColor,
                        child: Text(
                          user?.name[0].toUpperCase() ?? 'U',
                          style: GoogleFonts.montserrat(
                            fontSize: 48 * fontScale,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 16 * paddingScale),
                      Text(
                        user?.name ?? 'User',
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          fontSize: 22 * fontScale,
                          color: kWhite,
                        ),
                      ),
                      SizedBox(height: 4 * paddingScale),
                      Text(
                        user?.role.toUpperCase() ?? 'LISTENER',
                        style: GoogleFonts.montserrat(
                          color: kGrey,
                          fontSize: 14 * fontScale,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_sweep_outlined,
                    color: kGrey,
                    size: 24 * fontScale,
                  ),
                  title: Text(
                    'Clear Listening History',
                    style: GoogleFonts.montserrat(
                      fontSize: 16 * fontScale,
                      color: kWhite,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16 * paddingScale,
                    vertical: 8 * paddingScale,
                  ),
                  onTap: () => _clearHistory(context),
                ),
                ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: kGrey,
                    size: 24 * fontScale,
                  ),
                  title: Text(
                    'About MiniMuse',
                    style: GoogleFonts.montserrat(
                      fontSize: 16 * fontScale,
                      color: kWhite,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16 * paddingScale,
                    vertical: 8 * paddingScale,
                  ),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'MiniMuse',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2025 MiniMuse',
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 16 * paddingScale),
                          child: Text(
                            'A mini music app built with Flutter & Node.js.',
                            style: GoogleFonts.montserrat(
                              fontSize: 14 * fontScale,
                              color: kWhite,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                Divider(
                  color: kLightGrey,
                  indent: 16 * paddingScale,
                  endIndent: 16 * paddingScale,
                ),
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: Colors.red.shade300,
                    size: 24 * fontScale,
                  ),
                  title: Text(
                    'Log Out',
                    style: GoogleFonts.montserrat(
                      fontSize: 16 * fontScale,
                      color: Colors.red.shade300,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16 * paddingScale,
                    vertical: 8 * paddingScale,
                  ),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}