import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n/app_localizations.dart';
import 'widgets/app_content_width.dart';

typedef AppVersionLoader = Future<String> Function();

enum LanguagePreferenceError { loadFailed, unsupported, saveFailed }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.locale,
    required this.isLoading,
    required this.isSaving,
    required this.error,
    required this.errorDetails,
    required this.onSelectLocale,
    required this.onRetry,
    required this.loadAppVersion,
  });

  final Locale locale;
  final bool isLoading;
  final bool isSaving;
  final LanguagePreferenceError? error;
  final String? errorDetails;
  final Future<void> Function(Locale) onSelectLocale;
  final VoidCallback onRetry;
  final AppVersionLoader loadAppVersion;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _appVersion;
  bool _isLoadingVersion = true;
  bool _versionLoadFailed = false;
  bool _showDeveloperInformation = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAppVersion());
  }

  Future<void> _loadAppVersion() async {
    setState(() {
      _isLoadingVersion = true;
      _versionLoadFailed = false;
    });

    try {
      final version = await widget.loadAppVersion();
      if (!mounted) return;
      setState(() {
        _appVersion = version;
        _isLoadingVersion = false;
      });
    } on PlatformException {
      _setVersionUnavailable();
    } on MissingPluginException {
      _setVersionUnavailable();
    } on StateError {
      _setVersionUnavailable();
    }
  }

  void _setVersionUnavailable() {
    if (!mounted) return;
    setState(() {
      _versionLoadFailed = true;
      _isLoadingVersion = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showDeveloperInformation,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showDeveloperInformation) {
          setState(() => _showDeveloperInformation = false);
        }
      },
      child: _showDeveloperInformation
          ? _DeveloperInformationPage(
              onBack: () => setState(() => _showDeveloperInformation = false),
            )
          : _buildSettingsPage(context),
    );
  }

  Widget _buildSettingsPage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languages = [
      (const Locale('en'), l10n.languageEnglish),
      (const Locale('om'), l10n.languageOromo),
      (const Locale('am'), l10n.languageAmharic),
    ];
    final errorMessage = switch (widget.error) {
      LanguagePreferenceError.loadFailed =>
        l10n.couldNotLoadLanguage(widget.errorDetails ?? ''),
      LanguagePreferenceError.unsupported =>
        l10n.unsupportedLanguage(widget.errorDetails ?? ''),
      LanguagePreferenceError.saveFailed =>
        l10n.couldNotSaveLanguage(widget.errorDetails ?? ''),
      null => null,
    };

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF07543D), Color(0xFF062F24)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: AppContentWidth(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              Text(
                l10n.settings,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 18),
              _ApplicationCard(
                appVersion: _appVersion,
                isLoadingVersion: _isLoadingVersion,
                versionLoadFailed: _versionLoadFailed,
                onRetryVersion: () => unawaited(_loadAppVersion()),
              ),
              const SizedBox(height: 14),
              _SettingsCard(
                icon: Icons.language_rounded,
                title: l10n.language,
                subtitle: l10n.settingsLanguageDescription,
                footer: _LanguagePreferenceStatus(
                  isLoading: widget.isLoading,
                  isSaving: widget.isSaving,
                  errorMessage: errorMessage,
                  onRetry: widget.onRetry,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Locale>(
                    value: widget.locale,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF0B4935),
                    iconEnabledColor: const Color(0xFFFFD35A),
                    style: const TextStyle(color: Colors.white),
                    onChanged: widget.isLoading || widget.isSaving
                        ? null
                        : (selectedLocale) {
                            if (selectedLocale != null) {
                              unawaited(widget.onSelectLocale(selectedLocale));
                            }
                          },
                    items: [
                      for (final (languageLocale, name) in languages)
                        DropdownMenuItem(
                          value: languageLocale,
                          child: Text(name),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _SettingsOption(
                icon: Icons.code_rounded,
                title: l10n.developer,
                subtitle: l10n.developerSubtitle,
                onTap: () => setState(() => _showDeveloperInformation = true),
              ),
              _SettingsOption(
                icon: Icons.info_rounded,
                title: l10n.about,
                subtitle: l10n.aboutSubtitle,
                onTap: () => _openInformationPage(
                  context,
                  title: l10n.aboutPageTitle,
                  icon: Icons.info_rounded,
                  description: l10n.aboutApplicationDescription,
                ),
              ),
              _SettingsOption(
                icon: Icons.apps_rounded,
                title: l10n.otherApps,
                subtitle: l10n.otherAppsSubtitle,
                onTap: () => _openInformationPage(
                  context,
                  title: l10n.otherAppsPageTitle,
                  icon: Icons.apps_rounded,
                  description: l10n.otherAppsEmpty,
                ),
              ),
              _SettingsOption(
                icon: Icons.power_settings_new_rounded,
                title: l10n.exit,
                subtitle: l10n.exitSubtitle,
                onTap: () => _confirmExit(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInformationPage(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String description,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _InformationPage(
          title: title,
          icon: icon,
          description: description,
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.exitConfirmationTitle),
        content: Text(l10n.exitConfirmationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.exitAction),
          ),
        ],
      ),
    );
    if (shouldExit == true && context.mounted) {
      await SystemNavigator.pop();
    }
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.appVersion,
    required this.isLoadingVersion,
    required this.versionLoadFailed,
    required this.onRetryVersion,
  });

  final String? appVersion;
  final bool isLoadingVersion;
  final bool versionLoadFailed;
  final VoidCallback onRetryVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      color: const Color(0xFF0A6448),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFFFC83D), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/sheikh_abdulkariim.jpg',
                key: const ValueKey('settings-app-image'),
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                semanticLabel: l10n.speakerSemanticLabel,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAAWAA SHE ABDULKARIIM',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (isLoadingVersion)
                    const SizedBox(
                      width: 100,
                      child: LinearProgressIndicator(
                        color: Color(0xFFFFD35A),
                        minHeight: 2,
                      ),
                    )
                  else if (versionLoadFailed || appVersion == null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.versionUnavailable,
                            style: const TextStyle(color: Color(0xFFFFD35A)),
                          ),
                        ),
                        TextButton(
                          onPressed: onRetryVersion,
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  else
                    Text(
                      l10n.settingsVersion(appVersion!),
                      style: const TextStyle(color: Color(0xFFFFD35A)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF125B43),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: const Color(0xFFFFD35A).withValues(alpha: .3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          children: [
            Row(
              children: [
                _GoldIcon(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFD8E6DE),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 52, top: 4),
              child: child,
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

class _SettingsOption extends StatelessWidget {
  const _SettingsOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF125B43),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: const Color(0xFFFFD35A).withValues(alpha: .3)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: _GoldIcon(icon: icon),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFFD8E6DE)),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: Color(0xFFFFD35A),
          size: 30,
        ),
      ),
    );
  }
}

