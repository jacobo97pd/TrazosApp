import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../social/social_providers.dart';

// Páginas legales (Firebase Hosting).
const _kTermsUrl = 'https://trazos-database.web.app/terms.html';
const _kPrivacyUrl = 'https://trazos-database.web.app/privacy.html';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _version = '';
  bool _clearing = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = '${info.version} (${info.buildNumber})');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openUrl(String url) async {
    final l = AppLocalizations.of(context);
    final ok =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) _snack(l.cantOpenLink);
  }

  Future<void> _clearCache() async {
    final l = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l.settingsClearCacheDialogTitle),
        content: Text(l.settingsClearCacheDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.settingsClearAction),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _clearing = true);
    try {
      // Caché en memoria de Flutter + caché en disco de imágenes de red.
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      await CachedNetworkImage.evictFromCache('');
      await DefaultCacheManager().emptyCache();
      _snack(l.settingsCacheClearedMessage);
    } catch (e) {
      _snack(l.settingsClearCacheError(e.toString()));
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final email = FirebaseAuth.instance.currentUser?.email;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          if (email != null && email.isNotEmpty) ...[
            _SectionHeader(l.settingsAccountSection),
            _SettingsTile(
              icon: Icons.email_outlined,
              title: l.settingsEmailTitle,
              subtitle: email,
            ),
          ],
          _SectionHeader(l.settingsPrivacySection),
          _PrivateAccountTile(),
          _SectionHeader(l.settingsApplicationSection),
          _SettingsTile(
            icon: Icons.cleaning_services_outlined,
            title: l.settingsClearCacheTitle,
            subtitle: l.settingsClearCacheSubtitle,
            trailing: _clearing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textSecondary),
            onTap: _clearing ? null : _clearCache,
          ),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: l.settingsVersionTitle,
            subtitle: _version.isEmpty ? l.loadingPlaceholder : _version,
          ),
          _SectionHeader(l.settingsLegalSection),
          _SettingsTile(
            icon: Icons.description_outlined,
            title: l.settingsTermsOfServiceTitle,
            trailing: const Icon(Icons.open_in_new_rounded,
                size: 18, color: AppColors.textSecondary),
            onTap: () => _openUrl(_kTermsUrl),
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l.settingsPrivacyPolicyTitle,
            trailing: const Icon(Icons.open_in_new_rounded,
                size: 18, color: AppColors.textSecondary),
            onTap: () => _openUrl(_kPrivacyUrl),
          ),
        ],
      ),
    );
  }
}

class _PrivateAccountTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isPrivate =
        ref.watch(socialPrivacyProvider).valueOrNull?.private ?? false;
    return SwitchListTile(
      secondary: const Icon(Icons.lock_outline_rounded,
          color: AppColors.textSecondary),
      title:
          Text(l.settingsPrivateAccountTitle, style: AppTextStyles.bodyLarge),
      subtitle: Text(
        l.settingsPrivateAccountSubtitle,
        style: AppTextStyles.caption,
      ),
      activeThumbColor: AppColors.accent,
      value: isPrivate,
      onChanged: (v) => ref.read(connectionControllerProvider).setPrivate(v),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(title.toUpperCase(),
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.2,
          )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: AppTextStyles.bodyLarge),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.caption)
          : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
