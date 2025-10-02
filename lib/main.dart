import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:minimuse_frontend/providers/creator_provider.dart';
import 'package:minimuse_frontend/providers/subscription_provider.dart';
import 'package:minimuse_frontend/screens/splash_screen.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'supabase_config.dart';
import 'models/user.dart';
import 'models/track.dart';
import 'models/playlist.dart';
import 'providers/user_provider.dart';
import 'providers/audio_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await SupabaseConfig.initialize();
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(TrackAdapter());
  Hive.registerAdapter(PlaylistAdapter());
  await Hive.openBox<User>('userBox');
  await Hive.openBox<Playlist>('playlistBox');
  await Hive.openBox<Track>('historyBox');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => UserProvider()..loadUser()),
        ChangeNotifierProvider(create: (context) => AudioProvider()),
        ChangeNotifierProvider(create: (context) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (context) => CreatorProvider()),
      ],
      child: MaterialApp(
        title: 'MiniMuse',
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: kGreen,
          scaffoldBackgroundColor: kBlack,
          fontFamily: GoogleFonts.montserrat().fontFamily,
          colorScheme: const ColorScheme.dark(
            primary: kGreen,
            secondary: kWhite,
            surface: kDarkGrey,
            background: kBlack,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: kLightGrey,
            selectedItemColor: kWhite,
            unselectedItemColor: kGrey,
          ),
        ),
        home: const SplashScreen(), // Starting with the Splash Screen
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}