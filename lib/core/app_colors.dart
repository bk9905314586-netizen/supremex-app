import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFF000000);      // Pure Black Screen BG
  static const Color appBarBg = Color(0xFF1A0536);        // Top Header Dark Purple
  static const Color cardDark = Color(0xFF1F0942);        // Cards, Inputs, List Tiles
  static const Color cardBorder = Color(0xFF3B1578);      // Subtle Purple Border
  static const Color primaryPurple = Color(0xFF7B2CBF);   // Main Buttons (CONTINUE, SIGNUP, JOIN)
  static const Color brightPurple = Color(0xFF8A2BE2);    // Highlight Icons / Active Pill
  static const Color accentOrange = Color(0xFFFF7A00);    // Tabs Indicator / Badges / Radio
  static const Color bannerOrange = Color(0xFFD96B00);    // "JOIN FAST" Banner
  static const Color fairPlayBlue = Color(0xFF0055FF);    // "FairPlay : ON" Badge
  static const Color kycGreen = Color(0xFF28A745);        // "Kyc Verified" Text
  static const Color whatsappGreen = Color(0xFF1E9E54);   // Share on WhatsApp Button
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGrey = Color(0xFFB3A6C9);
}

/// Safe Network Image with Automatic Local Asset Fallback
Widget safeNetworkImage(
  String? url, {
  String fallbackAsset = 'assets/images/default_logo.png',
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  if (url == null || url.trim().isEmpty || !url.startsWith('http')) {
    return Image.asset(fallbackAsset, width: width, height: height, fit: fit);
  }
  return Image.network(
    url,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stackTrace) {
      return Image.asset(fallbackAsset, width: width, height: height, fit: fit);
    },
  );
}
