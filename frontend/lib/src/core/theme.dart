import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AionTheme {
  // Tons de papel, texto e acentos usados pelas telas existentes.
  static const Color darkVoid   = Color(0xFFF6F2E9);
  static const Color darkDeep   = Color(0xFFFFFDF8);
  static const Color darkAbyss  = Color(0xFFF0EBE0);
  static const Color shadow     = Color(0xFFCEC4B5);
  static const Color veil       = Color(0xFF8A8072);
  static const Color mist       = Color(0xFF332F58);

  static const Color gold       = Color(0xFF71521F);
  static const Color amber      = Color(0xFF684C24);
  static const Color dawn       = Color(0xFF463C2B);
  static const Color silver     = Color(0xFF514B45);
  static const Color ghost      = Color(0xFF302F31);
  static const Color white      = Color(0xFF252730);

  static const Color crimson    = Color(0xFFA83030);
  static const Color teal       = Color(0xFF245E54);
  static const Color indigo     = Color(0xFF3A3870);
  
  static const Color indigoBg   = Color(0x2E3A3870);
  static const Color indigoBd   = Color(0x8C3A3870);
  static const Color greenBg    = Color(0x2E2A5A3A);
  static const Color greenBd    = Color(0x662A5A3A);
  static const Color greenText  = Color(0xFF315936);
  static const Color tealBg     = Color(0x2E2A8070);
  static const Color tealBd     = Color(0x662A8070);
  static const Color tealText   = Color(0xFF294E52);

  // --- COMPATIBILIDADE (MEMBROS FALTANTES) ---
  static const Color deep = darkDeep; // Alias para compatibilidade
  static const Color rose = Color(0xFF874C43);
  static const Color green = Color(0xFF406342);
  static const Color blood = Color(0xFF8B4040);
  static const Color midnight = darkVoid;

  // Estilo utilitário para telas que usam serifStyle
  static TextStyle serifStyle({double? fontSize, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.ptSerif(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
    );
  }

  // Cores de Arquétipos (da Spec)
  static Map<String, Color> archetypeColors = {
    'herói': gold,
    'sombra': crimson,
    'anima': const Color(0xFF805681),
    'animus': const Color(0xFF466480),
    'velho sábio': silver,
    'grande mãe': green,
    'trickster': teal,
    'persona': const Color(0xFF605F7B),
    'self': amber,
    'eterno jovem': rose,
    'inimigo': blood,
    'guerreiro': const Color(0xFF84552D),
  };

  static Color getArchetypeColor(String name) {
    final normalized = name.toLowerCase();
    for (var entry in archetypeColors.entries) {
      if (normalized.contains(entry.key)) return entry.value;
    }
    return gold;
  }

  // --- THEME DATA PARA O APP ---
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: darkVoid,
      colorScheme: const ColorScheme.light(
        primary: gold,
        secondary: amber,
        surface: darkAbyss,
        // `background` foi deprecado e fundido em `surface` no Material 3.
        // Removido em vez de migrado: nada no projeto lê colorScheme.background,
        // e o fundo das telas vem de scaffoldBackgroundColor (darkVoid) logo
        // acima — apontar `surface` para darkVoid mudaria a cor dos cards.
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: gold,
          letterSpacing: 4,
        ),
        displayMedium: GoogleFonts.ptSerif(
          fontSize: 24,
          color: dawn,
        ),
        bodyLarge: GoogleFonts.ptSerif(
          fontSize: 16,
          color: white,
        ),
        bodyMedium: GoogleFonts.ptSerif(
          fontSize: 14,
          color: ghost,
        ),
      ),
    );
  }
}
