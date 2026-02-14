import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_provider.dart';
import '../models/expense.dart';

class CategoryFilterScreen extends StatelessWidget {
  final String category;

  CategoryFilterScreen({required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$category Expenses'),
        backgroundColor: Colors.purple,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Consumer<ExpenseProvider>(
            builder: (context, value, child) {
              List<Expense> filteredExpenses = value.getExpensesByCategory(category);
              
              // Calculate total for this category
              double categoryTotal = 0;
              for (var expense in filteredExpenses) {
                categoryTotal += double.parse(expense.amount);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category total
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.purple[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total in $category:',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '\$${categoryTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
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
                  
                  // Filtered expenses list
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = filteredExpenses[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.purple,
                              child: Icon(Icons.attach_money, color: Colors.white),
                            ),
                            title: Text(expense.title),
                            subtitle: Text(expense.date),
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