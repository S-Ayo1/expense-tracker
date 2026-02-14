import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense_provider.dart';

class ChartScreen extends StatefulWidget {
  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String selectedChart = 'pie'; // 'pie' or 'bar'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Charts'),
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Consumer<ExpenseProvider>(
            builder: (context, value, child) {
              if (value.allExpenses.isEmpty) {
                return Center(
                  child: Text(
                    'No data to show yet!\nAdd some expenses first',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              return Column(
                children: [
                  // Toggle buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedChart = 'pie';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedChart == 'pie' 
                                ? Colors.blue 
                                : Colors.grey[300],
                          ),
                          child: Text(
                            'By Category',
                            style: TextStyle(
                              color: selectedChart == 'pie' 
                                  ? Colors.white 
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedChart = 'bar';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedChart == 'bar' 
                                ? Colors.blue 
                                : Colors.grey[300],
                          ),
                          child: Text(
                            'Over Time',
                            style: TextStyle(
                              color: selectedChart == 'bar' 
                                  ? Colors.white 
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 20),
                  
                  // Show selected chart
                  Expanded(
                    child: selectedChart == 'pie'
                        ? _buildPieChart(value)
                        : _buildBarChart(value),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // Pie Chart (by category)
  Widget _buildPieChart(ExpenseProvider value) {
    // Calculate spending by category
    Map<String, double> categoryTotals = {};
    
    for (var expense in value.allExpenses) {
      String category = expense.category;
      double amount = double.parse(expense.amount);
      
      if (categoryTotals.containsKey(category)) {
        categoryTotals[category] = categoryTotals[category]! + amount;
      } else {
        categoryTotals[category] = amount;
      }
    }

    return Column(
      children: [
        Text(
          'Spending by Category',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 30),
        
        Container(
          height: 250,
          child: PieChart(
            PieChartData(
              sections: _createPieSections(categoryTotals),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        
        SizedBox(height: 20),
        
        Expanded(
          child: ListView.builder(
            itemCount: categoryTotals.length,
            itemBuilder: (context, index) {
              String category = categoryTotals.keys.elementAt(index);
              double amount = categoryTotals[category]!;
              Color color = _getCategoryColor(index);
              
              return Card(
                child: ListTile(
                  leading: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(category),
                  trailing: Text(
                    '\$${amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Bar Chart (over time - last 7 days)
  Widget _buildBarChart(ExpenseProvider value) {
    // Get last 7 days
    DateTime now = DateTime.now();
    Map<String, double> dailyTotals = {};
    
    // Initialize last 7 days with 0
    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dateKey = '${date.day}/${date.month}';
      dailyTotals[dateKey] = 0;
    }
    
    // Add up expenses for each day
    for (var expense in value.allExpenses) {
      List<String> dateParts = expense.date.split('/');
      String dateKey = '${dateParts[0]}/${dateParts[1]}';
      
      if (dailyTotals.containsKey(dateKey)) {
        dailyTotals[dateKey] = dailyTotals[dateKey]! + double.parse(expense.amount);
      }
    }

    return Column(
      children: [
        Text(
          'Spending Over Time (Last 7 Days)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 30),
        
        Container(
          height: 300,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _getMaxAmount(dailyTotals) * 1.2,
              barGroups: _createBarGroups(dailyTotals),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      List<String> dates = dailyTotals.keys.toList();
                      if (value.toInt() < dates.length) {
                        return Text(
                          dates[value.toInt()],
                          style: TextStyle(fontSize: 10),
                        );
                      }
                      return Text('');
                    },
                  ),
                ),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(show: true),
            ),
          ),
        ),
        
        SizedBox(height: 20),
        
        // Daily breakdown
        Expanded(
          child: ListView.builder(
            itemCount: dailyTotals.length,
            itemBuilder: (context, index) {
              String date = dailyTotals.keys.elementAt(index);
              double amount = dailyTotals[date]!;
              
              return Card(
                child: ListTile(
                  leading: Icon(Icons.calendar_today, color: Colors.blue),
                  title: Text(date),
                  trailing: Text(
                    '\$${amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: amount > 0 ? Colors.red : Colors.grey,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Create pie chart sections
  List<PieChartSectionData> _createPieSections(Map<String, double> categoryTotals) {
    List<PieChartSectionData> sections = [];
    int index = 0;
    
    for (var entry in categoryTotals.entries) {
      sections.add(
        PieChartSectionData(
          value: entry.value,
          title: '\$${entry.value.toStringAsFixed(0)}',
          color: _getCategoryColor(index),
          radius: 100,
          titleStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
      index++;
    }
    
    return sections;
  }

  // Create bar chart groups
  List<BarChartGroupData> _createBarGroups(Map<String, double> dailyTotals) {
    List<BarChartGroupData> barGroups = [];
    int index = 0;
    
    for (var amount in dailyTotals.values) {
      barGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: amount,
              color: Colors.blue,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
      index++;
    }
    
    return barGroups;
  }

  // Get maximum amount for chart scaling
  double _getMaxAmount(Map<String, double> dailyTotals) {
    double max = 0;
    for (var amount in dailyTotals.values) {
      if (amount > max) max = amount;
    }
    return max == 0 ? 100 : max;
  }

  // Get color for each category
  Color _getCategoryColor(int index) {
    final colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
    ];
    return colors[index % colors.length];
  }
}