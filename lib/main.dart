import 'package:clan_test/controller/cart_controller.dart';
import 'package:clan_test/controller/cart_tab_navigator.dart';
import 'package:clan_test/controller/connectivity_controller.dart';
import 'package:clan_test/controller/favorites_controller.dart';
import 'package:clan_test/controller/home_products_controller.dart';
import 'package:clan_test/controller/theme_controller.dart';
import 'package:clan_test/services/auth_service.dart';
import 'package:clan_test/services/cart_service.dart';
import 'package:clan_test/services/connectivity_service.dart';
import 'package:clan_test/services/favorites_service.dart';
import 'package:clan_test/utils/logger.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:clan_test/view/screens/authentication/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLogger.initialize();
  await ScreenUtil.ensureScreenSize();
  try {
    await GoogleFonts.pendingFonts([GoogleFonts.permanentMarker()]);
  } catch (_) {}
  final connectivityService = ConnectivityService();
  await connectivityService.initialize();
  bool isDarkMode = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('is_dark_mode') ?? false;
  } catch (e) {
    AppLogger.error('Error loading theme preference', e);
    isDarkMode = false;
  }
  runApp(
    MyApp(initialTheme: isDarkMode, connectivityService: connectivityService),
  );
}

class MyApp extends StatelessWidget {
  final bool initialTheme;
  final ConnectivityService connectivityService;

  const MyApp({
    super.key,
    this.initialTheme = false,
    required this.connectivityService,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true, // Enable split screen support
      builder: (context, child) {
        final authService = AuthService();
        final cartService = CartService();
        final favoritesService = FavoritesService();

        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ThemeController(initialTheme: initialTheme),
            ),
            ChangeNotifierProvider(
              create: (_) => ConnectivityController(
                connectivityService: connectivityService,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) {
                final controller = CartController(
                  cartService: cartService,
                  authService: authService,
                );
                controller.loadCart();
                controller.startListening();
                return controller;
              },
            ),
            ChangeNotifierProvider(
              create: (_) {
                final controller = FavoritesController(
                  favoritesService: favoritesService,
                  authService: authService,
                );
                controller.loadFavorites();
                controller.startListening();
                return controller;
              },
            ),
            ChangeNotifierProvider(
              create: (_) => HomeProductsController(
                connectivityService: connectivityService,
              ),
            ),
            ChangeNotifierProvider(create: (_) => CartTabNavigator()),
          ],
          child: Consumer<ThemeController>(
            builder: (context, themeController, child) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  useMaterial3: true,
                  brightness: Brightness.light,
                  scaffoldBackgroundColor: white100,
                  textTheme: GoogleFonts.interTextTheme(),
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
                darkTheme: ThemeData(
                  useMaterial3: true,
                  brightness: Brightness.dark,
                  scaffoldBackgroundColor: bgDark1,
                  textTheme: GoogleFonts.interTextTheme(
                    ThemeData.dark().textTheme,
                  ),
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
                themeMode: themeController.isDarkMode
                    ? ThemeMode.dark
                    : ThemeMode.light,
                home: const SplashScreen(),
              );
            },
          ),
        );
      },
    );
  }
}
