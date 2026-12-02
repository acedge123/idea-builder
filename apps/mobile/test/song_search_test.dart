import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:music_dna/src/features/onboarding/domain/song_search.dart';
import 'package:music_dna/src/features/onboarding/data/http_song_search_repository.dart';
import 'package:music_dna/src/features/onboarding/presentation/cubit/song_search_cubit.dart';
import 'package:music_dna/src/features/onboarding/presentation/widgets/opening_song_field.dart';

const queen = SongSuggestion(
  id: 'opaque-recognition',
  title: 'Bohemian Rhapsody',
  artist: 'Queen',
);
const dreams = SongSuggestion(
  id: 'scored-id',
  title: 'Dreams',
  artist: 'Fleetwood Mac',
  year: 1977,
);

class SearchFake implements SongSearchRepository {
  final queries = <String>[];
  final results = <Completer<List<SongSuggestion>>>[];
  final aborted = <int>[];
  @override
  Future<List<SongSuggestion>> search(
    String query, {
    required Future<void> abort,
  }) {
    final index = queries.length;
    queries.add(query);
    abort.then((_) => aborted.add(index));
    final result = Completer<List<SongSuggestion>>();
    results.add(result);
    return result
        .future; // Deliberately ignores abort: stale-response protection is independent.
  }
}

class AbortRecorder extends http.BaseClient {
  bool cancelled = false;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    expect(request, isA<http.AbortableRequest>());
    await (request as http.AbortableRequest).abortTrigger;
    cancelled = true;
    throw http.RequestAbortedException(request.url);
  }
}

