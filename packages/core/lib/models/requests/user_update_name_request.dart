class UserUpdateNameRequest {
  final String userName;

  UserUpdateNameRequest({required this.userName});

  Map<String, dynamic> toJson() => {"userName": userName};
}
