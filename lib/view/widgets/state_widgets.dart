import 'package:clan_test/gen/assets.gen.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:clan_test/view/constants/theme_colors.dart';
import 'package:clan_test/view/constants/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Reusable empty state: icon/illustration, title, optional action button.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.title,
    this.buttonLabel,
    this.onAction,
    this.useEmptyIllustration = true,
  });

  final String title;
  final String? buttonLabel;
  final VoidCallback? onAction;
  final bool useEmptyIllustration;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.themeColors;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (useEmptyIllustration)
            Assets.images.emptyState.image(
              width: 200.spMin,
              height: 200.spMin,
            ),
          if (useEmptyIllustration) SizedBox(height: 32.spMin),
          reusableText(
            title,
            20.spMin,
            FontWeight.bold,
            themeColors.primaryTextColor,
            -0.41,
            TextAlign.center,
          ),
          if (buttonLabel != null && onAction != null) ...[
            SizedBox(height: 32.spMin),
            GestureDetector(
              onTap: onAction,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 32.spMin,
                  vertical: 16.spMin,
                ),
                decoration: BoxDecoration(
                  color: primary200,
                  borderRadius: BorderRadius.circular(100.spMin),
                ),
                child: reusableText(
                  buttonLabel!,
                  16.spMin,
                  FontWeight.bold,
                  themeColors.backgroundColor,
                  -0.41,
                  TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// No network state: message and retry button.
class NoNetworkWidget extends StatelessWidget {
  const NoNetworkWidget({
    super.key,
    this.message = 'No internet connection. Please check your network and try again.',
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.themeColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.spMin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 64.spMin,
              color: themeColors.secondaryTextColor,
            ),
            SizedBox(height: 24.spMin),
            reusableText(
              'You\'re offline',
              20.spMin,
              FontWeight.bold,
              themeColors.primaryTextColor,
              -0.41,
              TextAlign.center,
            ),
            SizedBox(height: 12.spMin),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.spMin,
                color: themeColors.secondaryTextColor,
              ),
            ),
            SizedBox(height: 32.spMin),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 32.spMin,
                  vertical: 16.spMin,
                ),
                decoration: BoxDecoration(
                  color: primary200,
                  borderRadius: BorderRadius.circular(100.spMin),
                ),
                child: reusableText(
                  'Retry',
                  16.spMin,
                  FontWeight.bold,
                  themeColors.backgroundColor,
                  -0.41,
                  TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Generic error state with optional message and retry.
class ErrorWithRetryWidget extends StatelessWidget {
  const ErrorWithRetryWidget({
    super.key,
    this.title = 'Something went wrong',
    this.message = 'We couldn\'t load this. Please try again.',
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.themeColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.spMin),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64.spMin,
              color: themeColors.secondaryTextColor,
            ),
            SizedBox(height: 24.spMin),
            reusableText(
              title,
              20.spMin,
              FontWeight.bold,
              themeColors.primaryTextColor,
              -0.41,
              TextAlign.center,
            ),
            SizedBox(height: 12.spMin),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.spMin,
                color: themeColors.secondaryTextColor,
              ),
            ),
            SizedBox(height: 32.spMin),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 32.spMin,
                  vertical: 16.spMin,
                ),
                decoration: BoxDecoration(
                  color: primary200,
                  borderRadius: BorderRadius.circular(100.spMin),
                ),
                child: reusableText(
                  'Retry',
                  16.spMin,
                  FontWeight.bold,
                  themeColors.backgroundColor,
                  -0.41,
                  TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small banner for "You're offline" at top of screen (e.g. cart/favourites).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColors = context.themeColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 10.spMin, horizontal: 16.spMin),
      color: themeColors.secondaryTextColor.withOpacity(0.2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded, size: 18.spMin, color: themeColors.primaryTextColor),
          SizedBox(width: 8.spMin),
          Text(
            'You\'re offline. Data is loaded from your device.',
            style: TextStyle(
              fontSize: 12.spMin,
              color: themeColors.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
