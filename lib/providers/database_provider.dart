// coverage:ignore-file
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gather/models/hazard_data_model.dart';
import 'package:gather/models/user_data_model.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecentObservation {
  final String paramType;
  final String stationId;
  final double value;
  final String unit;
  final DateTime timestamp;

  RecentObservation({
    required this.paramType,
    required this.stationId,
    required this.value,
    required this.unit,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'paramType': paramType,
        'stationId': stationId,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RecentObservation.fromJson(Map<String, dynamic> json) {
    return RecentObservation(
      paramType: json['paramType']?.toString() ?? '',
      stationId: json['stationId']?.toString() ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit']?.toString() ?? '',
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class DatabaseProvider with ChangeNotifier {
  static const String _recentPrefsKey = 'gather_recent_observations_v1';

  final String userId;
  final SupabaseClient _supabaseClient;

  String _activeUserId = '';
  String? _lastError;
  List<RecentObservation> _recentObservations = [];

  DatabaseProvider(this._supabaseClient, this.userId) {
    _activeUserId = userId;
    _loadRecentObservations();
  }

  String? get lastError => _lastError;
  List<RecentObservation> get recentObservations =>
      List.unmodifiable(_recentObservations);

  String get effectiveUserId {
    final authId = _supabaseClient.auth.currentUser?.id;
    if (authId != null && authId.isNotEmpty) return authId;
    if (_activeUserId.isNotEmpty) return _activeUserId;
    return userId;
  }

  void updateUserId(String newUserId) {
    if (newUserId.isNotEmpty && newUserId != _activeUserId) {
      _activeUserId = newUserId;
    }
  }

  Future<void> _loadRecentObservations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_recentPrefsKey) ?? [];
      _recentObservations = raw
          .map((item) => RecentObservation.fromJson(
              jsonDecode(item) as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (_) {
      // Ignore in widget tests where SharedPreferences channel isn't mocked.
    }
  }

  Future<void> _saveRecentObservation(RecentObservation entry) async {
    _recentObservations.insert(0, entry);
    if (_recentObservations.length > 10) {
      _recentObservations = _recentObservations.sublist(0, 10);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          _recentObservations.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(_recentPrefsKey, encoded);
    } catch (_) {
      // Ignore in widget tests where SharedPreferences channel isn't mocked.
    }
  }

  Future<bool> insertWeatherData(
      parameter, timeStamp, stationId, parameterValue) async {
    _lastError = null;
    try {
      final String dataTable =
          GlobalConfiguration().getDeepValue('DATABASE_CONFIG:$parameter');
      final String formattedTimestamp =
          timeStamp is DateTime ? timeStamp.toIso8601String() : '$timeStamp';
      await _supabaseClient.from(dataTable).insert({
        'collected_at': formattedTimestamp,
        stationId: parameterValue,
      }).select();

      final String unit = GlobalConfiguration()
              .getDeepValue('UNIT_PARAMS:$parameter')
              ?.toString() ??
          '';
      await _saveRecentObservation(RecentObservation(
        paramType: parameter.toString(),
        stationId: stationId.toString(),
        value: (parameterValue as num).toDouble(),
        unit: unit,
        timestamp: timeStamp is DateTime ? timeStamp : DateTime.now(),
      ));
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<UserDataModel> readUserData(userId) async {
    _lastError = null;
    final targetId = (userId != null && userId.toString().isNotEmpty)
        ? userId.toString()
        : effectiveUserId;

    if (targetId.isEmpty) {
      return UserDataModel(
        firstName: '',
        lastName: '',
        phoneNumber: '',
        emailAddress: '',
        occupation: '',
        userAge: 0,
        stationIds: [],
      );
    }

    final userData =
        await _supabaseClient.from('profiles').select('*').eq('id', targetId);

    if (userData.isNotEmpty) {
      return UserDataModel(
        firstName: userData[0]['first_name']?.toString() ?? '',
        lastName: userData[0]['last_name']?.toString() ?? '',
        phoneNumber: userData[0]['phone_number']?.toString() ?? '',
        emailAddress: userData[0]['email']?.toString() ?? '',
        occupation: userData[0]['occupation']?.toString() ?? '',
        userAge: (userData[0]['age'] as num?)?.toInt() ?? 0,
        stationIds: userData[0]['station_id'] as List<dynamic>? ?? [],
      );
    } else {
      return UserDataModel(
        firstName: '',
        lastName: '',
        phoneNumber: '',
        emailAddress: '',
        occupation: '',
        userAge: 0,
        stationIds: [],
      );
    }
  }

  Future<bool> insertUserData(UserDataModel userDataWriteModel) async {
    _lastError = null;
    try {
      final payload = <String, dynamic>{
        'first_name': userDataWriteModel.firstName,
        'last_name': userDataWriteModel.lastName,
        'phone_number': userDataWriteModel.phoneNumber,
        'email': userDataWriteModel.emailAddress,
        'occupation': userDataWriteModel.occupation,
        'age': userDataWriteModel.userAge,
      };
      if (effectiveUserId.isNotEmpty) {
        payload['id'] = effectiveUserId;
      }
      await _supabaseClient.from('profiles').upsert(payload);
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String> insertHazardEventDataAndGetHazardId(
      HazardDataModel hazardDataWriteModel) async {
    _lastError = null;
    final hazardData = await _supabaseClient
        .from('hazard_events')
        .upsert({
          'type': hazardDataWriteModel.hazardType,
          'description': hazardDataWriteModel.hazardDescription,
        })
        .select('id')
        .single();
    return hazardData['id'].toString();
  }

  Future<bool> uploadFiles(hazardId, pickedImages, savedFilePath) async {
    _lastError = null;
    try {
      if (pickedImages != null) {
        for (var filePath in pickedImages) {
          final fileName = filePath.path.split(RegExp(r'[/\\]')).last;
          await _supabaseClient.storage
              .from('hazard_event_media')
              .upload('$hazardId/$fileName', filePath);
        }
      }
      if (savedFilePath != null && savedFilePath != '') {
        final savedFile = File(savedFilePath.toString());
        final fileName = savedFile.path.split(RegExp(r'[/\\]')).last;
        await _supabaseClient.storage
            .from('hazard_event_media')
            .upload('$hazardId/$fileName', savedFile);
      }
      return true;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }
}
