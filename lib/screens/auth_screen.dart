import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../l10n/strava_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/strava_service.dart';
import '../widgets/trazo.dart';
import '../widgets/trazos_wordmark.dart';

// Paginas legales (Firebase Hosting).
const _kTermsUrl = 'https://trazos-database.web.app/terms.html';
const _kPrivacyUrl = 'https://trazos-database.web.app/privacy.html';

enum _AuthMode { signIn, signUp }

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  bool _obscurePass = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Restablecer contraseña: envía el correo de reset al email introducido.
  Future<void> _forgotPassword() async {
    final l = AppLocalizations.of(context);
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _snack(l.enterEmailToReset);
      return;
    }
    try {
      await ref.read(authNotifierProvider.notifier).resetPassword(email);
      _snack(l.resetEmailSent);
    } catch (e) {
      _snack(l.resetEmailError(e.toString()));
    }
  }

  Future<void> _openLegal(String url) async {
    final l = AppLocalizations.of(context);
    final ok =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) _snack(l.cantOpenLink);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final notifier = ref.read(authNotifierProvider.notifier);

    if (_mode == _AuthMode.signIn) {
      await notifier.signInWithEmail(_emailCtrl.text, _passCtrl.text);
    } else {
      await notifier.signUpWithEmail(
        email: _emailCtrl.text,
        password: _passCtrl.text,
        displayName: _nameCtrl.text.trim(),
      );
    }

    if (!mounted) return;
    final authState = ref.read(authNotifierProvider);
    authState.whenOrNull(
      error: (e, _) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      ),
    );
  }

  Future<void> _signInWithStrava() async {
    try {
      // Móvil: completa el login y devuelve true (el listener de authState navega).
      // Web: redirige la pestaña a Strava y devuelve false (vuelve tras autorizar).
      final started = await ref.read(stravaServiceProvider).signInWithStrava();
      if (!started && !kIsWeb && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).stravaCancelled)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
            AppLocalizations.of(context).stravaError(
              localizedStravaErrorDetails(
                AppLocalizations.of(context),
                e,
              ),
            ),
          )),
        );
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    await ref.read(authNotifierProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    // El listener de authState navega al mapa si entra; aquí solo mostramos error.
    ref.read(authNotifierProvider).whenOrNull(
          error: (e, _) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    AppLocalizations.of(context).googleError(e.toString()))),
          ),
        );
  }

  Future<void> _signInWithApple() async {
    await ref.read(authNotifierProvider.notifier).signInWithApple();
    if (!mounted) return;
    ref.read(authNotifierProvider).whenOrNull(
          error: (e, _) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    AppLocalizations.of(context).appleError(e.toString()))),
          ),
        );
  }

  // Apple exige "Sign in with Apple" en iOS si hay otros logins sociales.
  // También funciona en web; en Android usamos Google como nativo.
  bool get _showAppleButton =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authNotifierProvider).isLoading;
    final l = AppLocalizations.of(context);

    ref.listen(authStateProvider, (_, next) {
      if (next.valueOrNull != null) context.go(AppRoutes.map);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_mode == _AuthMode.signIn)
                      const Center(child: RenderTrazos('manzana', alto: 190)),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: TrazosWordmark(width: 168),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _mode == _AuthMode.signIn
                          ? l.signInSubtitle
                          : l.signUpSubtitle,
                      style: AppTextStyles.bodyLarge
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 22),

                    // Nombre (solo registro)
                    if (_mode == _AuthMode.signUp) ...[
                      TextFormField(
                        controller: _nameCtrl,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l.yourName,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? l.min2Chars
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],

                    TextFormField(
                      controller: _emailCtrl,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l.email,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? l.invalidEmail
                          : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passCtrl,
                      autofillHints: [
                        _mode == _AuthMode.signIn
                            ? AutofillHints.password
                            : AutofillHints.newPassword
                      ],
                      obscureText: _obscurePass,
                      decoration: InputDecoration(
                        labelText: l.password,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePass
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscurePass = !_obscurePass),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.length < 6) ? l.min6Chars : null,
                    ),

                    // Confirmar contraseña (solo registro) — evita erratas.
                    if (_mode == _AuthMode.signUp) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPassCtrl,
                        obscureText: _obscurePass,
                        decoration: InputDecoration(
                          labelText: l.confirmPassword,
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                        validator: (v) =>
                            (v != _passCtrl.text) ? l.passwordsDontMatch : null,
                      ),
                    ],

                    // ¿Olvidaste la contraseña? (solo inicio de sesión), entre el
                    // campo de contraseña y el botón de acceso.
                    if (_mode == _AuthMode.signIn)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isLoading ? null : _forgotPassword,
                          child: Text(l.forgotPassword),
                        ),
                      ),

                    SizedBox(height: _mode == _AuthMode.signIn ? 4 : 24),

                    ElevatedButton(
                      onPressed:
                          conToque(isLoading ? null : _submit, Haptica.accion),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: AppColors.onAccent))
                          : Text(_mode == _AuthMode.signIn
                              ? l.signIn
                              : l.createAccount),
                    ),
                    const SizedBox(height: 16),

                    // Divider OR
                    Row(children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(l.orDivider, style: AppTextStyles.caption),
                      ),
                      const Expanded(child: Divider()),
                    ]),
                    const SizedBox(height: 16),

                    // Botón Apple — login con Apple (obligatorio en iOS)
                    if (_showAppleButton) ...[
                      ElevatedButton.icon(
                        onPressed: isLoading ? null : _signInWithApple,
                        icon: const Icon(Icons.apple, size: 22),
                        label: Text(l.continueWithApple),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Botón Strava — login con Strava
                    OutlinedButton.icon(
                      onPressed: isLoading ? null : _signInWithStrava,
                      icon: const Icon(Icons.directions_run, size: 20),
                      label: Text(l.signInWithStrava),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.strava,
                        side: const BorderSide(
                            color: AppColors.strava, width: 1.5),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Botón Google — login con Google
                    OutlinedButton.icon(
                      onPressed: isLoading ? null : _signInWithGoogle,
                      icon: const Icon(Icons.account_circle_rounded, size: 20),
                      label: Text(l.continueWithGoogle),
                    ),
                    const SizedBox(height: 12),

                    // Toggle modo
                    Center(
                      child: TextButton(
                        key: const Key('auth-cambiar-modo'),
                        onPressed: () => setState(() => _mode =
                            _mode == _AuthMode.signIn
                                ? _AuthMode.signUp
                                : _AuthMode.signIn),
                        child: Text(
                          _mode == _AuthMode.signIn
                              ? l.noAccountRegister
                              : l.haveAccountSignIn,
                        ),
                      ),
                    ),

                    // Acceso a Términos y Política de privacidad.
                    const SizedBox(height: 8),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(l.legalPrefix, style: AppTextStyles.caption),
                          _LegalLink(
                            label: l.termsLink,
                            onTap: () => _openLegal(_kTermsUrl),
                          ),
                          Text(l.legalAnd, style: AppTextStyles.caption),
                          _LegalLink(
                            label: l.privacyLink,
                            onTap: () => _openLegal(_kPrivacyUrl),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

// Enlace de texto para las páginas legales (zona táctil de 48 px).
class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          minimumSize: const Size(0, 48),
          textStyle: AppTextStyles.caption
              .copyWith(decoration: TextDecoration.underline),
        ),
        child: Text(label),
      );
}
