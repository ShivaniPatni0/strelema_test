import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/grievance_model.dart';
import '../../data/repositories/grievance_repository.dart';
import 'grievance_form_event.dart';
import 'grievance_form_state.dart';

class GrievanceFormBloc extends Bloc<GrievanceFormEvent, GrievanceFormState> {
  final GrievanceRepository _repository;

  GrievanceFormBloc(this._repository) : super(const GrievanceFormState()) {
    on<GrievanceSentimentChanged>(
      (event, emit) => emit(state.copyWith(sentiment: event.sentiment)),
    );
    on<GrievancePhotoSelected>(
      (event, emit) => emit(state.copyWith(photoPath: event.path)),
    );
    on<GrievancePhotoRemoved>(
      (event, emit) => emit(state.copyWith(clearPhoto: true)),
    );
    on<GrievanceSubmitted>(_onSubmitted);
  }

  /// Saves straight to Hive, so it works with no internet.
  Future<void> _onSubmitted(
    GrievanceSubmitted event,
    Emitter<GrievanceFormState> emit,
  ) async {
    emit(state.copyWith(status: FormStatus.saving));
    try {
      await _repository.save(Grievance(
        id: const Uuid().v4(),
        citizenName: event.name.trim(),
        mobile: event.mobile,
        clientId: event.clientId,
        clientName: event.clientName,
        ward: event.ward,
        category: event.category,
        sentiment: state.sentiment,
        photoPath: state.photoPath,
        notes: event.notes.trim(),
        createdAt: DateTime.now(),
      ));
      // Reset the form after a successful save.
      emit(const GrievanceFormState(status: FormStatus.success));
    } catch (_) {
      emit(state.copyWith(status: FormStatus.failure));
    }
  }
}