class _GoldIcon extends StatelessWidget {
  const _GoldIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF063A2B),
        border:
            Border.all(color: const Color(0xFFFFD35A).withValues(alpha: .5)),
      ),
      child: Icon(icon, color: const Color(0xFFFFD35A), size: 25),
    );
  }
}

class _LanguagePreferenceStatus extends StatelessWidget {
  const _LanguagePreferenceStatus({
    required this.isLoading,
    required this.isSaving,
    required this.errorMessage,
    required this.onRetry,
  });

  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (isLoading || isSaving) {
      return const Padding(
        padding: EdgeInsets.only(left: 52, top: 8, bottom: 4),
        child: LinearProgressIndicator(
          color: Color(0xFFFFD35A),
          minHeight: 2,
        ),
      );
    }
    if (errorMessage == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 52, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              errorMessage!,
              style: const TextStyle(color: Color(0xFFFFC1B5), fontSize: 12),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

class _InformationPage extends StatelessWidget {
  const _InformationPage({
    required this.title,
    required this.icon,
    required this.description,
  });

  final String title;
  final IconData icon;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: AppContentWidth(
          maxWidth: 560,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 48,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeveloperInformationPage extends StatelessWidget {
  const _DeveloperInformationPage({required this.onBack});

  final VoidCallback onBack;

  static const _socialLinks = [
    _SocialLink(
      name: 'Telegram',
      url: 'https://t.me/letuscreating',
      icon: Icons.send_rounded,
      color: Color(0xFF229ED9),
    ),
    _SocialLink(
      name: 'Email',
      url: 'mailto:Muazhuseen08@gmail.com',
      icon: Icons.email_rounded,
      color: Color(0xFFD8A928),
    ),
    _SocialLink(
      name: 'Facebook',
      url: 'https://www.facebook.com/muazuu.huseen',
      icon: Icons.facebook,
      color: Color(0xFF1877F2),
    ),
    _SocialLink(
      name: 'YouTube',
      url: 'https://youtube.com/@muaz-kan-oro?si=fRd1EL4BSEhxc78i',
      icon: Icons.play_arrow_rounded,
      color: Color(0xFFFF0000),
    ),
    _SocialLink(
      name: 'GitHub',
      url: 'https://github.com/muazhusen-said',
      icon: Icons.code_rounded,
      color: Color(0xFF171717),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF064B36),
        foregroundColor: const Color(0xFFFFD35A),
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('DAAWAA SHE ABDULKARIIM'),
        ),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          color: const Color(0xFFFFD35A),
          fontWeight: FontWeight.w700,
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFFFC83D)),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const reservedNavigationHeight = 88.0;
          final availableHeight =
              (constraints.maxHeight - reservedNavigationHeight)
                  .clamp(0.0, double.infinity);
          final photoHeight = (availableHeight * 0.36).clamp(140.0, 208.0);

          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF07543D), Color(0xFF063321)],
              ),
            ),
            child: SafeArea(
              bottom: true,
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: reservedNavigationHeight,
                ),
                child: AppContentWidth(
                  maxWidth: 640,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Muaz Husen',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontFamily: 'serif',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const _ProfileDivider(),
                        const SizedBox(height: 8),
                        Center(
                          child: Container(
                            width: photoHeight * 0.75,
                            height: photoHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFFFC83D),
                                width: 2.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(21),
                              child: Image.asset(
                                'assets/images/developer_photo.png',
                                key: const ValueKey('developer-profile-photo'),
                                fit: BoxFit.cover,
                                semanticLabel: 'Muaz Husen',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final socialLink in _socialLinks)
                              Tooltip(
                                message: socialLink.name,
                                child: IconButton(
                                  onPressed: () => unawaited(
                                    _openSocialLink(context, socialLink),
                                  ),
                                  style: IconButton.styleFrom(
                                    fixedSize: const Size(46, 46),
                                    backgroundColor: socialLink.color,
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Color(0xFFFFC83D),
                                      width: 1,
                                    ),
                                    shape: const CircleBorder(),
                                  ),
                                  icon: Icon(socialLink.icon, size: 24),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Card(
                          color: const Color(0xFF064B36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(
                              color: Color(0xFFFFC83D),
                              width: 1.5,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.code_rounded,
                                  color: Color(0xFFFFC83D),
                                  size: 34,
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 1.5,
                                  height: 50,
                                  color: const Color(0xFFFFC83D),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Mobile App and Full-Stack Developer',
                                        style: TextStyle(
                                          color: Color(0xFFFFD35A),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'BSc Information System at Haramaya University',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openSocialLink(
    BuildContext context,
    _SocialLink socialLink,
  ) async {
    try {
      final launched = await launchUrl(
        Uri.parse(socialLink.url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showLinkError(context);
    } on PlatformException {
      if (context.mounted) _showLinkError(context);
    }
  }

  void _showLinkError(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.couldNotOpenLink)),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFC83D);
    return const Row(
      children: [
        Expanded(child: Divider(color: gold, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.auto_awesome_rounded, color: gold, size: 22),
        ),
        Expanded(child: Divider(color: gold, thickness: 1)),
      ],
    );
  }
}

class _SocialLink {
  const _SocialLink({
    required this.name,
    required this.url,
    required this.icon,
    required this.color,
  });

  final String name;
  final String url;
  final IconData icon;
  final Color color;
}
