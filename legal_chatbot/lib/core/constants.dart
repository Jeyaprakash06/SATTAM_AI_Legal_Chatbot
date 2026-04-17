

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ApiConstants {

  static const String baseUrl = 'IP_ADDRESS:PORT_ADDRESS';


  static const String askQuestion    = '/chat/ask';
  static const String uploadDocument = '/documents/upload';

  static String getHistory(String sessionId)  => '/chat/history/$sessionId';
  static String exportChat(String sessionId)  => '/chat/export/$sessionId';
  static String getSessions(String userId)    => '/chat/sessions/$userId';
}





class AppLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String flag;

  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
  });
}

const List<AppLanguage> kSupportedLanguages = [
  AppLanguage(code: 'en', name: 'English',   nativeName: 'English',  flag: 'ðŸ‡¬ðŸ‡§'),
  AppLanguage(code: 'ta', name: 'Tamil',     nativeName: 'à®¤à®®à®¿à®´à¯',    flag: 'ðŸ‡®ðŸ‡³'),
  AppLanguage(code: 'hi', name: 'Hindi',     nativeName: 'à¤¹à¤¿à¤‚à¤¦à¥€',     flag: 'ðŸ‡®ðŸ‡³'),
  AppLanguage(code: 'te', name: 'Telugu',    nativeName: 'à°¤à±†à°²à±à°—à±',   flag: 'ðŸ‡®ðŸ‡³'),
  AppLanguage(code: 'ml', name: 'Malayalam', nativeName: 'à´®à´²à´¯à´¾à´³à´‚',   flag: 'ðŸ‡®ðŸ‡³'),
  AppLanguage(code: 'kn', name: 'Kannada',   nativeName: 'à²•à²¨à³à²¨à²¡',    flag: 'ðŸ‡®ðŸ‡³'),
];





class AppTheme {
  static const Color primary      = Color(0xFF1A3C5E);
  static const Color primaryLight = Color(0xFF2C5F8A);
  static const Color accent       = Color(0xFF007AFF);
  static const Color accentLight  = Color(0xFF66B2FF);
  static const Color background   = Color(0xFFF5F7FA);
  static const Color surface      = Color(0xFFFFFFFF);

  static const Color userBubble     = Color(0xFF1A3C5E);
  static const Color userBubbleText = Color(0xFFFFFFFF);
  static const Color aiBubble       = Color(0xFFFFFFFF);
  static const Color aiBubbleText   = Color(0xFF1A2030);

  static const Color divider     = Color(0xFFE0E6ED);
  static const Color error       = Color(0xFFD32F2F);
  static const Color tagBlue     = Color(0xFFDCEEFB);
  static const Color tagDarkBlue = Color(0xFF1A3C5E);
  static const Color tagWhite    = Color(0xFFFFFFFF);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: accent,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600,
      ),
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
  );
}





class StorageKeys {
  static const String userId    = 'user_id';
  static const String language  = 'preferred_language';
  static const String sessionId = 'current_session_id';
  static const String authToken = 'auth_token';
}