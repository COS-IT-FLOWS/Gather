class UserDataModel {
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? emailAddress;
  final String? occupation;
  final int? userAge;
  final String? gender;
  final List<dynamic>? stationIds;

  UserDataModel({
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.emailAddress,
    this.occupation,
    this.userAge,
    this.gender,
    this.stationIds,
  });
}
