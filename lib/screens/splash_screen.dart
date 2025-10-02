import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/user_provider.dart';
import 'creator_dashboard_screen.dart';
import 'listener_home_screen.dart';
import 'profile_selection_screen.dart';
import '../theme/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkUserAndNavigate();
  }

  Future<void> _checkUserAndNavigate() async {
    await Future.delayed(const Duration(seconds: 2));
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.loadUser();
    if (!mounted) return;
    Widget targetScreen;
    if (userProvider.user != null) {
      targetScreen = userProvider.user!.role == 'creator'
          ? const CreatorDashboardScreen()
          : const ListenerHomeScreen();
    } else {
      targetScreen = const ProfileSelectionScreen();
    }
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      backgroundColor: kBlack,
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_note,
              color: kGreen,
              size: isTablet ? 56 * fontScale : 48 * fontScale,
            ),
            SizedBox(width: 12 * paddingScale),
            Text(
              'MiniMuse',
              style: GoogleFonts.montserrat(
                fontSize: 40 * fontScale,
                fontWeight: FontWeight.bold,
                color: kWhite,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 800.ms).scale(
              begin: const Offset(0.8, 0.8),
              curve: Curves.easeOutBack,
            ),
      ),
    );
  }
}