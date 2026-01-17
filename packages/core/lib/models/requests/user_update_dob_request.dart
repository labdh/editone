class UserUpdateDOBRequest {
  final int dobEpoch;

  UserUpdateDOBRequest({required this.dobEpoch});

  Map<String, dynamic> toJson() => {"dobEpoch": dobEpoch};
}
