import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/constants.dart';
import '../services/storage_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = StorageService.instance.sessions;
    final dateFormat = DateFormat('MM/dd');

    return Scaffold(
      appBar: AppBar(title: const Text('운동 기록')),
      body: sessions.isEmpty
          ? const Center(child: Text('아직 저장된 스쿼트 분석 기록이 없습니다.'))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('자세 점수 변화', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 100,
                        gridData: const FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index < 0 || index >= sessions.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    dateFormat.format(sessions[index].dateTime),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < sessions.length; i++)
                                FlSpot(i.toDouble(), sessions[i].overallScore),
                            ],
                            isCurved: true,
                            color: Colors.teal,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      itemCount: sessions.length,
                      itemBuilder: (context, index) {
                        final s = sessions[index];
                        final risk = RiskLevel.values[s.riskLevelIndex];
                        return Card(
                          child: ListTile(
                            title: Text('${DateFormat('yyyy-MM-dd HH:mm').format(s.dateTime)} '
                                '· ${s.overallScore.toStringAsFixed(0)}점'),
                            subtitle: Text('무릎 ${s.kneeAlignmentScore.toStringAsFixed(0)} · '
                                '허리 ${s.backPostureScore.toStringAsFixed(0)} · '
                                '균형 ${s.balanceScore.toStringAsFixed(0)} · '
                                '깊이 ${s.depthScore.toStringAsFixed(0)}'),
                            trailing: Text('${risk.emoji} ${risk.label}'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
