import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_motion.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/search_notes_usecase.dart';

class SearchNotesProvider extends ChangeNotifier {
  final SearchNotesUseCase _searchNotesUseCase;
  Timer? _debounceTimer;

  String _query = '';
  List<NoteEntity> _results = [];
  bool _isLoading = false;

  SearchNotesProvider(this._searchNotesUseCase);

  String get query => _query;
  List<NoteEntity> get results => _results;
  bool get isLoading => _isLoading;

  void onQueryChanged(String newQuery) {
    _query = newQuery;
    _debounceTimer?.cancel();

    if (_query.trim().isEmpty) {
      _results = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _debounceTimer = Timer(AppMotion.searchDebounce, () async {
      final results = await _searchNotesUseCase(_query);
      _results = results;
      _isLoading = false;
      notifyListeners();
    });
  }

  void clear() {
    _debounceTimer?.cancel();
    _query = '';
    _results = [];
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
