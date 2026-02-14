import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_provider.dart';
import 'add_expense_screen.dart';
import 'chart_screen.dart';
import 'edit_expense_screen.dart';
import 'category_filter_screen.dart';
import 'date_filter_screen.dart';
import 'expense_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Expense Tracker'),
        backgroundColor: Colors.blue,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddExpenseScreen()),
          );
        },
        child: Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Expenses',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ChartScreen()),
                  );
                },
                icon: Icon(Icons.bar_chart),
                label: Text('View Charts'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
              // ADD THESE TWO BUTTONS
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DateFilterScreen(filterType: 'week'),
                          ),
                        );
                      },
                      icon: Icon(Icons.calendar_today),
                      label: Text('This Week'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DateFilterScreen(filterType: 'month'),
                          ),
                        );
                      },
                      icon: Icon(Icons.calendar_month),
                      label: Text('This Month'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              
              // Total expenses display
              Consumer<ExpenseProvider>(
                builder: (context, value, child) {
                  List<String> usedCategories = value.getUsedCategories();
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Spent:',
                              style: TextStyle(fontSize: 18),
                            ),
                            Text(
                              '\$${value.getTotalExpenses().toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Category filter buttons
                      if (usedCategories.isNotEmpty) ...[
                        SizedBox(height: 15),
                        Text(
                          'Filter by Category:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: usedCategories.map((category) {
                            return ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CategoryFilterScreen(category: category),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple,
                              ),
                              child: Text(category, style: TextStyle(color: Colors.white)),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  );
                },
              ),
              
              SizedBox(height: 20),
              
              Text(
                'Recent Expenses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              
              // Expenses list
              Expanded(
                child: Consumer<ExpenseProvider>(
                  builder: (context, value, child) {
                    if (value.allExpenses.isEmpty) {
                      return Center(
                        child: Text(
                          'No expenses yet!\nTap + to add one',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      itemCount: value.allExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = value.allExpenses[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ExpenseDetailScreen(
                                    expense: expense,
                                    index: index,
                                  ),
                                ),
                              );
                            },
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue,
                                child: Icon(Icons.attach_money, color: Colors.white),
                              ),
                              title: Text(expense.title),
                              subtitle: Text('${expense.category} • ${expense.date}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '\$${expense.amount}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EditExpenseScreen(
                                            expense: expense,
                                            index: index,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: Icon(Icons.edit, color: Colors.orange),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      Provider.of<ExpenseProvider>(context, listen: false)
                                          .deleteExpense(index);
                                    },
                                    icon: Icon(Icons.delete, color: Colors.red),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}