class Task {
  int? id;
  String title;
  DateTime date;
  bool isDone;

  Task({this.id, required this.title, required this.date, this.isDone = false});
}
