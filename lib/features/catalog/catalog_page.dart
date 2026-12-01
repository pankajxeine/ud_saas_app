import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ud_sass_app/core/config/environment.dart';

import 'bloc/catalog_bloc.dart';
import 'services/catalog_service.dart';

class CatalogPage extends StatelessWidget {
  final Widget child;

  const CatalogPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CatalogBloc>(
      create: (_) => CatalogBloc(
        CatalogRepositoryImpl(baseUrl: ProfileConstants.api.toString()),
      ),
      child: child,
    );
  }
}
