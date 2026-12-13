import 'package:flutter/material.dart';

/// ---------------------------------------------------------------
///  THE KHABAR SABHA  –  App config
///  Yahan ki values badal kar app ko customise kar sakte hain.
/// ---------------------------------------------------------------
class AppConfig {
  static const String siteUrl = 'https://thekhabarsabha.com';
  static const String apiBase = '$siteUrl/wp-json/wp/v2';

  static const String appName = 'The Khabar Sabha';
  static const String tagline = 'खबरों से आगे, बदलाव की दिशा में';
  static const String slogan = 'हम किसी विचारधारा के नहीं, सही के पक्षधर हैं।';

  /// OneSignal App ID (free). Khali chhodenge to push notifications band rahenge.
  /// Build ke waqt GitHub secret ONESIGNAL_APP_ID se bhi aa sakta hai.
  static const String oneSignalAppId =
      String.fromEnvironment('ONESIGNAL_APP_ID', defaultValue: '');

  /// YouTube channel
  static const String youtubeHandle = '@thekhabarsabha';
  /// Channel ID (UC...) pata ho to yahan daal dein; warna app khud dhoondh lega.
  static const String youtubeChannelId =
      String.fromEnvironment('YOUTUBE_CHANNEL_ID', defaultValue: '');

  static const String privacyUrl = '$siteUrl/privacy-policy/';
  static const String aboutUrl = '$siteUrl/about-us/';
  static const String contactEmail = 'thekhabarsabha@gmail.com';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.thekhabarsabha.app';

  // Brand colours (logo se)
  static const Color navy = Color(0xFF0B1F4B);
  static const Color red = Color(0xFFD7261E);
  static const Color saffron = Color(0xFFFF9933);
  static const Color green = Color(0xFF138808);
}

/// Ek section (tab) – ek ya zyada category IDs
class Section {
  final String title;
  final List<int> categoryIds; // khali = sab taaza khabrein
  final IconData icon;
  const Section(this.title, this.categoryIds, this.icon);
}

class Sections {
  static const latest = Section('ताज़ा', [], Icons.bolt);
  static const national = Section('राष्ट्रीय', [72], Icons.flag);
  static const jobs = Section('नौकरी', [579, 580, 581, 578], Icons.work_outline);
  static const sports = Section('खेल', [94], Icons.sports_cricket);
  static const business = Section('व्यापार', [97], Icons.trending_up);
  static const entertainment = Section('मनोरंजन', [98], Icons.movie_outlined);
  static const science = Section('विज्ञान व तकनीक', [96], Icons.science_outlined);
  static const dharma = Section('धर्म', [95], Icons.self_improvement);

  /// Home screen ke tabs (राज्य tab alag se beech me add hota hai)
  static const homeTabs = <Section>[
    latest,
    national,
    jobs,
    sports,
    business,
    entertainment,
    science,
    dharma,
  ];

  static const jobsSub = <Section>[
    Section('सरकारी नौकरी', [579], Icons.account_balance),
    Section('प्राइवेट नौकरी', [580], Icons.business_center_outlined),
    Section('रिजल्ट व एडमिट कार्ड', [581], Icons.assignment_turned_in_outlined),
  ];

  /// राज्य (site ki state categories)
  static const states = <Section>[
    Section('मध्य प्रदेश', [73], Icons.location_on_outlined),
    Section('उत्तर प्रदेश', [74], Icons.location_on_outlined),
    Section('दिल्ली', [77], Icons.location_on_outlined),
    Section('महाराष्ट्र', [75], Icons.location_on_outlined),
    Section('बिहार', [99], Icons.location_on_outlined),
    Section('राजस्थान', [100], Icons.location_on_outlined),
    Section('गुजरात', [76], Icons.location_on_outlined),
    Section('छत्तीसगढ़', [103], Icons.location_on_outlined),
    Section('झारखंड', [104], Icons.location_on_outlined),
    Section('हरियाणा', [102], Icons.location_on_outlined),
    Section('पंजाब', [101], Icons.location_on_outlined),
    Section('उत्तराखंड', [105], Icons.location_on_outlined),
    Section('हिमाचल प्रदेश', [106], Icons.location_on_outlined),
    Section('जम्मू-कश्मीर', [115], Icons.location_on_outlined),
    Section('पश्चिम बंगाल', [107], Icons.location_on_outlined),
    Section('ओडिशा', [108], Icons.location_on_outlined),
    Section('कर्नाटक', [109], Icons.location_on_outlined),
    Section('तेलंगाना', [110], Icons.location_on_outlined),
    Section('आंध्र प्रदेश', [111], Icons.location_on_outlined),
    Section('तमिलनाडु', [112], Icons.location_on_outlined),
    Section('केरल', [113], Icons.location_on_outlined),
    Section('असम', [114], Icons.location_on_outlined),
    Section('पूर्वोत्तर', [116], Icons.location_on_outlined),
    Section('गोवा व केंद्र शासित प्रदेश', [117], Icons.location_on_outlined),
  ];
}
