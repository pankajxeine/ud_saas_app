import 'package:equatable/equatable.dart';

abstract class AppBootstrapEvent extends Equatable {
  const AppBootstrapEvent();

  @override
  List<Object?> get props => [];
}

/// Load applications and initial selected application's navigation.
class AppBootstrapRequested extends AppBootstrapEvent {
  const AppBootstrapRequested();
}

/// Select another application and load its navigation.
class ApplicationSelected extends AppBootstrapEvent {
  final String applicationId;

  const ApplicationSelected(this.applicationId);

  @override
  List<Object?> get props => [applicationId];
}

/// Reload applications and navigation.
class AppBootstrapRefreshed extends AppBootstrapEvent {
  const AppBootstrapRefreshed();
}

/// Clear global application data after logout.
class AppBootstrapCleared extends AppBootstrapEvent {
  const AppBootstrapCleared();
}
