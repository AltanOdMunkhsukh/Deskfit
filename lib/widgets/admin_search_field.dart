import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../theme.dart';

/// Search box used at the top of the admin pages.
/// Calls [onChanged] with the trimmed, lower-cased query.
class AdminSearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const AdminSearchField({super.key, required this.hint, required this.onChanged});

  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

class _AdminSearchFieldState extends State<AdminSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String value) {
    setState(() {});
    widget.onChanged(value.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _controller,
        onChanged: _changed,
        textInputAction: TextInputAction.search,
        decoration: deskInput(widget.hint).copyWith(
          prefixIcon: const Icon(Icons.search, color: Ds.muted),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: S.t('clear_search'),
                  onPressed: () {
                    _controller.clear();
                    _changed('');
                  },
                  icon: const Icon(Icons.close),
                ),
        ),
      );
}

/// True when every word of [query] appears somewhere in [fields].
bool adminMatches(String query, Iterable<Object?> fields) {
  if (query.isEmpty) return true;
  final haystack = fields.where((f) => f != null).map((f) => '$f'.toLowerCase()).join(' ');
  return query.split(RegExp(r'\s+')).every(haystack.contains);
}
