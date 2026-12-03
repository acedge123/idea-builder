import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/song_search.dart';

/// Public identity endpoint: deliberately no bearer token, API key or AI permission.
class HttpSongSearchRepository implements SongSearchRepository {
  HttpSongSearchRepository({required Uri baseUri, required http.Client client})
    : _baseUri = baseUri,
      _client = client;
  final Uri _baseUri;
  final http.Client _client;

  @override
  Future<List<SongSuggestion>> search(
    String query, {
    required Future<void> abort,
  }) async {
    final stop = Completer<void>();
    void cancel() {
      if (!stop.isCompleted) stop.complete();
    }

    unawaited(abort.then((_) => cancel()));
    final timer = Timer(const Duration(seconds: 10), cancel);
    try {
      final request = http.AbortableRequest(
        'GET',
        _baseUri
            .resolve('/api/v1/songs/search')
            .replace(
              queryParameters: {
                'q': query.length > 120 ? query.substring(0, 120) : query,
              },
            ),
        abortTrigger: stop.future,
      )..headers['Accept'] = 'application/json';
      final response = await _client.send(request);
      if (response.statusCode != 200) {
        cancel();
        await response.stream.listen(null).cancel();
        throw const SongSearchUnavailable();
      }
      final bytes = <int>[];
      await for (final chunk in response.stream) {
        if (bytes.length + chunk.length > 32768) {
          cancel();
          throw const SongSearchUnavailable();
        }
        bytes.addAll(chunk);
      }
      final value = jsonDecode(utf8.decode(bytes));
      if (value is! Map || value['ok'] != true || value['results'] is! List) {
        throw const SongSearchUnavailable();
      }
      final rows = value['results'] as List;
      if (rows.length > 5) throw const SongSearchUnavailable();
      return rows
          .map((row) {
            if (row is! Map ||
                [
                  row['id'],
                  row['title'],
                  row['artist'],
                ].any((v) => v is! String || v.trim().isEmpty) ||
                row['year'] != null && row['year'] is! int) {
              throw const SongSearchUnavailable();
            }
            return SongSuggestion(
              id: row['id'] as String,
              title: row['title'] as String,
              artist: row['artist'] as String,
              year: row['year'] as int?,
            );
          })
          .toList(growable: false);
    } catch (_) {
      throw const SongSearchUnavailable();
    } finally {
      timer.cancel();
    }
  }
}
