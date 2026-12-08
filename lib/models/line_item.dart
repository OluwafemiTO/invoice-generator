int _nextItemId = 0;

class LineItem {
  LineItem({this.desc = '', this.qty = 1, this.rate = 0}) : id = _nextItemId++;

  /// Runtime id so the form can keep each row's text fields apart. Not saved.
  final int id;
  String desc;
  double qty;
  double rate;

  /// qty x rate rounded to 2 places, the same way the server works it out.
  double get amount => (qty * rate * 100).roundToDouble() / 100;

  Map<String, dynamic> toJson() => {'desc': desc, 'qty': qty, 'rate': rate};

  factory LineItem.fromJson(Map<String, dynamic> j) => LineItem(
        desc: j['desc'] as String? ?? '',
        qty: (j['qty'] as num?)?.toDouble() ?? 0,
        rate: (j['rate'] as num?)?.toDouble() ?? 0,
      );
}