import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme.dart';

class HeroJourneyMapper {
  static Color getColor(String name) {
    final n = name.toLowerCase();
    if (n.contains('comum') || n.contains('mundo')) return const Color(0xFF456797);
    if (n.contains('chamado') || n.contains('mentor') || n.contains('recusa')) return AionTheme.gold;
    if (n.contains('limiar') || n.contains('provas') || n.contains('aliados')) return const Color(0xFF6B3FA0);
    if (n.contains('abismo') || n.contains('recompensa')) return const Color(0xFF9B2C2C);
    if (n.contains('retorno') || n.contains('ressurrei') || n.contains('volta')) return AionTheme.teal;
    return const Color(0xFF456797);
  }

  static String getMacroStage(String name) {
    final n = name.toLowerCase();
    if (n.contains('comum') || n.contains('chamado') || n.contains('recusa') || n.contains('mentor')) return 'PARTIDA';
    if (n.contains('limiar') || n.contains('provas') || n.contains('abismo') || n.contains('recompensa')) return 'INICIAÇÃO';
    if (n.contains('retorno') || n.contains('volta') || n.contains('ressurrei')) return 'RETORNO';
    return '';
  }
}

class HeroJourneyWidget extends StatefulWidget {
  final String stageName;
  final String stageDescription;

  const HeroJourneyWidget({
    super.key,
    required this.stageName,
    required this.stageDescription,
  });

  @override
  State<HeroJourneyWidget> createState() => _HeroJourneyWidgetState();
}

class _HeroJourneyWidgetState extends State<HeroJourneyWidget> {
  @override
  Widget build(BuildContext context) {
    final color = HeroJourneyMapper.getColor(widget.stageName);
    final macro = HeroJourneyMapper.getMacroStage(widget.stageName);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AionTheme.darkAbyss,
        border: Border.all(color: AionTheme.shadow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(children: [
              Text('⊕', style: TextStyle(color: color, fontSize: 14)),
              const SizedBox(width: 8),
              Text('JORNADA DO HERÓI',
                  style: GoogleFonts.ptSerif(
                      fontSize: 9, letterSpacing: 3, color: color)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              widget.stageName,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 22, color: AionTheme.ghost,
                fontWeight: FontWeight.w400, fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _macroLabel('PARTIDA', macro == 'PARTIDA', const Color(0xFF456797)),
                _macroLabel('INICIAÇÃO', macro == 'INICIAÇÃO', const Color(0xFF6B3FA0)),
                _macroLabel('RETORNO', macro == 'RETORNO', AionTheme.teal),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text(
              [
                if (widget.stageDescription.trim().isNotEmpty) widget.stageDescription,
                'Esta etapa é uma aproximação com a Jornada do Herói, inspirada em Joseph Campbell '
                    'e em adaptações posteriores. Um sonho pode não se encaixar nesse modelo.',
              ].join('\n\n'),
              style: GoogleFonts.ptSerif(
                  fontSize: 13, height: 1.7, color: AionTheme.silver),
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroLabel(String label, bool active, Color color) {
    return Column(children: [
      Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          boxShadow: active
              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1)]
              : null,
        ),
      ),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(
        fontSize: 8, letterSpacing: 1.5,
        color: active ? color : AionTheme.silver,
        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
      )),
    ]);
  }
}
