class Bank {
  Bank({this.holder = '', this.number = '', this.bank = ''});

  String holder;
  String number;
  String bank;

  Bank copy() => Bank(holder: holder, number: number, bank: bank);

  Map<String, dynamic> toJson() =>
      {'holder': holder, 'number': number, 'bank': bank};

  factory Bank.fromJson(Map<String, dynamic> j) => Bank(
        holder: j['holder'] as String? ?? '',
        number: j['number'] as String? ?? '',
        bank: j['bank'] as String? ?? '',
      );
}