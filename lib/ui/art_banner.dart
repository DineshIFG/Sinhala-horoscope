/// A soft picture at the top of a screen (today, Avurudu, baby nakath,
/// porondam). Pictures live under assets/art/. If a picture can't load the
/// banner simply takes no space, so the screen still works.
library;

import 'package:flutter/material.dart';

class AppArt {
  static const todayBanner = 'assets/art/today_banner.webp';
  static const avurudu = 'assets/art/avurudu.webp';
  static const baby = 'assets/art/baby.webp';
  static const porondam = 'assets/art/porondam.webp';
  static const palmReading = 'assets/art/palm_reading.webp';

  static const all = [todayBanner, avurudu, baby, porondam, palmReading];
}

class ArtBanner extends StatelessWidget {
  const ArtBanner(this.asset, {super.key, this.height = 130, this.alignment = Alignment.center, this.radius = 20});

  final String asset;
  final double height;
  final Alignment alignment;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        alignment: alignment,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}
