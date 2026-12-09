import 'package:flutter/foundation.dart';

class ProfileProvider with ChangeNotifier {
  bool _isEditProfileDetails = false;
  List<dynamic>? _stationIds = [];

  bool get isEditProfileDetails => _isEditProfileDetails;
  List<dynamic>? get stationIds => _stationIds;

  void setProfileEditFlag(bool isEditProfileDetails) {
    _isEditProfileDetails = isEditProfileDetails;
    notifyListeners();
  }

  void setStationIds(List stationIds) {
    _stationIds = List<dynamic>.from(stationIds);
  }
}
