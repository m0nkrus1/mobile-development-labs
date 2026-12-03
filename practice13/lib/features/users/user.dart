class Geo {
  const Geo({required this.lat, required this.lng});

  factory Geo.fromJson(Map<String, dynamic> j) => Geo(
        lat: double.parse(j['lat'] as String),
        lng: double.parse(j['lng'] as String),
      );

  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    required this.geo,
  });

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        street: j['street'] as String,
        suite: j['suite'] as String,
        city: j['city'] as String,
        zipcode: j['zipcode'] as String,
        geo: Geo.fromJson(j['geo'] as Map<String, dynamic>),
      );

  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo geo;

  Map<String, dynamic> toJson() => {
        'street': street,
        'suite': suite,
        'city': city,
        'zipcode': zipcode,
        'geo': geo.toJson(),
      };
}

class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.address,
    required this.phone,
    required this.website,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as int,
        name: j['name'] as String,
        username: j['username'] as String,
        email: j['email'] as String,
        address: Address.fromJson(j['address'] as Map<String, dynamic>),
        phone: j['phone'] as String,
        website: j['website'] as String,
      );

  final int id;
  final String name;
  final String username;
  final String email;
  final Address address;
  final String phone;
  final String website;

  String get phoneDigits =>
      phone.split(RegExp(r'\s*x')).first.replaceAll(RegExp(r'[^0-9+]'), '');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'address': address.toJson(),
        'phone': phone,
        'website': website,
      };
}
