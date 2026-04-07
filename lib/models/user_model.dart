import 'dart:convert';

class UserModel {
  final String uid;
  final String fullName;
  final String phone;
  final String? email;
  final String? avatarUrl;
  final String? gender;
  final double rating;
  final int totalTrips;
  final double balance;
  final bool isDriver;
  final String language;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    this.email,
    this.avatarUrl,
    this.gender,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.balance = 0.0,
    this.isDriver = false,
    this.language = 'kk',
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'],
      avatarUrl: data['avatarUrl'],
      gender: data['gender'],
      rating: (data['rating'] ?? 5.0).toDouble(),
      totalTrips: data['totalTrips'] ?? 0,
      balance: (data['balance'] ?? 0.0).toDouble(),
      isDriver: data['isDriver'] ?? false,
      language: data['language'] ?? 'kk',
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'phone': phone,
      if (email != null) 'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (gender != null) 'gender': gender,
      'rating': rating,
      'totalTrips': totalTrips,
      'balance': balance,
      'isDriver': isDriver,
      'language': language,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserModel.fromJsonString(String json) =>
      UserModel.fromJson(jsonDecode(json));

  UserModel copyWith({
    String? fullName,
    String? email,
    String? avatarUrl,
    String? gender,
    double? rating,
    int? totalTrips,
    double? balance,
    bool? isDriver,
    String? language,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      phone: phone,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      balance: balance ?? this.balance,
      isDriver: isDriver ?? this.isDriver,
      language: language ?? this.language,
      createdAt: createdAt,
    );
  }

  String get firstName => fullName.isEmpty ? 'Гость' : fullName.split(' ').first;
}
