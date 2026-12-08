import 'package:equatable/equatable.dart';

abstract class GrievanceFormEvent extends Equatable {
  const GrievanceFormEvent();

  @override
  List<Object?> get props => [];
}

class GrievanceSentimentChanged extends GrievanceFormEvent {
  final String sentiment;
  const GrievanceSentimentChanged(this.sentiment);

  @override
  List<Object?> get props => [sentiment];
}

class GrievancePhotoSelected extends GrievanceFormEvent {
  final String path;
  const GrievancePhotoSelected(this.path);

  @override
  List<Object?> get props => [path];
}

class GrievancePhotoRemoved extends GrievanceFormEvent {}

class GrievanceSubmitted extends GrievanceFormEvent {
  final String name;
  final String mobile;
  final String clientId;
  final String clientName;
  final String ward;
  final String category;
  final String notes;

  const GrievanceSubmitted({
    required this.name,
    required this.mobile,
    required this.clientId,
    required this.clientName,
    required this.ward,
    required this.category,
    required this.notes,
  });

  @override
  List<Object?> get props =>
      [name, mobile, clientId, clientName, ward, category, notes];
}
