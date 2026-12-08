import 'package:equatable/equatable.dart';
import 'dashboard_state.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class DashboardLoadRequested extends DashboardEvent {}

class DashboardClientSelected extends DashboardEvent {
  final int index;
  const DashboardClientSelected(this.index);

  @override
  List<Object?> get props => [index];
}

class DashboardFilterChanged extends DashboardEvent {
  final WardFilter filter;
  const DashboardFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}
