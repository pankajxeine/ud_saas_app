abstract class CatalogEvent {}

class LoadApplications extends CatalogEvent {
  LoadApplications({this.force = false});

  final bool force;
}

class SelectApplication extends CatalogEvent {
  final String? id;
  SelectApplication(this.id);
}

class LoadApplicationDetail extends CatalogEvent {
  final String applicationId;

  LoadApplicationDetail(this.applicationId);

  @override
  List<Object?> get props => [applicationId];
}

class SaveApplication extends CatalogEvent {
  final Map<String, dynamic> data;
  final String? id;
  SaveApplication(this.data, {this.id});
}

class DeleteApplication extends CatalogEvent {
  final String id;
  DeleteApplication(this.id);
}

class LoadCategories extends CatalogEvent {
  LoadCategories({this.force = false});

  final bool force;
}

class SaveCategory extends CatalogEvent {
  final Map<String, dynamic> data;
  final String? id;
  SaveCategory(this.data, {this.id});
}

class DeleteCategory extends CatalogEvent {
  final String id;
  DeleteCategory(this.id);
}

class SelectCategory extends CatalogEvent {
  final String? id;

  SelectCategory(this.id);
}

class LoadModules extends CatalogEvent {
  LoadModules({this.force = false});

  final bool force;
}

class SelectModule extends CatalogEvent {
  final String? id;
  SelectModule(this.id);
}

class SaveModule extends CatalogEvent {
  final Map<String, dynamic> data;
  final String? id;
  SaveModule(this.data, {this.id});
}

class DeleteModule extends CatalogEvent {
  final String id;
  DeleteModule(this.id);
}

class LoadModuleNavigation extends CatalogEvent {
  final String moduleId;
  LoadModuleNavigation(this.moduleId);
}

class SaveNavigation extends CatalogEvent {
  final Map<String, dynamic> data;
  final String? id;
  SaveNavigation(this.data, {this.id});
}

class DeleteNavigation extends CatalogEvent {
  final String id;
  DeleteNavigation(this.id);
}

class LoadNavigationSurfaces extends CatalogEvent {}

class SaveModuleFeatures extends CatalogEvent {
  final String moduleId;
  final List features;
  SaveModuleFeatures(this.moduleId, this.features);
}

class FilterApplicationByCategory extends CatalogEvent {
  final String? category;

  FilterApplicationByCategory(this.category);
}

class FilterApplicationByModule extends CatalogEvent {
  final String? module;

  FilterApplicationByModule(this.module);
}

class ClearApplicationFilters extends CatalogEvent {}
