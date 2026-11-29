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
            final recibidos = artworks.value.where((a) => a.mine).fold<int>(0, (t, a) => t + a.likes);
            final hoy = DateTime.now();
            const nombres = ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sa', 'Do'];
            final dias = [
              for (var i = 6; i >= 0; i--)
                '${nombres[hoy.subtract(Duration(days: i)).weekday - 1]}\n${hoy.subtract(Duration(days: i)).day}',
            ];
            int t(List<int> l) => l.fold(0, (a, b) => a + b);
            final maxY = [...s.vistas, ...s.likes, ...s.favoritos].fold<int>(0, (a, b) => b > a ? b : a);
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
              const SizedBox(height: 12),
              _numero('Likes recibidos (total)', recibidos),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _numero('Visitas\n(7 días)', t(s.vistas))),
                const SizedBox(width: 12),
                Expanded(child: _numero('Likes\n(7 días)', t(s.likes))),
                const SizedBox(width: 12),
                Expanded(child: _numero('Favoritos\n(7 días)', t(s.favoritos))),
              ]),
              const SizedBox(height: 16),
              Card16(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Actividad en tus obras: últimos 7 días', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: LineChart(LineChartData(
                      minY: 0,
                      maxY: (maxY < 4 ? 4 : maxY + 1).toDouble(),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (spots) => [
                            for (final p in spots)
                              LineTooltipItem(
                                '${series[p.barIndex].$1}: ${p.y.toInt()}',
                                TextStyle(color: series[p.barIndex].$3, fontWeight: FontWeight.w700),
                              ),
                          ],
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (v, _) => v == v.roundToDouble()
                                ? Text('${v.toInt()}', style: const TextStyle(fontSize: 11))
                                : const SizedBox.shrink(),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            reservedSize: 36,
                            getTitlesWidget: (v, _) => Text(dias[v.toInt()], textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                          ),
                        ),
                      ),
                      lineBarsData: [
                        for (final e in series)
                          LineChartBarData(
                            isCurved: false,
                            barWidth: 3,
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

  Widget _numero(String titulo, int v) => Card16(
        child: Column(children: [
          Text('$v', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(titulo, textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
        ]),
      );

  Widget _total(String titulo, int v) => Card16(
        child: Column(children: [
          Text('COP $v', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text(titulo, style: const TextStyle(color: kMuted)),
        ]),
      );
}