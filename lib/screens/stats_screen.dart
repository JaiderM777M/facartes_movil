import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core.dart';
import '../services/repo.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Estadísticas')),
        body: FutureBuilder<Stats>(
          future: Repo.stats(),
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(child: Text('Necesitas internet para ver las estadísticas'));
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final s = snap.data!;
            final hoy = DateTime.now();
            final dias = [
              for (var i = 6; i >= 0; i--) 'LMMJVSD'[hoy.subtract(Duration(days: i)).weekday - 1],
            ];
            final series = [
              ('Visualizaciones', s.vistas, Colors.blue),
              ('Likes', s.likes, Colors.pink),
              ('Favoritos', s.favoritos, Colors.amber),
            ];
            return ListView(padding: const EdgeInsets.all(16), children: [
              Row(children: [
                Expanded(child: _total('Tus compras', s.ventas)),
                const SizedBox(width: 12),
                Expanded(child: _total('Tus donaciones', s.donaciones)),
              ]),
              const SizedBox(height: 16),
              Card16(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Tu actividad: últimos 7 días', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: LineChart(LineChartData(
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (v, _) => Text(dias[v.toInt()]),
                          ),
                        ),
                      ),
                      lineBarsData: [
                        for (final e in series)
                          LineChartBarData(
                            isCurved: true,
                            color: e.$3,
                            spots: [
                              for (var i = 0; i < 7; i++) FlSpot(i.toDouble(), e.$2[i].toDouble()),
                            ],
                          ),
                      ],
                    )),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 16, children: [
                    for (final e in series)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        CircleAvatar(radius: 5, backgroundColor: e.$3),
                        const SizedBox(width: 6),
                        Text(e.$1),
                      ]),
                  ]),
                ]),
              ),
            ]);
          },
        ),
      );

  Widget _total(String titulo, int v) => Card16(
        child: Column(children: [
          Text('COP $v', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(titulo, style: const TextStyle(color: kMuted)),
        ]),
      );
}