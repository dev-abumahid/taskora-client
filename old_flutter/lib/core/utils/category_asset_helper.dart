import 'package:flutter/material.dart';

class CategoryAssetHelper {
  CategoryAssetHelper._();

  /// Returns a high-quality web banner image URL (Unsplash) matching the category name.
  static String getWebBanner(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('clean')) {
      return 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80';
    } else if (lower.contains('handyman') || lower.contains('repair')) {
      return 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800&q=80';
    } else if (lower.contains('mov') || lower.contains('transport') || lower.contains('remov')) {
      return 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=800&q=80';
    } else if (lower.contains('garden') || lower.contains('mow') || lower.contains('lawn')) {
      return 'https://images.unsplash.com/photo-1558904541-efa8c4a08931?w=800&q=80';
    } else if (lower.contains('plumb')) {
      return 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=800&q=80';
    } else if (lower.contains('gas')) {
      return 'https://images.unsplash.com/photo-1542013936693-884638332954?w=800&q=80';
    } else if (lower.contains('paint')) {
      return 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=800&q=80';
    } else if (lower.contains('pest')) {
      return 'https://images.unsplash.com/photo-1587582423116-ec07293f0395?w=800&q=80';
    } else if (lower.contains('account') || lower.contains('tax') || lower.contains('finance')) {
      return 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=800&q=80';
    } else if (lower.contains('air') || lower.contains('refriger')) {
      return 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=800&q=80';
    } else if (lower.contains('barber') || lower.contains('hair')) {
      return 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=800&q=80';
    } else if (lower.contains('beauty') || lower.contains('spa')) {
      return 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800&q=80';
    } else if (lower.contains('brick') || lower.contains('mason')) {
      return 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=800&q=80';
    } else if (lower.contains('build') || lower.contains('renov')) {
      return 'https://images.unsplash.com/photo-1503387762-592deb58ef4e?w=800&q=80';
    } else if (lower.contains('carpen')) {
      return 'https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=800&q=80';
    } else if (lower.contains('car') && lower.contains('wash')) {
      return 'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?w=800&q=80';
    } else if (lower.contains('electr')) {
      return 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=800&q=80';
    } else if (lower.contains('event') || lower.contains('wedding')) {
      return 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=800&q=80';
    } else if (lower.contains('fenc')) {
      return 'https://images.unsplash.com/photo-1587582423116-ec07293f0395?w=800&q=80';
    } else if (lower.contains('florist') || lower.contains('flower')) {
      return 'https://images.unsplash.com/photo-1561181286-d3fee7d55364?w=800&q=80';
    } else if (lower.contains('glazier') || lower.contains('glass')) {
      return 'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=800&q=80';
    } else if (lower.contains('graphic') || lower.contains('design')) {
      return 'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=800&q=80';
    } else if (lower.contains('locksmith') || lower.contains('lock')) {
      return 'https://images.unsplash.com/photo-1584445584400-8b43eb7591e1?w=800&q=80';
    } else if (lower.contains('market') || lower.contains('consult')) {
      return 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=800&q=80';
    } else if (lower.contains('network') || lower.contains('it') || lower.contains('data')) {
      return 'https://images.unsplash.com/photo-1544197150-b99a580bb7a8?w=800&q=80';
    } else if (lower.contains('driv')) {
      return 'https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=800&q=80';
    } else if (lower.contains('secur') || lower.contains('camera')) {
      return 'https://images.unsplash.com/photo-1557597774-9d273605dfa9?w=800&q=80';
    } else if (lower.contains('solar')) {
      return 'https://images.unsplash.com/photo-1509391365360-2e959784a276?w=800&q=80';
    } else if (lower.contains('roof')) {
      return 'https://images.unsplash.com/photo-1632759145351-1d592919f522?w=800&q=80';
    }
    return 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80';
  }

  /// Returns a native Material icon matching the category name so release web builds never miss glyphs.
  static IconData getWebIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('clean')) {
      return Icons.cleaning_services_rounded;
    } else if (lower.contains('handyman') || lower.contains('repair')) {
      return Icons.handyman_rounded;
    } else if (lower.contains('mov') || lower.contains('transport') || lower.contains('remov')) {
      return Icons.local_shipping_rounded;
    } else if (lower.contains('garden') || lower.contains('mow') || lower.contains('lawn')) {
      return Icons.yard_rounded;
    } else if (lower.contains('plumb')) {
      return Icons.plumbing_rounded;
    } else if (lower.contains('gas')) {
      return Icons.local_fire_department_rounded;
    } else if (lower.contains('paint')) {
      return Icons.format_paint_rounded;
    } else if (lower.contains('pest')) {
      return Icons.pest_control_rounded;
    } else if (lower.contains('account') || lower.contains('tax') || lower.contains('finance')) {
      return Icons.calculate_rounded;
    } else if (lower.contains('air') || lower.contains('refriger')) {
      return Icons.ac_unit_rounded;
    } else if (lower.contains('barber') || lower.contains('hair')) {
      return Icons.content_cut_rounded;
    } else if (lower.contains('beauty') || lower.contains('spa')) {
      return Icons.spa_rounded;
    } else if (lower.contains('brick') || lower.contains('mason')) {
      return Icons.foundation_rounded;
    } else if (lower.contains('build') || lower.contains('renov')) {
      return Icons.apartment_rounded;
    } else if (lower.contains('carpen')) {
      return Icons.carpenter_rounded;
    } else if (lower.contains('car') && lower.contains('wash')) {
      return Icons.local_car_wash_rounded;
    } else if (lower.contains('electr')) {
      return Icons.bolt_rounded;
    } else if (lower.contains('event') || lower.contains('wedding')) {
      return Icons.celebration_rounded;
    } else if (lower.contains('fenc')) {
      return Icons.fence_rounded;
    } else if (lower.contains('florist') || lower.contains('flower')) {
      return Icons.local_florist_rounded;
    } else if (lower.contains('glazier') || lower.contains('glass')) {
      return Icons.window_rounded;
    } else if (lower.contains('graphic') || lower.contains('design')) {
      return Icons.palette_rounded;
    } else if (lower.contains('locksmith') || lower.contains('lock')) {
      return Icons.vpn_key_rounded;
    } else if (lower.contains('market') || lower.contains('consult')) {
      return Icons.trending_up_rounded;
    } else if (lower.contains('network') || lower.contains('it') || lower.contains('data')) {
      return Icons.lan_rounded;
    } else if (lower.contains('driv')) {
      return Icons.directions_car_rounded;
    } else if (lower.contains('secur') || lower.contains('camera')) {
      return Icons.videocam_rounded;
    } else if (lower.contains('solar')) {
      return Icons.solar_power_rounded;
    } else if (lower.contains('roof')) {
      return Icons.roofing_rounded;
    }
    return Icons.category_rounded;
  }
}
