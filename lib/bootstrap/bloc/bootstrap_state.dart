import 'package:equatable/equatable.dart';

import '../../features/catalog/models/catalog_application.dart';
import '../../features/catalog/models/catalog_module.dart';

enum BootstrapStatus { initial, loading, success, failure }

class AppBootstrapState extends Equatable {
  final List<CatalogApplication> applications;

  final CatalogApplication? selectedApplication;

  final List<CatalogModule> modules;

  final BootstrapStatus status;

  final bool isLoadingApplications;
  final bool isLoadingNavigation;

  final String? applicationsError;
  final String? navigationError;

  const AppBootstrapState({
    this.applications = const [],
    this.selectedApplication,
    this.modules = const [],
    this.status = BootstrapStatus.initial,
    this.isLoadingApplications = false,
    this.isLoadingNavigation = false,
    this.applicationsError,
    this.navigationError,
  });

  // Selected application
  String? get selectedApplicationId => selectedApplication?.applicationId;

  // Application availability
  bool get hasApplications => applications.isNotEmpty;

  bool get hasSelectedApplication => selectedApplication != null;

  // Navigation availability
  bool get hasNavigation => modules.isNotEmpty;

  // Bootstrap status
  bool get isInitial => status == BootstrapStatus.initial;

  bool get isLoading => status == BootstrapStatus.loading;

  bool get isSuccess => status == BootstrapStatus.success;

  bool get isFailure => status == BootstrapStatus.failure;

  bool get hasApplicationsError => applicationsError != null;

  bool get hasNavigationError => navigationError != null;

  AppBootstrapState copyWith({
    List<CatalogApplication>? applications,
    CatalogApplication? selectedApplication,
    bool clearSelectedApplication = false,
    List<CatalogModule>? modules,
    BootstrapStatus? status,
    bool? isLoadingApplications,
    bool? isLoadingNavigation,
    String? applicationsError,
    bool clearApplicationsError = false,
    String? navigationError,
    bool clearNavigationError = false,
    bool clearNavigation = false,
  }) {
    return AppBootstrapState(
      applications: applications ?? this.applications,

      selectedApplication: clearSelectedApplication
          ? null
          : selectedApplication ?? this.selectedApplication,

      modules: clearNavigation ? const [] : modules ?? this.modules,

      status: status ?? this.status,

      isLoadingApplications:
          isLoadingApplications ?? this.isLoadingApplications,

      isLoadingNavigation: isLoadingNavigation ?? this.isLoadingNavigation,

      applicationsError: clearApplicationsError
          ? null
          : applicationsError ?? this.applicationsError,

      navigationError: clearNavigationError
          ? null
          : navigationError ?? this.navigationError,
    );
  }

  factory AppBootstrapState.initial() {
    return const AppBootstrapState();
  }

  factory AppBootstrapState.reset() {
    return const AppBootstrapState(status: BootstrapStatus.initial);
  }

  @override
  List<Object?> get props => [
    applications,
    selectedApplication,
    modules,
    status,
    isLoadingApplications,
    isLoadingNavigation,
    applicationsError,
    navigationError,
  ];
}
