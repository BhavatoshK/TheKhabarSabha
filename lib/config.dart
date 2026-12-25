import 'package:flutter/material.dart';

/// ---------------------------------------------------------------
///  THE KHABAR SABHA  –  App config
/// ---------------------------------------------------------------
class AppConfig {
  static const String siteUrl = 'https://thekhabarsabha.com';
  static const String apiBase = '$siteUrl/wp-json/wp/v2';

  static const String appName = 'The Khabar Sabha';
  static const String tagline = 'खबरों से आगे, बदलाव की दिशा में';
  static const String slogan = 'हम किसी विचारधारा के नहीं, सही के पक्षधर हैं।';

  /// Cache version – isse badalne par purana offline cache saaf ho jaata hai
  static const int cacheVersion = 4;

  /// YouTube channel
  static const String youtubeHandle = '@thekhabarsabha';
  static const String youtubeChannelId =
      String.fromEnvironment('YOUTUBE_CHANNEL_ID', defaultValue: '');

  static const String privacySlug = 'privacy-policy';
  static const String aboutSlug = 'about-us';
  static const String contactSlug = 'contact-us';
  static const String contactEmail = 'thekhabarsabha@gmail.com';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.thekhabarsabha.app';

  /// Breaking news notification: in categories ki nayi khabar par alert
  static const List<String> breakingSlugs = ['national-news', 'vishesh-padtal'];

  /// Raat ka shaant samay – is beech koi notification nahi (IST ghante)
  static const int quietFrom = 23;
  static const int quietTo = 6;

  // Brand colours (logo se)
  static const Color navy = Color(0xFF0B1F4B);
  static const Color red = Color(0xFFD7261E);
  static const Color redOnDark = Color(0xFFFF5A4E);
  static const Color saffron = Color(0xFFFF9933);
  static const Color green = Color(0xFF138808);
}

/// Ek section (tab) – website ki category slugs.
/// Category ki sub-categories apne aap shaamil ho jaati hain.
class Section {
  final String title;
  final List<String> slugs; // khali = sab taaza khabrein
  final IconData icon;
  const Section(this.title, this.slugs, this.icon);

  bool get isLatest => slugs.isEmpty;
}

class Sections {
  static const latest = Section('ताज़ा', [], Icons.bolt);
  static const national = Section('राष्ट्रीय', ['national-news'], Icons.flag);
  static const jobs = Section('नौकरी', ['jobs'], Icons.work_outline);
  static const investigation =
      Section('विशेष पड़ताल', ['vishesh-padtal'], Icons.manage_search);
  static const sports = Section('खेल', ['sports'], Icons.sports_cricket);
  static const business = Section('व्यापार', ['business'], Icons.trending_up);
  static const entertainment =
      Section('मनोरंजन', ['entertainment'], Icons.movie_outlined);
  static const science =
      Section('विज्ञान व तकनीक', ['science-tech'], Icons.science_outlined);
  static const dharma = Section('धर्म', ['dharma'], Icons.self_improvement);
  static const sahitya = Section('साहित्य', ['sahitya'], Icons.auto_stories);

  /// Home ke tabs ka kram (website ke main menu jaisa). Inke alawa site par
  /// jo bhi nayi top-level category (pillar) banegi, wo inke baad apne aap
  /// tab ban jaayegi.
  static const preferredOrder = <String>[
    'national-news',
    'bazaar-sabha',
    'jobs',
    'vishesh-padtal',
    'sports',
    'entertainment',
    'science-tech',
    'dharma',
    'sahitya',
    'uttaradhikari',
  ];

  /// Ye categories home tab nahi banengi (website menu me bhi nahi hain)
  static const hiddenSlugs = <String>{'uncategorized', 'business'};

  /// Purana fixed list (sirf offline/fallback ke liye)
  static const homeTabs = <Section>[
    latest,
    national,
    jobs,
    investigation,
    sports,
    business,
    entertainment,
    science,
    dharma,
    sahitya,
  ];

  static const jobsSub = <Section>[
    Section('सरकारी नौकरी', ['sarkari-naukri'], Icons.account_balance),
    Section('प्राइवेट नौकरी', ['private-jobs'], Icons.business_center_outlined),
    Section('रिजल्ट व एडमिट कार्ड', ['result-admit-card'],
        Icons.assignment_turned_in_outlined),
  ];

  /// राज्य (site ki state categories)
  static const states = <Section>[
    Section('मध्य प्रदेश', ['madhya-pradesh'], Icons.location_on_outlined),
    Section('उत्तर प्रदेश', ['uttar-pradesh'], Icons.location_on_outlined),
    Section('दिल्ली', ['delhi'], Icons.location_on_outlined),
    Section('महाराष्ट्र', ['maharashtra'], Icons.location_on_outlined),
    Section('बिहार', ['bihar'], Icons.location_on_outlined),
    Section('राजस्थान', ['rajasthan'], Icons.location_on_outlined),
    Section('गुजरात', ['gujarat'], Icons.location_on_outlined),
    Section('छत्तीसगढ़', ['chhattisgarh'], Icons.location_on_outlined),
    Section('झारखंड', ['jharkhand'], Icons.location_on_outlined),
    Section('हरियाणा', ['haryana'], Icons.location_on_outlined),
    Section('पंजाब', ['punjab'], Icons.location_on_outlined),
    Section('उत्तराखंड', ['uttarakhand'], Icons.location_on_outlined),
    Section('हिमाचल प्रदेश', ['himachal-pradesh'], Icons.location_on_outlined),
    Section('जम्मू-कश्मीर', ['jammu-kashmir'], Icons.location_on_outlined),
    Section('पश्चिम बंगाल', ['west-bengal'], Icons.location_on_outlined),
    Section('ओडिशा', ['odisha'], Icons.location_on_outlined),
    Section('कर्नाटक', ['karnataka'], Icons.location_on_outlined),
    Section('तेलंगाना', ['telangana'], Icons.location_on_outlined),
    Section('आंध्र प्रदेश', ['andhra-pradesh'], Icons.location_on_outlined),
    Section('तमिलनाडु', ['tamil-nadu'], Icons.location_on_outlined),
    Section('केरल', ['kerala'], Icons.location_on_outlined),
    Section('असम', ['assam'], Icons.location_on_outlined),
    Section('पूर्वोत्तर', ['northeast'], Icons.location_on_outlined),
    Section('गोवा व केंद्र शासित प्रदेश', ['goa-uts'], Icons.location_on_outlined),
  ];
}
