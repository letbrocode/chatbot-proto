import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart'; // ADD THIS
import '../services/mood_provider.dart'; // ADD THIS - adjust path if needed

class MoodLogScreen extends StatelessWidget {
  const MoodLogScreen({super.key});

  List<FlSpot> _getMoodData(List<String> moodEntries) {
    // CHANGED: takes moodEntries param
    Map<String, double> moodMap = {
      'Happy': 5,
      'Content': 4,
      'Neutral': 3,
      'Sad': 2,
      'Angry': 1,
    };

    List<FlSpot> spots = [];
    for (int i = 0; i < moodEntries.length; i++) {
      double moodValue = moodMap[moodEntries[i]] ?? 0;
      spots.add(FlSpot(i.toDouble(), moodValue));
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MoodProvider>(
      builder: (context, moodProvider, child) {
        final moodEntries = moodProvider.moodEntries;

        return Scaffold(
          appBar: AppBar(title: const Text('Mood Log')),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Graph Section
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                switch (value.toInt()) {
                                  case 1:
                                    return const Text('😠',
                                        style: TextStyle(fontSize: 18));
                                  case 2:
                                    return const Text('😢',
                                        style: TextStyle(fontSize: 18));
                                  case 3:
                                    return const Text('😐',
                                        style: TextStyle(fontSize: 18));
                                  case 4:
                                    return const Text('😊',
                                        style: TextStyle(fontSize: 18));
                                  case 5:
                                    return const Text('😁',
                                        style: TextStyle(fontSize: 18));
                                  default:
                                    return const SizedBox();
                                }
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  (value + 1).toInt().toString(),
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(
                            show: true,
                            border: Border.all(color: Colors.white)),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _getMoodData(
                                moodEntries), // FIXED: Pass moodEntries
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 4,
                            belowBarData: BarAreaData(show: false),
                            dotData: FlDotData(show: true),
                          ),
                        ],
                        minY: 1,
                        maxY: 5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Mood Entries',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                ),
                Expanded(
                  child: moodEntries.isEmpty // Handle empty state
                      ? const Center(child: Text('No moods logged yet'))
                      : ListView.builder(
                          itemCount: moodEntries.length,
                          itemBuilder: (context, index) {
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                title: Text(moodEntries[index]),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
