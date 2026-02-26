import 'package:clan_test/view/constants/bottom_nav_screen.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const BottomNavScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primary200,
      body: Center(
        child: Text(
          'Clan Deals',
          textAlign: TextAlign.center,
          style: GoogleFonts.permanentMarker(
            fontSize: 32.spMin,
            fontWeight: FontWeight.w700,
            color: white100,
            letterSpacing: 1.5.spMin,
          ),
        ),
      ),
    );
  }
}
