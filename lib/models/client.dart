class Client {
  Client({this.name = '', this.email = '', this.address = ''});

  String name;
  String email;
  String address;

  Client copy() => Client(name: name, email: email, address: address);

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'address': address};

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        address: j['address'] as String? ?? '',
      );
}