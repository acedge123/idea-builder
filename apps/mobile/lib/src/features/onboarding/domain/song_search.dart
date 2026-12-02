import 'package:equatable/equatable.dart';

/// Identity confirmation only. IDs never enter opener/scoring requests.
class SongSuggestion extends Equatable {
  const SongSuggestion({
    required this.id,
    required this.title,
    required this.artist,
    this.year,
  });
  final String id, title, artist;
  final int? year;
  String get label => '$title — $artist';
  @override
  List<Object?> get props => [id, title, artist, year];
}

abstract interface class SongSearchRepository {
  Future<List<SongSuggestion>> search(
    String query, {
    required Future<void> abort,
  });
}

class SongSearchUnavailable implements Exception {
  const SongSearchUnavailable();
}
