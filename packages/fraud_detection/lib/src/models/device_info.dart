import 'package:json_annotation/json_annotation.dart';

part 'device_info.g.dart';

/// Device information for anti-tampering and context.
@JsonSerializable()
class DeviceInfo {
  final String model;
  final String osVersion;
  final String appVersion;
  final bool hardwareStepCounterPresent;
  final bool barometerPresent;
  final bool gyroscopePresent;
  final bool accelerometerPresent;
  final bool? isEmulator;
  final String? platform; // 'android' or 'ios'

  const DeviceInfo({
    required this.model,
    required this.osVersion,
    required this.appVersion,
    required this.hardwareStepCounterPresent,
    required this.barometerPresent,
    required this.gyroscopePresent,
    required this.accelerometerPresent,
    this.isEmulator,
    this.platform,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) =>
      _$DeviceInfoFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceInfoToJson(this);
}
