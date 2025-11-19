import 'package:flutter/material.dart';

class ImageUtils {
  static const String logo = 'assets/images/logo.jpg';
  static const String solarimg = 'assets/images/solarimg.png';
  static const String gbi = 'assets/images/gbi.png';
  static const String offgridsolar = 'assets/images/Offgridsolar.png';
  static const String hybrid = 'assets/images/hybrid.png';

  static String getSystemTypeImage(String systemType) {
    switch (systemType) {
      case 'On-Grid':
        return solarimg;
      case 'Off-Grid':
        return offgridsolar;
      case 'Hybrid':
        return hybrid;
      default:
        return solarimg;
    }
  }
}
