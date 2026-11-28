import 'package:flutter/material.dart';
import 'package:mono_nui/l10n/generated/app_localizations.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final _query = TextEditingController();
  bool _showDirectory = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final strings = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        final narrow = constraints.maxWidth < 700;
        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                strings.helpCenter,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IconButton(
                  tooltip: strings.helpHome,
                  onPressed: () => setState(() => _showDirectory = false),
                  icon: const Icon(Icons.home_outlined),
                ),
                IconButton(
                  tooltip: strings.helpPrevious,
                  onPressed: null,
                  icon: const Icon(Icons.arrow_back),
                ),
                IconButton(
                  tooltip: strings.helpNext,
                  onPressed: null,
                  icon: const Icon(Icons.arrow_forward),
                ),
                if (narrow)
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showDirectory = !_showDirectory),
                    icon: Icon(
                      _showDirectory ? Icons.article_outlined : Icons.list,
                    ),
                    label: Text(
                      _showDirectory
                          ? strings.helpReadArticle
                          : strings.helpContents,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _query,
              decoration: InputDecoration(
                labelText: strings.helpSearch,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              onChanged: (_) => setState(() => _showDirectory = true),
            ),
            const SizedBox(height: 12),
          ],
        );
        final article = [
          Text(strings.helpHome, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(strings.helpPlaceholder),
        ];
        final directory = _directory(strings);
        if (narrow) {
          return ListView(
            key: const ValueKey('help-single-pane'),
            padding: const EdgeInsets.all(16),
            children: [header, ...(_showDirectory ? directory : article)],
          );
        }

        final content = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 240,
              child: ListView(
                key: const ValueKey('help-directory'),
                children: directory,
              ),
            ),
            const VerticalDivider(width: 24),
            Expanded(
              child: ListView(
                key: const ValueKey('help-article'),
                children: article,
              ),
            ),
          ],
        );

        if (constraints.maxHeight < 320) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                header,
                SizedBox(height: 220, child: content),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(child: content),
            ],
          ),
        );
      },
    ),
  );

  List<Widget> _directory(AppLocalizations strings) {
    final query = _query.text.trim().toLowerCase();
    final found =
        strings.helpHome.toLowerCase().contains(query) ||
        strings.helpPlaceholder.toLowerCase().contains(query);
    return [
      if (found)
        ListTile(
          dense: true,
          selected: true,
          title: Text(strings.helpHome),
          onTap: () => setState(() => _showDirectory = false),
        )
      else ...[
        Text(strings.helpNoResults),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => setState(_query.clear),
            child: Text(strings.helpBackToContents),
          ),
        ),
      ],
    ];
  }
}
