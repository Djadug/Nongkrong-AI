class TransactionModel {
  final String category;
  final String note;
  final int amount;
  final DateTime date;

  TransactionModel({
    required this.category,
    required this.note,
    required this.amount,
    required this.date,
  });
}
