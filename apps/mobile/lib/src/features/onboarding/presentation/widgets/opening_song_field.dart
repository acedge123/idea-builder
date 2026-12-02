import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/song_search.dart';
import '../cubit/song_search_cubit.dart';

class OpeningSongField extends StatefulWidget {
  const OpeningSongField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.hint,
    required this.onSubmit,
    this.repository,
  });
  final TextEditingController controller;
  final bool enabled;
  final String hint;
  final VoidCallback onSubmit;
  final SongSearchRepository? repository;
  @override
  State<OpeningSongField> createState() => _OpeningSongFieldState();
}

class _OpeningSongFieldState extends State<OpeningSongField> {
  final _focus = FocusNode();
  SongSearchCubit? _search;
  bool _open = true;
  int _active = -1;
  @override
  void initState() {
    super.initState();
    if (widget.repository != null) {
      _search = SongSearchCubit(widget.repository!);
    }
    widget.controller.addListener(_changed);
    _focus.addListener(_focused);
  }

  void _focused() {
    if (mounted) setState(() => _open = _focus.hasFocus);
  }

  void _changed() {
    _active = -1;
    _search?.updateQuery(widget.controller.text);
  }

  void _choose(SongSuggestion value) {
    if (!widget.enabled || !_search!.confirm(value)) return;
    widget.controller.value = TextEditingValue(
      text: value.label,
      selection: TextSelection.collapsed(offset: value.label.length),
    );
    setState(() {
      _open = false;
      _active = -1;
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.removeListener(_focused);
    _focus.dispose();
    _search?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _search == null
      ? _content(context, const SongSearchState())
      : BlocBuilder<SongSearchCubit, SongSearchState>(
          bloc: _search,
          builder: _content,
        );

  Widget _content(BuildContext context, SongSearchState state) {
    final current = state.query == widget.controller.text.trim();
    final results = current && state.confirmed == null
        ? state.results
        : const <SongSuggestion>[];
    final show = widget.enabled && _open && results.isNotEmpty;
    final hintStyle = Theme.of(context).textTheme.bodySmall;
    void submit() {
      if (show && _active >= 0 && _active < results.length) {
        _choose(results[_active]);
      } else {
        widget.onSubmit();
      }
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): submit,
        const SingleActivator(LogicalKeyboardKey.numpadEnter): submit,
      },
      child: Focus(
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent) return KeyEventResult.ignored;
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            setState(() => _open = false);
            return KeyEventResult.handled;
          }
          if (show &&
              (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                  event.logicalKey == LogicalKeyboardKey.arrowUp)) {
            setState(
              () => _active =
                  (_active +
                          (event.logicalKey == LogicalKeyboardKey.arrowDown
                              ? 1
                              : -1))
                      .clamp(-1, results.length - 1),
            );
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              textInputAction: TextInputAction.done,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(color: AppTheme.foreground),
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: false,
                contentPadding: EdgeInsets.zero,
                hintStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.mutedForeground.withValues(alpha: 0.35),
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.ember),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.ember, width: 2),
                ),
              ),
              validator: (value) =>
                  value?.trim().isEmpty != false ? 'Name a song first.' : null,
              onFieldSubmitted: (_) => submit(),
              onChanged: (_) => setState(() => _open = true),
              onTap: () => setState(() => _open = true),
            ),
            if (current && state.confirmed != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '✓ Got it: ${state.confirmed!.label}${state.confirmed!.year == null ? '' : ', ${state.confirmed!.year}'}',
                  style: hintStyle,
                ),
              ),
            if (show)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text('Which one?'),
                    ),
                    for (var i = 0; i < results.length; i++)
                      ListTile(
                        minTileHeight: 48,
                        selected: _active == i,
                        title: Text(results[i].label),
                        trailing: results[i].year == null
                            ? null
                            : Text('${results[i].year}'),
                        onTap: () => _choose(results[i]),
                      ),
                  ],
                ),
              ),
            if (widget.enabled &&
                _open &&
                current &&
                state.confirmed == null &&
                state.status == SongSearchStatus.success &&
                results.isEmpty &&
                songQueryCharacters(state.query) >= 4)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Not in my crates yet — I'll take it as typed. Add the artist so I get it right.",
                  style: hintStyle,
                ),
              ),
            if (widget.enabled &&
                _open &&
                current &&
                state.status == SongSearchStatus.error)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Song search is unavailable — I'll take it as typed. Add the artist so I get it right.",
                  style: hintStyle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
