class AddressModel {
  final String id;
  final String label;
  final String name;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String pincode;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    this.isDefault = false,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: (map['id'] ?? 'addr-primary').toString(),
      label: (map['label'] ?? 'Home').toString(),
      name: (map['name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      street: (map['street'] ?? '').toString(),
      city: (map['city'] ?? 'Chennai').toString(),
      state: (map['state'] ?? 'Tamil Nadu').toString(),
      pincode: (map['pincode'] ?? '').toString(),
      isDefault: map['isDefault'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'name': name,
        'phone': phone,
        'street': street,
        'city': city,
        'state': state,
        'pincode': pincode,
        'isDefault': isDefault,
      };
}

class CustomerProfile {
  final String id;
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role;
  final String photoURL;
  final List<AddressModel> addresses;

  const CustomerProfile({
    required this.id,
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.role = 'user',
    this.photoURL = '',
    this.addresses = const [],
  });

  bool get isComplete => name.trim().isNotEmpty;

  factory CustomerProfile.fromMap(String docId, Map<String, dynamic> data) {
    final List<AddressModel> addrs = [];
    if (data['addresses'] is List) {
      for (final a in data['addresses'] as List) {
        if (a is Map<String, dynamic>) {
          addrs.add(AddressModel.fromMap(a));
        } else if (a is Map) {
          addrs.add(AddressModel.fromMap(Map<String, dynamic>.from(a)));
        }
      }
    }

    return CustomerProfile(
      id: docId,
      uid: (data['uid'] ?? docId).toString(),
      name: (data['name'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      role: (data['role'] ?? 'user').toString(),
      photoURL: (data['photoURL'] ?? '').toString(),
      addresses: addrs,
    );
  }
}
