import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yakku/core/constants/api_constants.dart';
import 'package:yakku/core/network/dio_error_mapper.dart';
import 'package:yakku/core/storage/account_settings_store.dart';
import 'package:yakku/core/theme/yakku_palette.dart';
import 'package:yakku/presentation/app_scope.dart';
import 'package:yakku/presentation/screens/profile/blocked_users_screen.dart';
import 'package:yakku/presentation/screens/profile/delete_account_screen.dart';
import 'package:yakku/presentation/screens/profile/payment_history_screen.dart';
import 'package:yakku/presentation/widgets/app_alert.dart';
import 'package:yakku/presentation/widgets/app_toast.dart';
import 'package:yakku/presentation/widgets/yakku_screen_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// "Let people I answer ask me back": an account setting kept on the server,
  /// independent of the device's push switch.
  bool _allowAskBack = true;
  bool _askBackReady = false;
  bool _askBackUpdating = false;

  /// Account permission "WhatsApp messages" (off by default).
  /// The row stays off the Privacy list until this is turned on.
  static final _showWhatsAppMessages = false;
  bool _whatsApp = false;
  bool _whatsAppUpdating = false;

  /// Whether push is switched on for THIS device (the server's per-installation
  /// `isPushAllowed`; off until this device has been granted the permission).
  bool _pushAllowed = false;
  bool _pushReady = false;
  bool _pushUpdating = false;

  String? _version;

  /// The device copy both switches are read from.
  final _localSettings = AccountSettingsStore();

  @override
  void initState() {
    super.initState();
    _loadVersion();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAskBack();
      _loadPushSetting();
    });
  }

  /// Shows the value saved on this device. Only when none is saved yet (first
  /// time) is the server asked, and its answer is saved for next time.
  Future<void> _loadAskBack() async {
    try {
      final savedAskBack = await _localSettings.readAllowAskBack();
      final savedWhatsApp = await _localSettings.readWhatsApp();
      if (!mounted) return;
      if (savedAskBack != null && savedWhatsApp != null) {
        setState(() {
          _allowAskBack = savedAskBack;
          _whatsApp = savedWhatsApp;
          _askBackReady = true;
        });
        return;
      }

      final permissions = await AppScope.of(
        context,
      ).userRemote.getPermissions();
      await _localSettings.savePermissions(permissions);
      if (!mounted) return;
      setState(() {
        _allowAskBack = permissions.allowAskBack;
        _whatsApp = permissions.whatsApp;
        _askBackReady = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _askBackReady = true);
      _showError(error, fallback: 'Could not load your settings');
    }
  }

  Future<void> _setAllowAskBack(bool value) async {
    if (_askBackUpdating) return;
    final previous = _allowAskBack;
    setState(() {
      _allowAskBack = value;
      _askBackUpdating = true;
    });
    try {
      final permissions = await AppScope.of(
        context,
      ).userRemote.updatePermissions(allowAskBack: value);
      await _localSettings.saveAllowAskBack(permissions.allowAskBack);
      if (!mounted) return;
      setState(() {
        _allowAskBack = permissions.allowAskBack;
        _askBackUpdating = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _allowAskBack = previous;
        _askBackUpdating = false;
      });
      _showError(error, fallback: 'Could not update your setting');
    }
  }

  Future<void> _setWhatsApp(bool value) async {
    if (_whatsAppUpdating) return;
    final previous = _whatsApp;
    setState(() {
      _whatsApp = value;
      _whatsAppUpdating = true;
    });
    try {
      final permissions = await AppScope.of(
        context,
      ).userRemote.updatePermissions(whatsApp: value);
      await _localSettings.saveWhatsApp(permissions.whatsApp);
      if (!mounted) return;
      setState(() {
        _whatsApp = permissions.whatsApp;
        _whatsAppUpdating = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _whatsApp = previous;
        _whatsAppUpdating = false;
      });
      _showError(error, fallback: 'Could not update your setting');
    }
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {}
  }

  /// Same rule as [_loadAskBack]: the device copy first, the server only once.
  Future<void> _loadPushSetting() async {
    try {
      final saved = await _localSettings.readPushAllowed();
      if (!mounted) return;
      if (saved != null) {
        setState(() {
          _pushAllowed = saved;
          _pushReady = true;
        });
        return;
      }

      final device = await AppScope.of(
        context,
      ).deviceRegistration.loadCurrentDevice();
      await _localSettings.savePushAllowed(device.isPushAllowed);
      if (!mounted) return;
      setState(() {
        _pushAllowed = device.isPushAllowed;
        _pushReady = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _pushReady = true);
      _showError(error, fallback: 'Could not load notification setting');
    }
  }

  Future<bool> _confirmTurnOffPush() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Turn off push notifications?',
      message:
          'You will stop getting alerts on this device, like when your '
          'friends answer your asks. You can turn them back on any time.',
      cancelLabel: 'Keep on',
      confirmLabel: 'Turn off',
    );
    return confirmed == true;
  }

  Future<void> _setPushAllowed(bool value) async {
    if (_pushUpdating) return;

    // Switching on needs no confirmation; switching off does. The switch is
    // controlled, so it stays on until the user confirms.
    if (!value && !await _confirmTurnOffPush()) return;
    if (!mounted) return;

    final previous = _pushAllowed;
    setState(() {
      _pushAllowed = value;
      _pushUpdating = true;
    });

    try {
      final updated = await AppScope.of(
        context,
      ).deviceRegistration.setPushAllowed(value);
      await _localSettings.savePushAllowed(updated.isPushAllowed);
      // Keep the account's pushNotification permission in step with the
      // device switch. The device change already succeeded, so a failure
      // here is not shown to the user.
      try {
        if (!mounted) return;
        await AppScope.of(context).userRemote.updatePermissions(
          pushNotification: updated.isPushAllowed,
        );
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _pushAllowed = updated.isPushAllowed;
        _pushUpdating = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _pushAllowed = previous;
        _pushUpdating = false;
      });
      _showError(error, fallback: 'Could not update notification setting');
    }
  }

  void _showError(Object error, {required String fallback}) {
    final message = DioErrorMapper.map(error, fallback: fallback).message;
    AppToast.show(message);
  }

  /// The privacy policy and the terms live on the same website page.
  Future<void> _openPolicy() async {
    final opened = await launchUrl(
      Uri.parse(ApiConstants.policyUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) AppToast.show('Could not open the page');
  }

  Future<void> _emailSupport(String subject) async {
    const email = ApiConstants.supportEmail;
    if (email.isEmpty) {
      AppToast.show('The support email is not set up yet');
      return;
    }
    final opened = await launchUrl(
      Uri(scheme: 'mailto', path: email, queryParameters: {'subject': subject}),
    );
    if (!opened) AppToast.show('Could not open your email app');
  }

  Future<void> _logOut() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Logout',
      message: 'Are you sure you want to log out from Yakku?',
      cancelLabel: 'Cancel',
      confirmLabel: 'Logout',
    );

    if (confirmed != true || !mounted) return;
    final auth = AppScope.of(context).authController;
    Navigator.of(context).popUntil((route) => route.isFirst);
    await auth.logout();
  }

  void _openDeleteAccount() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const DeleteAccountScreen(),
      ),
    );
  }

  void _openPayments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const PaymentHistoryScreen(),
      ),
    );
  }

  void _openBlockedPeople() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const BlockedUsersScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YakkuPalette.cream,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const YakkuScreenHeader(title: 'Settings'),
            Expanded(
              child: Theme(
                data: Theme.of(context).copyWith(switchTheme: _switchTheme),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    const _SectionLabel('PRIVACY'),
                    _SettingsCard(
                      children: [
                        _SettingsRow(
                          icon: Icons.notifications_none_rounded,
                          title: 'Push notifications',
                          trailing: Switch(
                            value: _pushAllowed,
                            onChanged: _pushReady && !_pushUpdating
                                ? _setPushAllowed
                                : null,
                          ),
                        ),
                        _SettingsRow(
                          icon: Icons.undo,
                          title: 'Let people I answer ask me back',
                          subtitle: 'You stay anonymous',
                          trailing: Switch(
                            value: _allowAskBack,
                            onChanged: _askBackReady && !_askBackUpdating
                                ? _setAllowAskBack
                                : null,
                          ),
                        ),
                        if (_showWhatsAppMessages)
                          _SettingsRow(
                            icon: Icons.chat_outlined,
                            title: 'WhatsApp messages',
                            trailing: Switch(
                              value: _whatsApp,
                              onChanged: _askBackReady && !_whatsAppUpdating
                                  ? _setWhatsApp
                                  : null,
                            ),
                          ),
                        _SettingsRow(
                          icon: Icons.block_rounded,
                          title: 'Blocked people',
                          subtitle: 'Unblock people you blocked from Ask Back',
                          onTap: _openBlockedPeople,
                          showChevron: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('PAYMENTS'),
                    _SettingsCard(
                      children: [
                        _SettingsRow(
                          icon: Icons.receipt_long_outlined,
                          title: 'Payment history',
                          subtitle: 'Past purchases and payment status',
                          onTap: _openPayments,
                          showChevron: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('ABOUT'),
                    _SettingsCard(
                      children: [
                        _SettingsRow(
                          icon: Icons.shield_outlined,
                          title: 'Privacy policy',
                          onTap: _openPolicy,
                          showChevron: true,
                        ),
                        _SettingsRow(
                          icon: Icons.info_outline_rounded,
                          title: 'Terms',
                          onTap: _openPolicy,
                          showChevron: true,
                        ),
                        _SettingsRow(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: 'Contact us',
                          onTap: () => _emailSupport('Hello Yakku'),
                          showChevron: true,
                        ),
                        _SettingsRow(
                          icon: Icons.flag_outlined,
                          title: 'Report a problem',
                          onTap: () => _emailSupport('Problem report'),
                          showChevron: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SettingsCard(
                      children: [
                        _SettingsRow(
                          icon: Icons.logout_rounded,
                          title: 'Log out',
                          onTap: _logOut,
                        ),
                        _SettingsRow(
                          icon: Icons.delete_outline_rounded,
                          title: 'Delete account',
                          color: YakkuPalette.error,
                          onTap: _openDeleteAccount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Yakku Technologies Pvt Ltd'
                        '${_version == null ? '' : ' · v$_version'}',
                        style: const TextStyle(
                          color: YakkuPalette.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White track off / raspberry track on, with a white thumb.
final _switchTheme = SwitchThemeData(
  thumbColor: WidgetStateProperty.all(YakkuPalette.white),
  trackColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) return YakkuPalette.primary;
    return YakkuPalette.settingsTile;
  }),
  trackOutlineColor: WidgetStateProperty.all(YakkuPalette.transparent),
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 0, 10),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w800,
          color: YakkuPalette.textSecondary,
        ),
      ),
    );
  }
}

/// A white rounded card holding rows separated by thin dividers.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: YakkuPalette.hairline,
            ),
          ),
        );
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: YakkuPalette.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: YakkuPalette.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: items),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.color = YakkuPalette.Ink,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// A switch, when the row is a setting.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Center(child: Icon(icon, size: 20, color: color)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: YakkuPalette.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            if (showChevron)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: YakkuPalette.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}
