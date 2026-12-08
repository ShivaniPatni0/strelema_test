import 'package:equatable/equatable.dart';

enum FormStatus { idle, saving, success, failure }

class GrievanceFormState extends Equatable {
  final FormStatus status;
  final String? photoPath;
  final String sentiment;

  const GrievanceFormState({
    this.status = FormStatus.idle,
    this.photoPath,
    this.sentiment = 'Neutral',
  });

  GrievanceFormState copyWith({
    FormStatus? status,
    String? photoPath,
    bool clearPhoto = false,
    String? sentiment,
  }) =>
      GrievanceFormState(
        status: status ?? this.status,
        photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
        sentiment: sentiment ?? this.sentiment,
      );

  @override
  List<Object?> get props => [status, photoPath, sentiment];
}
