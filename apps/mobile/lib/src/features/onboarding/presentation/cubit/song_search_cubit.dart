import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/song_search.dart';

enum SongSearchStatus { idle, pending, success, error }

class SongSearchState extends Equatable {
  const SongSearchState({
    this.query = '',
    this.status = SongSearchStatus.idle,
    this.results = const [],
    this.confirmed,
  });
  final String query;
  final SongSearchStatus status;
  final List<SongSuggestion> results;
  final SongSuggestion? confirmed;
  @override
  List<Object?> get props => [query, status, results, confirmed];
}

int songQueryCharacters(String text) =>
    RegExp(r'[\p{L}\p{N}]', unicode: true).allMatches(text).length;

class SongSearchCubit extends Cubit<SongSearchState> {
  SongSearchCubit(this._repository) : super(const SongSearchState());
  final SongSearchRepository _repository;
  Timer? _debounce;
  Completer<void>? _abort;
  int _revision = 0;

  void _cancel() {
    _revision++;
    _debounce?.cancel();
    if (_abort != null && !_abort!.isCompleted) _abort!.complete();
    _abort = null;
  }

  void updateQuery(String text) {
    if (isClosed || state.confirmed?.label == text) return;
    _cancel();
    final query = text.trim(), revision = _revision;
    final eligible = songQueryCharacters(query) >= 2;
    emit(
      SongSearchState(
        query: query,
        status: eligible ? SongSearchStatus.pending : SongSearchStatus.idle,
      ),
    );
    if (!eligible) return;
    _debounce = Timer(const Duration(milliseconds: 180), () async {
      final abort = Completer<void>();
      _abort = abort;
      try {
        final results = await _repository.search(query, abort: abort.future);
        if (!isClosed && revision == _revision) {
          emit(
            SongSearchState(
              query: query,
              status: SongSearchStatus.success,
              results: results,
            ),
          );
        }
      } catch (_) {
        if (!isClosed && revision == _revision) {
          emit(SongSearchState(query: query, status: SongSearchStatus.error));
        }
      }
    });
  }

  bool confirm(SongSuggestion suggestion) {
    if (state.status != SongSearchStatus.success ||
        !state.results.contains(suggestion)) {
      return false;
    }
    _cancel();
    emit(
      SongSearchState(
        query: suggestion.label,
        status: SongSearchStatus.success,
        confirmed: suggestion,
      ),
    );
    return true;
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
