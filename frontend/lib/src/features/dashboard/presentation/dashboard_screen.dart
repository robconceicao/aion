import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:glassmorphism/glassmorphism.dart';
import '../../../core/theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ARQUÉTIPOS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dinâmicas Psíquicas',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AionTheme.gold),
            ),
            const SizedBox(height: 24),
            _buildRadarChart(),
            const SizedBox(height: 32),
            const Text(
              'Exemplos de etapas da Jornada do Herói',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildJourneyStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildRadarChart() {
    return GlassmorphicContainer(
      width: double.infinity,
      height: 300,
      borderRadius: 24,
      blur: 15,
      alignment: Alignment.center,
      border: 1,
      linearGradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0.1), Colors.white.withValues(alpha: 0.05)]),
      borderGradient: LinearGradient(colors: [AionTheme.gold.withValues(alpha: 0.3), Colors.transparent]),
      child: RadarChart(
        RadarChartData(
          dataSets: [
            RadarDataSet(
              fillColor: AionTheme.gold.withValues(alpha: 0.4),
              borderColor: AionTheme.gold,
              entryRadius: 3,
              dataEntries: [
                const RadarEntry(value: 8), // Sombra
                const RadarEntry(value: 5), // Persona
                const RadarEntry(value: 4), // Herói
                const RadarEntry(value: 7), // Anima
                const RadarEntry(value: 3), // Velho Sábio
              ],
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          getTitle: (index, angle) {
            switch (index) {
              case 0: return const RadarChartTitle(text: 'Sombra');
              case 1: return const RadarChartTitle(text: 'Persona');
              case 2: return const RadarChartTitle(text: 'Herói');
              case 3: return const RadarChartTitle(text: 'Anima');
              case 4: return const RadarChartTitle(text: 'Sábio');
              default: return const RadarChartTitle(text: '');
            }
          },
        ),
      ),
    );
  }

  Widget _buildJourneyStats() {
    return Column(
      children: [
        _buildStatRow('Chamado à Aventura', 'Um convite ou acontecimento pode dar início à história.'),
        _buildStatRow('Travessia do Limiar', 'A personagem entra em uma situação desconhecida.'),
        _buildStatRow('Ventre da Baleia', 'Uma passagem da narrativa pode sugerir recolhimento. Um sonho pode seguir outro percurso.'),
      ],
    );
  }

  Widget _buildStatRow(String label, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AionTheme.ghost, fontSize: 14)),
          const SizedBox(height: 8),
          Text(description),
        ],
      ),
    );
  }
}
