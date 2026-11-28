import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mono_nui/l10n/generated/app_localizations.dart';
import 'package:mono_nui/shared/widgets/module_page.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.desktop});

  final bool desktop;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static final _repository = Uri.https('github.com', '/Heyairu/MonoNui');
  static final _issues = _repository.replace(
    path: '${_repository.path}/issues',
  );
  int _tip = 0;

  Future<void> _openLink(Uri link) async {
    final opened = await launchUrl(
      link,
      mode: LaunchMode.externalApplication,
    ).onError<Exception>((_, _) => false);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.linkUnavailable)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tips = [
      if (widget.desktop) strings.homeNavigationTip,
      strings.homeAppearanceTip,
      if (widget.desktop) strings.homeRibbonTip,
    ];

    return ModulePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _WelcomeGreeting(),
          const SizedBox(height: 32),
          _HomeCard(
            icon: Icons.format_list_bulleted,
            title: strings.homeStart,
            children: [
              Tooltip(
                message: strings.fileActionUnavailable,
                child: _StartAction(
                  icon: Icons.create_outlined,
                  label: strings.homeNewProject,
                ),
              ),
              Tooltip(
                message: strings.fileActionUnavailable,
                child: _StartAction(
                  icon: Icons.folder_open,
                  label: strings.fileOpen,
                ),
              ),
              _StartAction(
                icon: Icons.code,
                label: strings.homeRepository,
                onPressed: () => _openLink(_repository),
              ),
              const Divider(height: 24),
              _StartAction(
                icon: Icons.feedback_rounded,
                label: strings.homeFeedback,
                onPressed: () => _openLink(_issues),
              ),
            ],
          ),
          _HomeCard(
            icon: Icons.info_outline,
            title: strings.homeTip,
            onTap: tips.length > 1
                ? () => setState(() => _tip = (_tip + 1) % tips.length)
                : null,
            actionLabel: strings.homeNextTip,
            children: [
              Text(tips[_tip % tips.length], style: theme.textTheme.labelLarge),
            ],
          ),
          _HomeCard(
            icon: Icons.folder,
            title: strings.homeRecent,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_outlined,
                      size: 32,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.homeEmptyRecent,
                      style: theme.textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.homeRecentDescription,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
          _HomeCard(
            icon: Icons.person_outline,
            title: strings.homeNameGenerator,
            children: [Text(strings.featurePending)],
          ),
          _HomeCard(
            icon: Icons.sync_alt_outlined,
            title: strings.settingsSync,
            children: [Text(strings.featurePending)],
          ),
        ],
      ),
    );
  }
}

class _WelcomeGreeting extends StatefulWidget {
  const _WelcomeGreeting();

  @override
  State<_WelcomeGreeting> createState() => _WelcomeGreetingState();
}

class _WelcomeGreetingState extends State<_WelcomeGreeting> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final greeting = switch (DateTime.now().hour) {
      >= 5 && < 12 => strings.welcomeMorning,
      >= 12 && < 17 => strings.welcomeAfternoon,
      >= 17 && < 22 => strings.welcomeEvening,
      _ => strings.welcomeNight,
    };
    return Semantics(
      header: true,
      child: Text.rich(
        key: const ValueKey('welcome-greeting'),
        TextSpan(
          text: '$greeting\n',
          children: [
            TextSpan(
              text: strings.welcomeUser,
              style: theme.textTheme.headlineLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        style: theme.textTheme.headlineMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w200,
          height: 1.3,
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.title,
    required this.children,
    this.onTap,
    this.actionLabel,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final contents = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModuleHeading(icon: icon, title: title, small: true),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.all(4),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? contents
          : Tooltip(
              message: actionLabel!,
              child: InkWell(onTap: onTap, child: contents),
            ),
    );
  }
}

class _StartAction extends StatelessWidget {
  const _StartAction({required this.icon, required this.label, this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      textStyle: Theme.of(context).textTheme.labelSmall,
    ),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 4),
        Flexible(child: Text(label)),
      ],
    ),
  );
}
