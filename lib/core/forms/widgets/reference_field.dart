import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:ud_sass_app/core/lookup/lookup_respository.dart';
import 'dart:convert';
import 'package:ud_sass_app/core/database/reference_cache_service.dart';
import 'package:ud_sass_app/di/injection.dart';

class ReferenceField extends StatefulWidget {
  const ReferenceField({
    super.key,
    required this.schema,
    required this.repository,
    this.form,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.showLabel = true,
    this.validator,
    this.onError,
  });

  /// Complete JSON field schema.
  ///
  /// Example:
  /// {
  ///   "name": "application_id",
  ///   "label": "Application",
  ///   "type": "reference",
  ///   "reference": {
  ///     "lookup": {
  ///       "endpoint": "/crm_account",
  ///       "displayField": "name",
  ///       "valueField": "account_id"
  ///     }
  ///   }
  /// }
  final Map<String, dynamic> schema;

  final LookupRepository repository;
  final FormGroup? form;

  /// Stored reference ID, not the display name.
  final dynamic value;

  /// Returns selected reference ID.
  final ValueChanged<dynamic> onChanged;

  final bool enabled;

  final bool showLabel;

  final String? Function(dynamic value)? validator;

  final ValueChanged<Object>? onError;

  @override
  State<ReferenceField> createState() => _ReferenceFieldState();
}

class _ReferenceFieldState extends State<ReferenceField> {
  List<Map<String, dynamic>> _options = [];

  Map<String, dynamic>? _selectedItem;

  bool _loading = false;
  Object? _error;

  TextEditingController? _controller;
  bool _settingText = false;
  bool _isTyping = false;
  Timer? _searchDebounce;
  Completer<List<Map<String, dynamic>>>? _pendingSearch;
  int _requestId = 0;
  final List<StreamSubscription<dynamic>> _dependencySubscriptions = [];

  Map<String, dynamic> get _reference {
    return Map<String, dynamic>.from(widget.schema['reference'] ?? {});
  }

  Map<String, dynamic> get _lookup {
    return Map<String, dynamic>.from(_reference['lookup'] ?? {});
  }

  String get _endpoint => _lookup['endpoint']?.toString() ?? '';

  String get _displayField => _lookup['displayField']?.toString() ?? 'name';

  String get _valueField => _lookup['valueField']?.toString() ?? 'id';

  String get _label => widget.schema['label']?.toString() ?? 'Select';

  Map<String, dynamic> get _search =>
      Map<String, dynamic>.from(_lookup['search'] ?? {});

  List<String> get _dependencies => (_lookup['dependsOn'] as List? ?? const [])
      .map((item) => item.toString())
      .toList(growable: false);

  bool get _searchMode =>
      _lookup['loadMode']?.toString().toLowerCase() == 'search' ||
      _search['enabled'] == true;

  int get _minimumSearchCharacters =>
      (_search['minCharacters'] as num?)?.toInt() ?? 2;

  int get _searchPageSize => (_search['pageSize'] as num?)?.toInt() ?? 20;

  String get _searchParameter =>
      _search['queryParameter']?.toString() ?? 'search';

  String get _emptyText =>
      _lookup['ui']?['emptyText']?.toString() ?? 'No records found';

  bool get _dependenciesReady =>
      _dependencies.every((path) => _hasValue(_valueForPath(path)));

  bool get _required {
    final rules = widget.schema['validationRules'];

    return rules is Map && rules['required'] == true;
  }

  bool get _cacheEnabled => _lookup['cache'] != false;

  int get _cacheDurationSeconds =>
      (_lookup['cacheDurationSeconds'] as num?)?.toInt() ?? 1800;

  @override
  void initState() {
    super.initState();
    _listenToDependencies();
    _initializeLookup();
  }

  @override
  void didUpdateWidget(covariant ReferenceField oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldLookup = _lookupFromSchema(oldWidget.schema);
    final newLookup = _lookup;
    final lookupChanged = oldLookup.toString() != newLookup.toString();

    if (lookupChanged ||
        oldWidget.repository != widget.repository ||
        oldWidget.form != widget.form) {
      _cancelRemoteSearch();
      _cancelDependencySubscriptions();
      _listenToDependencies();
      _initializeLookup();
    } else if (oldWidget.value?.toString() != widget.value?.toString()) {
      if (_isTyping && widget.value == null) {
        _isTyping = false;
      } else {
        _isTyping = false;
        _resolveSelectedItem();
      }
    }
  }

