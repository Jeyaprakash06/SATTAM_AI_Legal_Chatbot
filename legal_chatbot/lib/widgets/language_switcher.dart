

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../providers/chat_provider.dart';

class LanguageSwitcherButton extends ConsumerWidget {
  const LanguageSwitcherButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(currentLanguageProvider);
    final lang = kSupportedLanguages.firstWhere(
          (l) => l.code == currentLang,
      orElse: () => kSupportedLanguages.first,
    );

    return PopupMenuButton<String>(
      tooltip: 'Switch Language',
      color: AppTheme.surface, 
      surfaceTintColor: Colors.transparent, 
      elevation: 4, 
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(lang.flag, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 2),
          const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
        ],
      ),
      onSelected: (code) async {
        await ref.read(chatControllerProvider).switchLanguage(code);
      },
      itemBuilder: (context) => kSupportedLanguages.map((l) {
        final isSelected = l.code == currentLang;
        return PopupMenuItem<String>(
          value: l.code,
          child: Row(
            children: [
              Text(l.flag, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.nativeName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isSelected ? AppTheme.primary : AppTheme.aiBubbleText,
                      ),
                    ),
                    Text(
                      l.name,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check, color: AppTheme.primary, size: 18),
            ],
          ),
        );
      }).toList(),
    );
  }
}