void main() {
  test(
    'Unicode letters count; punctuation cannot trigger suggestions or false miss',
    () {
      expect(songQueryCharacters('Björk'), 5);
      expect(songQueryCharacters(' — 🎵 '), 0);
      expect(songQueryCharacters('愛 2'), 2);
    },
  );
  testWidgets(
    '180ms debounce; query change cancels and ignores racing old results',
    (t) async {
      final r = SearchFake();
      final s = SongSearchCubit(r);
      addTearDown(s.close);
      s.updateQuery('Bohemian Rhapsody');
      await t.pump(const Duration(milliseconds: 179));
      expect(r.queries, isEmpty);
      await t.pump(const Duration(milliseconds: 1));
      expect(r.queries, ['Bohemian Rhapsody']);
      s.updateQuery('Dreams');
      await t.pump();
      await t.pump();
      expect(r.aborted, [0]);
      expect(s.state.results, isEmpty);
      expect(s.state.status, SongSearchStatus.pending);
      r.results[0].complete([queen]);
      await t.pump();
      await t.pump();
      expect(s.state.results, isEmpty);
      await t.pump(const Duration(milliseconds: 180));
      r.results[1].complete([dreams]);
      await t.pump();
      await t.pump();
      expect(s.state.results, [dreams]);
      expect(s.confirm(queen), false);
      expect(s.confirm(dreams), true);
      s.updateQuery(dreams.label);
      expect(s.state.confirmed, dreams);
      s.updateQuery('Dreams — another artist');
      expect(s.state.confirmed, isNull);
      expect(s.state.results, isEmpty);
      s.updateQuery('');
    },
  );
  testWidgets('empty, pending and unavailable are distinct; disposal cancels', (
    t,
  ) async {
    final r = SearchFake();
    final c = SongSearchCubit(r);
    c.updateQuery('Unknown');
    await t.pump(const Duration(milliseconds: 180));
    r.results[0].complete([]);
    await t.pump();
    await t.pump();
    expect(c.state.status, SongSearchStatus.success);
    c.updateQuery('Different');
    expect(c.state.status, SongSearchStatus.pending);
    await t.pump(const Duration(milliseconds: 180));
    r.results[1].completeError(Exception('private transport detail'));
    await t.pump();
    await t.pump();
    expect(c.state.status, SongSearchStatus.error);
    c.updateQuery('Pending');
    await t.pump(const Duration(milliseconds: 180));
    final closed = c.close();
    await t.pump();
    await closed;
    await t.pump();
    expect(r.aborted, contains(2));
    r.results[2].complete([queen]);
    await t.pump();
    await t.pump();
  });
  test(
    'public transport keeps IDs opaque/null years and sends no credentials',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/songs/search');
        expect(request.url.queryParameters['q'], 'Love — Lana');
        expect(request.headers.containsKey('authorization'), false);
        expect(request.headers.containsKey('apikey'), false);
        expect(request.headers.containsKey('x-musicdna-experience'), false);
        return http.Response(
          '{"ok":true,"results":[{"id":"not-a-scored-song-id","title":"Love","artist":"Lana Del Rey","year":null}]}',
          200,
        );
      });
      addTearDown(client.close);
      final r = HttpSongSearchRepository(
        baseUri: Uri.parse('https://www.musicdna.fm'),
        client: client,
      );
      final values = await r.search(
        'Love — Lana',
        abort: Completer<void>().future,
      );
      expect(values.single.id, 'not-a-scored-song-id');
      expect(values.single.year, isNull);
    },
  );
  test('public request carries a working transport abort signal', () async {
    final client = AbortRecorder(), stop = Completer<void>();
    addTearDown(client.close);
    final repo = HttpSongSearchRepository(
      baseUri: Uri.parse('https://example.invalid'),
      client: client,
    );
    final request = repo.search('Dreams', abort: stop.future);
    final checked = expectLater(request, throwsA(isA<SongSearchUnavailable>()));
    stop.complete();
    await checked;
    expect(client.cancelled, true);
  });
  for (final response in [
    http.Response('server details', 500),
    http.Response('{"ok":false,"results":[]}', 200),
    http.Response(
      '{"ok":true,"results":[{"id":"id","title":"X","artist":"Y","year":"1990"}]}',
      200,
    ),
    http.Response('x' * 33000, 200),
  ]) {
    test(
      'failed or malformed response never becomes a healthy empty result ${response.body.length}',
      () async {
        final client = MockClient((_) async => response);
        addTearDown(client.close);
        final r = HttpSongSearchRepository(
          baseUri: Uri.parse('https://example.invalid'),
          client: client,
        );
        await expectLater(
          r.search('Dreams', abort: Completer<void>().future),
          throwsA(isA<SongSearchUnavailable>()),
        );
      },
    );
  }
  Future<TextEditingController> mount(
    WidgetTester t,
    SearchFake r, {
    double scale = 1,
    VoidCallback? submit,
  }) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: ListView(
              children: [
                Form(
                  child: OpeningSongField(
                    controller: controller,
                    enabled: true,
                    hint: 'Song',
                    onSubmit: submit ?? () {},
                    repository: r,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets(
    'selection confirms exact text/year; editing clears; no miss while loading',
    (t) async {
      final r = SearchFake();
      final controller = await mount(t, r);
      await t.tap(find.byType(TextFormField));
      await t.enterText(find.byType(TextFormField), 'Dreams');
      await t.pump();
      await t.pump();
      expect(find.textContaining('Not in my crates'), findsNothing);
      await t.pump(const Duration(milliseconds: 180));
      r.results[0].complete([dreams]);
      await t.pump();
      await t.pump();
      expect(find.text('Which one?'), findsOneWidget);
      expect(t.getSize(find.byType(ListTile)).height, greaterThanOrEqualTo(44));
      await t.tap(find.text(dreams.label));
      await t.pump();
      await t.pump();
      expect(controller.text, dreams.label);
      expect(
        find.text('✓ Got it: Dreams — Fleetwood Mac, 1977'),
        findsOneWidget,
      );
      await t.enterText(find.byType(TextFormField), 'Different');
      await t.pump();
      await t.pump();
      expect(find.textContaining('✓ Got it:'), findsNothing);
    },
  );
  testWidgets(
    'null year hidden and free text remains submittable during failure',
    (t) async {
      final r = SearchFake();
      String? submitted;
      late TextEditingController controller;
      controller = await mount(t, r, submit: () => submitted = controller.text);
      await t.enterText(find.byType(TextFormField), 'Queen');
      await t.pump(const Duration(milliseconds: 180));
      r.results[0].complete([queen]);
      await t.pump();
      await t.pump();
      await t.tap(find.text(queen.label));
      await t.pump();
      await t.pump();
      expect(find.text('✓ Got it: Bohemian Rhapsody — Queen'), findsOneWidget);
      expect(find.textContaining('null'), findsNothing);
      await t.enterText(find.byType(TextFormField), 'An unknown song');
      await t.pump(const Duration(milliseconds: 180));
      r.results[1].completeError(Exception('AuthApiException(secret)'));
      await t.pump();
      await t.pump();
      expect(find.textContaining('search is unavailable'), findsOneWidget);
      expect(find.textContaining('Not in my crates'), findsNothing);
      await t.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, 'An unknown song');
    },
  );
  testWidgets(
    'keyboard selection cannot choose old Queen after changing to Dreams',
    (t) async {
      final r = SearchFake();
      final controller = await mount(t, r);
      await t.enterText(find.byType(TextFormField), 'Queen');
      await t.pump(const Duration(milliseconds: 180));
      r.results[0].complete([queen]);
      await t.pump();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.enterText(find.byType(TextFormField), 'Dreams');
      await t.pump();
      await t.pump();
      expect(find.text(queen.label), findsNothing);
      await t.pump(const Duration(milliseconds: 180));
      r.results[1].complete([dreams]);
      await t.pump();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      await t.pump();
      expect(controller.text, dreams.label);
    },
  );
  testWidgets(
    'five suggestions fit a small screen at large text with scrolling',
    (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final r = SearchFake();
      await mount(t, r, scale: 1.7);
      await t.enterText(find.byType(TextFormField), 'Artist');
      await t.pump(const Duration(milliseconds: 180));
      r.results[0].complete(
        List.generate(
          5,
          (i) => SongSuggestion(
            id: 'id$i',
            title: 'A long recording title number $i',
            artist: 'An artist with a long name',
          ),
        ),
      );
      await t.pump();
      await t.pump();
      expect(t.takeException(), isNull);
      expect(find.byType(ListTile), findsNWidgets(5));
    },
  );
}
