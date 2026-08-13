import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localeProvider = StateProvider<Locale>((ref) {
  // Defaults to English
  return const Locale('en');
});

final localizationsProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return AppLocalizations(locale);
});

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'welcome_title': 'Welcome to COZY',
      'welcome_subtitle': 'Manage your restaurant operations, orders, and menu items seamlessly in one premium interface.',
      'login_title': 'Welcome Back',
      'login_subtitle': 'Enter your registered phone number to access your account.',
      'phone_label': 'Phone Number',
      'phone_hint': 'Enter 10-digit number',
      'send_otp': 'Send OTP',
      'otp_title': 'OTP Verification',
      'otp_subtitle': 'Enter the 4-digit code sent to your phone number.',
      'verify_proceed': 'Verify & Proceed',
      'resend_otp': 'Resend OTP',
      'loading_setup': 'Setting up your workspace...',
      'loading_wait': 'Please wait...',
      'error_title': 'Oops! Something went wrong',
      'try_again': 'Try Again',
      'empty_title': 'No data found',
      'empty_desc': 'There is nothing to display here yet.',
      'camera_permission': 'Camera access is required for uploading documents.',
      'location_permission': 'Location access is required for registering your store.',
    },
    'hi': {
      'welcome_title': 'कोज़ी में आपका स्वागत है',
      'welcome_subtitle': 'एक ही प्रीमियम इंटरफ़ेस में अपने रेस्टोरेंट के संचालन, ऑर्डर और मेनू आइटम्स को आसानी से प्रबंधित करें।',
      'login_title': 'आपका स्वागत है',
      'login_subtitle': 'अपने खाते तक पहुँचने के लिए अपना पंजीकृत फ़ोन नंबर दर्ज करें।',
      'phone_label': 'फ़ोन नंबर',
      'phone_hint': '10-अंकीय नंबर दर्ज करें',
      'send_otp': 'ओटीपी भेजें',
      'otp_title': 'ओटीपी सत्यापन',
      'otp_subtitle': 'आपके फ़ोन नंबर पर भेजा गया 4-अंकीय कोड दर्ज करें।',
      'verify_proceed': 'सत्यापित करें और आगे बढ़ें',
      'resend_otp': 'ओटीपी पुनः भेजें',
      'loading_setup': 'आपका कार्यक्षेत्र तैयार किया जा रहा है...',
      'loading_wait': 'कृपया प्रतीक्षा करें...',
      'error_title': 'ओह! कुछ गलत हो गया',
      'try_again': 'पुनः प्रयास करें',
      'empty_title': 'कोई डेटा नहीं मिला',
      'empty_desc': 'यहाँ अभी प्रदर्शित करने के लिए कुछ नहीं है।',
      'camera_permission': 'दस्तावेज़ अपलोड करने के लिए कैमरा एक्सेस आवश्यक है।',
      'location_permission': 'अपनी दुकान पंजीकृत करने के लिए स्थान पहुंच आवश्यक है।',
    }
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}
