class Sender {
  Sender({this.name = '', this.email = '', this.phone = ''});

  String name;
  String email;
  String phone;

  Sender copy() => Sender(name: name, email: email, phone: phone);

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'phone': phone};

  factory Sender.fromJson(Map<String, dynamic> j) => Sender(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
      );
}