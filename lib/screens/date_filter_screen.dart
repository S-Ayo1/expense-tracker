import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_provider.dart';
import '../models/expense.dart';

class DateFilterScreen extends StatelessWidget {
  final String filterType; // "week" or "month"

  DateFilterScreen({required this.filterType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(filterType == 'week' ? 'This Week' : 'This Month'),
        backgroundColor: Colors.teal,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Consumer<ExpenseProvider>(
            builder: (context, value, child) {
              List<Expense> filteredExpenses = filterType == 'week' 
                  ? value.getThisWeekExpenses() 
                  : value.getThisMonthExpenses();
              
              // Calculate total
              double total = 0;
              for (var expense in filteredExpenses) {
                total += double.parse(expense.amount);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.teal[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Spent:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  Text(
                    '${filteredExpenses.length} expenses',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  
                  SizedBox(height: 10),
                  
                  // Expenses list
                  Expanded(
                    child: filteredExpenses.isEmpty
                        ? Center(
                            child: Text(
                              'No expenses ${filterType == 'week' ? 'this week' : 'this month'}',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredExpenses.length,
                            itemBuilder: (context, index) {
                              final expense = filteredExpenses[index];
                              return Card(
                                margin: EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.teal,
                                    child: Icon(Icons.calendar_today, color: Colors.white),
                                  ),
                                  title: Text(expense.title),
                                  subtitle: Text('${expense.category} • ${expense.date}'),
                                  trailing: Text(
                                    '\$${expense.amount}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            },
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
}