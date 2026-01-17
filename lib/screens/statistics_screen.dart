import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/statistics_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String selectedPeriod = 'daily';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Statistics'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Consumer<StatisticsService>(
            builder: (ctx, stats, child) {
              var daily = stats.getDailyStats();
              var weekly = stats.getWeeklyStats();
              var monthly = stats.getMonthlyStats();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('Today', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${daily['pomodoros']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Pomodoros'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('Today', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${daily['tasks']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Tasks'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('This Week', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${weekly['pomodoros']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Pomodoros'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('This Week', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${weekly['tasks']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Tasks'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('This Month', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${monthly['pomodoros']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Pomodoros'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text('This Month', style: TextStyle(fontSize: 16)),
                                SizedBox(height: 8),
                                Text('${monthly['tasks']}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                Text('Tasks'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: Text('Week'),
                        selected: selectedPeriod == 'weekly',
                        onSelected: (val) {
                          setState(() {
                            selectedPeriod = 'weekly';
                          });
                        },
                      ),
                      SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Month'),
                        selected: selectedPeriod == 'monthly',
                        onSelected: (val) {
                          setState(() {
                            selectedPeriod = 'monthly';
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pomodoros Completed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: _buildBarChart(stats, selectedPeriod),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tasks Completed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: _buildLineChart(stats, selectedPeriod),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Time Focused', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 16),
                          SizedBox(
                            height: 200,
                            child: _buildPieChart(stats, selectedPeriod),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(StatisticsService stats, String period) {
    var data = period == 'weekly' ? stats.getDailyDataForWeek() : stats.getDailyDataForMonth();
    var maxVal = 0;
    for (var x in data) {
      if (x['pomodoros'] > maxVal) {
        maxVal = x['pomodoros'];
      }
    }

    return BarChart(
      BarChartData(
        barGroups: data.asMap().entries.map((entry) {
          var idx = entry.key;
          var val = entry.value;
          return BarChartGroupData(
            x: idx,
            barRods: [
              BarChartRodData(
                toY: (val['pomodoros'] ?? 0).toDouble(),
                color: Colors.blue,
                width: 12,
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() % (period == 'weekly' ? 1 : 5) == 0) {
                  return Text(value.toInt().toString(), style: TextStyle(fontSize: 10));
                }
                return Text('');
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: FlGridData(show: true),
        maxY: maxVal > 0 ? maxVal + 2.0 : 5.0,
      ),
    );
  }

  Widget _buildLineChart(StatisticsService stats, String period) {
    var data = period == 'weekly' ? stats.getDailyDataForWeek() : stats.getDailyDataForMonth();
    var maxVal = 0;
    for (var x in data) {
      if (x['tasks'] > maxVal) {
        maxVal = x['tasks'];
      }
    }

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((entry) {
              var idx = entry.key;
              var val = entry.value;
              return FlSpot(idx.toDouble(), (val['tasks'] ?? 0).toDouble());
            }).toList(),
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() % (period == 'weekly' ? 1 : 5) == 0) {
                  return Text(value.toInt().toString(), style: TextStyle(fontSize: 10));
                }
                return Text('');
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: FlGridData(show: true),
        minY: 0,
        maxY: maxVal > 0 ? maxVal + 2.0 : 5.0,
      ),
    );
  }

  Widget _buildPieChart(StatisticsService stats, String period) {
    var data = period == 'weekly' ? stats.getWeeklyStats() : stats.getMonthlyStats();
    var totalTime = data['timeFocused'] ?? 0;
    if (totalTime == 0) {
      return Center(child: Text('No data'));
    }

    var pomoTime = totalTime * 0.6;
    var taskTime = totalTime * 0.4;

    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: pomoTime,
            title: 'Pomodoro',
            color: Colors.blue,
            radius: 80,
          ),
          PieChartSectionData(
            value: taskTime,
            title: 'Tasks',
            color: Colors.green,
            radius: 80,
          ),
        ],
        sectionsSpace: 2,
        centerSpaceRadius: 40,
      ),
    );
  }
}