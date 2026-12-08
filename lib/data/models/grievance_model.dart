import 'package:equatable/equatable.dart';

class Grievance extends Equatable {
  final String id; // unique client-side ID (UUID)
  final String citizenName;
  final String mobile;
  final String clientId;
  final String clientName;
  final String ward;
  final String category;
  final String sentiment;
  final String? photoPath;
  final String notes;
  final DateTime createdAt;
  final bool synced;

  const Grievance({
    required this.id,
    required this.citizenName,
    required this.mobile,
    required this.clientId,
    required this.clientName,
    required this.ward,
    required this.category,
    required this.sentiment,
    this.photoPath,
    this.notes = '',
    required this.createdAt,
    this.synced = false,
  });

  Grievance copyWith({bool? synced}) => Grievance(
        id: id,
        citizenName: citizenName,
        mobile: mobile,
        clientId: clientId,
        clientName: clientName,
        ward: ward,
        category: category,
        sentiment: sentiment,
        photoPath: photoPath,
        notes: notes,
        createdAt: createdAt,
        synced: synced ?? this.synced,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'citizenName': citizenName,
        'mobile': mobile,
        'clientId': clientId,
        'clientName': clientName,
        'ward': ward,
        'category': category,
        'sentiment': sentiment,
        'photoPath': photoPath,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'synced': synced,
      };

  factory Grievance.fromMap(Map<String, dynamic> m) => Grievance(
        id: m['id'],
        citizenName: m['citizenName'],
        mobile: m['mobile'],
        clientId: m['clientId'],
        clientName: m['clientName'],
        ward: m['ward'],
        category: m['category'],
        sentiment: m['sentiment'],
        photoPath: m['photoPath'],
        notes: m['notes'] ?? '',
        createdAt: DateTime.parse(m['createdAt']),
        synced: m['synced'] ?? false,
      );

  @override
  List<Object?> get props => [id, synced];
}