  static Map<String, dynamic> _lookupFromSchema(Map<String, dynamic> schema) {
    final reference = schema['reference'];
    if (reference is! Map) return const {};
    final lookup = reference['lookup'];
    return lookup is Map ? Map<String, dynamic>.from(lookup) : const {};
  }

  void _initializeLookup() {
    if (_endpoint.isEmpty) {
      _loading = false;
      _error = StateError('Reference lookup endpoint is missing.');
      return;
    }
    if (_searchMode && _lookup['preload'] != true) {
      _loading = false;
      _error = null;
      _options = [];
      _resolveSelectedItem();
      return;
    }
    _loadOptions();
  }

  void _listenToDependencies() {
    final form = widget.form;
    if (form == null) return;

    for (final path in _dependencies) {
      final control = _controlForPath(path);
      if (control == null) continue;
      _dependencySubscriptions.add(
        control.valueChanges.listen((_) => _onDependencyChanged()),
      );
    }
  }

  void _cancelDependencySubscriptions() {
    for (final subscription in _dependencySubscriptions) {
      subscription.cancel();
    }
    _dependencySubscriptions.clear();
  }

  AbstractControl<dynamic>? _controlForPath(String path) {
    AbstractControl<dynamic>? control = widget.form;
    for (final segment in path.split('.')) {
      if (control is FormGroup) {
        control = control.controls[segment];
      } else if (control is FormArray) {
        final index = int.tryParse(segment);
        if (index == null || index < 0 || index >= control.controls.length) {
          return null;
        }
        control = control.controls[index];
      } else {
        return null;
      }
      if (control == null) return null;
    }
    return control;
  }

  dynamic _valueForPath(String path) => _controlForPath(path)?.value;

  bool _hasValue(dynamic value) =>
      value != null && value.toString().trim().isNotEmpty;

  void _onDependencyChanged() {
    _cancelRemoteSearch();
    if (widget.value != null) widget.onChanged(null);
    _selectedItem = null;
    _options = [];
    _setControllerText('');

    if (!_dependenciesReady || (_searchMode && _lookup['preload'] != true)) {
      setState(() {
        _loading = false;
        _error = null;
      });
      return;
    }

    _loadOptions();
  }

