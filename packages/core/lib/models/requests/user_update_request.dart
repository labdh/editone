class UserUpdateRequest {
  final Map<String, dynamic>? installData;
  final String? appsFlyerUid;
  final int? timezoneOffset;

  UserUpdateRequest({
    this.installData = null,
    this.appsFlyerUid = null,
    this.timezoneOffset = null,
  });

  Map<String, dynamic> toJson() =>
      {"installData": installData, "appsFlyerUid": appsFlyerUid, "timezoneOffset": timezoneOffset};
}
