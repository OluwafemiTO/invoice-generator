class Client {
  Client({this.id, this.name = '', this.email = '', this.address = ''});

  /// Set when this is a saved client (it has a row on the server).
  String? id;
  String name;
  String email;
  String address;

  Client copy() => Client(id: id, name: name, email: email, address: address);

  /// Body for POST /clients and PUT /clients/:id. The id travels in the URL, not here.
  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'address': address};

  factory Client.fromJson(Map<String, dynamic> j) => Client(
        id: j['id'] as String?,
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        address: j['address'] as String? ?? '',
      );
}