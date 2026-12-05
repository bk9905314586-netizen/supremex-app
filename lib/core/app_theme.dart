import 'package:flutter/material.dart';
import 'app_colors.dart';

void showAppToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      bottom: 78,
      left: 24,
      right: 24,
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF262626),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 2200), () {
    if (entry.mounted) entry.remove();
  });
}

class SupremeLoaderOverlay extends StatefulWidget {
  final String? logoUrl;
  const SupremeLoaderOverlay({super.key, this.logoUrl});

  @override
  State<SupremeLoaderOverlay> createState() => _SupremeLoaderOverlayState();
}

class _SupremeLoaderOverlayState extends State<SupremeLoaderOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.45),
      child: Center(
        child: RotationTransition(
          turns: _ctrl,
          child: Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kHeaderPurple,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [BoxShadow(color: kAccentPurple.withOpacity(0.6), blurRadius: 14)],
            ),
            child: ClipOval(
              child: (widget.logoUrl != null && widget.logoUrl!.isNotEmpty)
                  ? Image.network(widget.logoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Image.asset(kDefaultLogoAsset, fit: BoxFit.cover))
                  : Image.asset(kDefaultLogoAsset, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}

class GoldCoinIcon extends StatelessWidget {
  final double size;
  const GoldCoinIcon({super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Center(child: Icon(Icons.bolt_rounded, size: size * 0.78, color: const Color(0xFFFFF8E1))),
    );
  }
}

Widget safeNetworkImage(
  String? url, {
  String fallbackAsset = kDefaultLogoAsset,
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
}) {
  if (url == null || url.trim().isEmpty) {
    return Image.asset(fallbackAsset, fit: fit, width: width, height: height);
  }
  return Image.network(
    url.trim(),
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (_, __, ___) => Image.asset(fallbackAsset, fit: fit, width: width, height: height),
  );
}