  Future<void> _loadOptions({bool forceRefresh = false}) async {
    if (_endpoint.isEmpty) {
      setState(() {
        _loading = false;
        _error = Exception('Reference lookup endpoint is missing.');
      });
      return;
    }

    if (!_dependenciesReady) {
      setState(() {
        _loading = false;
        _options = [];
        _error = null;
      });
      return;
    }

    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _loadEndpointData(forceRefresh: forceRefresh);

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _options = result;
        _loading = false;
        _error = null;
      });

      _resolveSelectedItem();
    } catch (error) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _loading = false;
        _error = error;
      });

      widget.onError?.call(error);
    }
  }

  Map<String, dynamic> _queryParameters() {
    final query = Map<String, dynamic>.from(
      _lookup['queryParameters'] is Map ? _lookup['queryParameters'] : const {},
    );
    final filters = _lookup['filterParameters'];
    if (filters is Map) {
      for (final entry in filters.entries) {
        final value = _valueForPath(entry.value.toString());
        if (_hasValue(value)) query[entry.key.toString()] = value;
      }
    } else {
      for (final dependency in _dependencies) {
        final value = _valueForPath(dependency);
        if (_hasValue(value)) query[dependency] = value;
      }
    }
    return query;
  }

  void _cancelRemoteSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    _requestId++;
    final pendingSearch = _pendingSearch;
    if (pendingSearch != null && !pendingSearch.isCompleted) {
      pendingSearch.complete([]);
    }
    _pendingSearch = null;
  }

  Future<Iterable<Map<String, dynamic>>> _buildOptions(
    TextEditingValue textEditingValue,
  ) {
    final query = textEditingValue.text.trim();
    if (!_dependenciesReady) return Future.value(const []);

    if (!_searchMode) {
      if (query.isEmpty) return Future.value(_options);
      return Future.value(
        _options.where((item) {
          final label = item[_displayField]?.toString().toLowerCase() ?? '';
          return label.contains(query.toLowerCase());
        }),
      );
    }

    if (query.length < _minimumSearchCharacters) {
      _cancelRemoteSearch();
      return Future.value(const []);
    }

    return _debouncedSearchOptions(query);
  }

  Future<Iterable<Map<String, dynamic>>> _debouncedSearchOptions(
    String searchText,
  ) {
    _searchDebounce?.cancel();
    final previousSearch = _pendingSearch;
    if (previousSearch != null && !previousSearch.isCompleted) {
      previousSearch.complete([]);
    }

    final requestId = ++_requestId;
    final completer = Completer<List<Map<String, dynamic>>>();
    _pendingSearch = completer;
    setState(() {
      _loading = true;
      _error = null;
    });

    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      final result = await _searchOptions(searchText, requestId: requestId);
      if (!completer.isCompleted) completer.complete(result);
      if (identical(_pendingSearch, completer)) _pendingSearch = null;
    });
    return completer.future;
  }

  Future<List<Map<String, dynamic>>> _searchOptions(
    String searchText, {
    required int requestId,
  }) async {
    if (!_dependenciesReady) return const [];
    if (_endpoint.isEmpty) {
      if (mounted && requestId == _requestId) {
        setState(() {
          _loading = false;
          _error = StateError('Reference lookup endpoint is missing.');
        });
      }
      return const [];
    }

    try {
      final query = _queryParameters()
        ..[_searchParameter] = searchText
        ..['pageSize'] = _searchPageSize;
      final result = await _loadEndpointData(query: query);
      if (!mounted || requestId != _requestId) return const [];
      setState(() {
        _options = result;
        _loading = false;
      });
      return result;
    } catch (error) {
      if (!mounted || requestId != _requestId) return const [];
      setState(() {
        _loading = false;
        _error = error;
      });
      widget.onError?.call(error);
      return const [];
    }
  }

  Future<List<Map<String, dynamic>>> _loadEndpointData({
    Map<String, dynamic>? query,
    bool forceRefresh = false,
  }) async {
    final requestQuery = query ?? _queryParameters();

    Future<List<Map<String, dynamic>>> loadFromRepository() {
      return widget.repository.load(
        endpoint: _endpoint,
        query: requestQuery,
        cacheDuration: Duration(seconds: _cacheDurationSeconds),
        useCache: _cacheEnabled,
        forceRefresh: forceRefresh,
      );
    }

    if (_cacheEnabled && !_searchMode && !forceRefresh) {
      final cache = sl<ReferenceCacheService>();
      final cacheKey = cache.key(
        resource: 'lookup:${_endpoint}:${jsonEncode(requestQuery)}',
      );
      try {
        return await cache.getOrFetch(
          key: cacheKey,
          load: loadFromRepository,
          encode: (value) => value,
          decode: (value) => (value as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList(),
        );
      } catch (_) {
        // Fall back to the repository if SQLite is unavailable.
      }
    }

    return loadFromRepository();
  }

  void _resolveSelectedItem() {
    final currentValue = widget.value;

    if (currentValue == null) {
      _selectedItem = null;
      _setControllerText('');
      return;
    }

    Map<String, dynamic>? match;

    for (final item in _options) {
      if (item[_valueField]?.toString() == currentValue.toString()) {
        match = item;
        break;
      }
    }

    _selectedItem = match;

    if (match != null) {
      _setControllerText(match[_displayField]?.toString() ?? '');
    } else {
      _setControllerText(currentValue.toString());
    }
  }

  void _setControllerText(String text) {
    final controller = _controller;

    if (controller == null || controller.text == text) return;

    _settingText = true;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _settingText = false;
  }

  void _handleTextChanged(String text) {
    if (_settingText) return;

    _isTyping = true;
    // Typing a new value invalidates the previous selection.
    if (widget.value != null) {
      widget.onChanged(null);
    }

    _selectedItem = null;
    if (_searchMode && text.trim().length < _minimumSearchCharacters) {
      _cancelRemoteSearch();
      if (_loading) {
        setState(() {
          _options = [];
          _loading = false;
          _error = null;
        });
      }
    }
  }

  void _selectItem(Map<String, dynamic> item) {
    _isTyping = false;
    _selectedItem = item;

    final id = item[_valueField];

    widget.onChanged(id);

    _setControllerText(item[_displayField]?.toString() ?? '');
  }

  void _clearSelection() {
    _isTyping = false;
    _selectedItem = null;
    _setControllerText('');
    widget.onChanged(null);
  }

  String? _validate() {
    if (widget.validator != null) {
      return widget.validator!(widget.value);
    }

    if (_required && widget.value == null) {
      return '$_label is required';
    }

    return null;
  }

  void _retry() {
    if (_searchMode) {
      final query = _controller?.text.trim() ?? '';
      if (query.length >= _minimumSearchCharacters) {
        _debouncedSearchOptions(query);
      }
      return;
    }
    _loadOptions(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading && !_searchMode) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: widget.showLabel ? _label : null,
          border: const OutlineInputBorder(),
          suffixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        child: Text(
          _lookup['ui']?['loadingText']?.toString() ?? 'Loading...',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    if (_error != null && !_searchMode) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: widget.showLabel ? _label : null,
          border: const OutlineInputBorder(),
          errorText: 'Unable to load $_label: $_error',
          suffixIcon: IconButton(
            tooltip: 'Retry',
            onPressed: () => _loadOptions(forceRefresh: true),
            icon: const Icon(Icons.refresh),
          ),
        ),
        child: const SizedBox.shrink(),
      );
    }

    return Autocomplete<Map<String, dynamic>>(
      displayStringForOption: (item) => item[_displayField]?.toString() ?? '',

      initialValue: TextEditingValue(
        text: _selectedItem?[_displayField]?.toString() ?? '',
      ),

      optionsBuilder: _buildOptions,

      onSelected: _selectItem,

      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        _controller = controller;

        // Resolve the selected display name after options load.
        if (controller.text.isEmpty && widget.value != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            _setControllerText(
              _selectedItem?[_displayField]?.toString() ??
                  widget.value.toString(),
            );
          });
        }

        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: widget.enabled && _dependenciesReady,
          validator: (_) => _validate(),
          onChanged: _handleTextChanged,
          onFieldSubmitted: (_) => onFieldSubmitted(),
          decoration: InputDecoration(
            labelText: widget.showLabel ? _label : null,
            hintText: !_dependenciesReady
                ? 'Select ${_dependencies.first} first'
                : _lookup['ui']?['placeholder']?.toString() ?? 'Select $_label',
            border: const OutlineInputBorder(),
            suffixIcon: _loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _error != null
                ? IconButton(
                    tooltip: 'Retry',
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                  )
                : widget.value != null && _lookup['ui']?['allowClear'] != false
                ? IconButton(
                    tooltip: 'Clear',
                    onPressed: widget.enabled ? _clearSelection : null,
                    icon: const Icon(Icons.close),
                  )
                : const Icon(Icons.arrow_drop_down),
          ),
        );
      },

      optionsViewBuilder: (context, onSelected, options) {
        final items = options.toList();

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 400),
              child: items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_noOptionsMessage),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = items[index];

                        final title = item[_displayField]?.toString() ?? '';

                        final isSelected =
                            widget.value?.toString() ==
                            item[_valueField]?.toString();

                        return ListTile(
                          dense: true,
                          selected: isSelected,
                          title: Text(title),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          onTap: () => onSelected(item),
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  String get _noOptionsMessage {
    if (_error != null) return 'Unable to load $_label: $_error';
    if (!_dependenciesReady) {
      return 'Select ${_dependencies.first} first';
    }
    if (_searchMode) {
      return 'Type at least $_minimumSearchCharacters characters';
    }
    return _emptyText;
  }

  @override
  void dispose() {
    _cancelRemoteSearch();
    _cancelDependencySubscriptions();
    super.dispose();
  }
}
