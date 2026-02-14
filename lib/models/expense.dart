class Expense {
  final int? id;
  final String title;
  final String amount;
  final String category;
  final String date;
  final String note;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });
}