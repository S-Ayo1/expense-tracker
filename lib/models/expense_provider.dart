import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'expense.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> expenses = [];
  
  // Constructor - load data when app starts
  ExpenseProvider() {
    loadExpenses();
  }

  // Get all expenses
  List<Expense> get allExpenses => expenses;

  // Save expenses to storage
  Future<void> saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert expenses to JSON
    List<String> expensesJson = expenses.map((expense) {
      return jsonEncode({
        'id': expense.id,
        'title': expense.title,
        'amount': expense.amount,
        'category': expense.category,
        'date': expense.date,
        'note': expense.note,
      });
    }).toList();
    
    // Save to storage
    await prefs.setStringList('expenses', expensesJson);
  }

  // Load expenses from storage
  Future<void> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get saved data
    List<String>? expensesJson = prefs.getStringList('expenses');
    
    if (expensesJson != null) {
      expenses = expensesJson.map((expenseString) {
        Map<String, dynamic> expenseMap = jsonDecode(expenseString);
        return Expense(
          id: expenseMap['id'],
          title: expenseMap['title'],
          amount: expenseMap['amount'],
          category: expenseMap['category'],
          date: expenseMap['date'],
          note: expenseMap['note'],
        );
      }).toList();
      
      notifyListeners();
    }
  }

  // Add new expense
  void addExpense(String title, String amount, String category, String date, String note) {
    final newExpense = Expense(
      id: expenses.length + 1,
      title: title,
      amount: amount,
      category: category,
      date: date,
      note: note,
    );
    
    expenses.add(newExpense);
    saveExpenses(); // Save after adding
    notifyListeners();
  }

  // Delete expense
  void deleteExpense(int index) {
    expenses.removeAt(index);
    saveExpenses(); // Save after deleting
    notifyListeners();
  }

  // Update/Edit expense
  void updateExpense(int index, String title, String amount, String category, String date, String note) {
    expenses[index] = Expense(
      id: expenses[index].id,
      title: title,
      amount: amount,
      category: category,
      date: date,
      note: note,
    );
    saveExpenses(); // Save after updating
    notifyListeners();
  }

  // Calculate total expenses
  double getTotalExpenses() {
    double total = 0;
    for (var expense in expenses) {
      total += double.parse(expense.amount);
    }
    return total;
  }

  // Get expenses by category
  List<Expense> getExpensesByCategory(String category) {
    return expenses.where((expense) => expense.category == category).toList();
  }

  // Get all unique categories from expenses
  List<String> getUsedCategories() {
    List<String> usedCategories = [];
    for (var expense in expenses) {
      if (!usedCategories.contains(expense.category)) {
        usedCategories.add(expense.category);
      }
    }
    return usedCategories;
  }

  // Get expenses by date range
  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    List<Expense> filteredExpenses = [];
    
    for (var expense in expenses) {
      List<String> dateParts = expense.date.split('/');
      DateTime expenseDate = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
      );
      
      if (expenseDate.isAfter(startDate.subtract(Duration(days: 1))) && 
          expenseDate.isBefore(endDate.add(Duration(days: 1)))) {
        filteredExpenses.add(expense);
      }
    }
    
    return filteredExpenses;
  }

  // Get expenses from this week
  List<Expense> getThisWeekExpenses() {
    DateTime now = DateTime.now();
    DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    DateTime endOfWeek = startOfWeek.add(Duration(days: 6));
    
    return getExpensesByDateRange(startOfWeek, endOfWeek);
  }

  // Get expenses from this month
  List<Expense> getThisMonthExpenses() {
    DateTime now = DateTime.now();
    DateTime startOfMonth = DateTime(now.year, now.month, 1);
    DateTime endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return getExpensesByDateRange(startOfMonth, endOfMonth);
  }
}