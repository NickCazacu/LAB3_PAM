import 'package:equatable/equatable.dart';

class Doctor extends Equatable {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.distance,
    required this.avatarUrl,
    this.serviceId,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String specialty;

  /// Links the doctor to a [HealthService] id (e.g. "tooth"), used for filtering.
  final String? serviceId;

  /// Raw text from JSON, e.g. "3167 Durgan Shores - 500M from you".
  final String distance;
  final String avatarUrl;
  final bool isFavorite;

  static final _metersPattern = RegExp(r'(\d+)\s*M\b', caseSensitive: false);

  /// Distance in meters parsed from [distance]; used for sorting.
  int get distanceInMeters {
    final match = _metersPattern.allMatches(distance).lastOrNull;
    return match == null ? 1 << 30 : int.parse(match.group(1)!);
  }

  String get address => distance.split(' - ').first.trim();

  factory Doctor.fromJson(Map<String, dynamic> json) => Doctor(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    specialty: json['specialty'] as String? ?? '',
    serviceId: json['serviceId'] as String?,
    distance: json['distance'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String? ?? '',
    isFavorite: json['isFavorite'] as bool? ?? false,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    specialty,
    serviceId,
    distance,
    avatarUrl,
    isFavorite,
  ];
}
