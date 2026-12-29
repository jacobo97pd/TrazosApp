import 'package:firebase_auth/firebase_auth.dart';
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
import '../widgets/entrada.dart';
import '../widgets/trazo.dart';
import '../widgets/trazos_wordmark.dart';

// Paginas legales (Firebase Hosting).
const _kTermsUrl = 'https://trazos-database.web.app/terms.html';
const _kPrivacyUrl = 'https://trazos-database.web.app/privacy.html';

enum _AuthMode { signIn, signUp }

/// Hay un acceso en marcha: el arranque que viene detrás retoma el trazo donde
/// lo dejó esta pantalla en vez de empezar de cero.
final accesoEnMarchaProvider = StateProvider<bool>((_) => false);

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
  bool _entrando = false;
  String? _error;
  int _fallos = 0;

  List<TextEditingController> get _campos =>
      [_emailCtrl, _passCtrl, _confirmPassCtrl, _nameCtrl];

  @override
  void initState() {
    super.initState();
    for (final c in _campos) {
      c.addListener(_alEscribir);
    }
  }

  void _alEscribir() => setState(() {});

  /// Parte del cerco que ya se ha recorrido: un tramo por campo correcto. El
  /// último solo se cierra al entrar.
  double get _progreso {
    final alta = _mode == _AuthMode.signUp;
    final hechos = [
      if (alta) _nameCtrl.text.trim().length >= 2,
      _emailCtrl.text.contains('@') && _emailCtrl.text.trim().length > 4,
      _passCtrl.text.length >= 6,
      if (alta)
        _passCtrl.text.length >= 6 && _confirmPassCtrl.text == _passCtrl.text,
    ];
    return 0.84 * hechos.where((h) => h).length / hechos.length;
  }

  void _fallar(String? mensaje) {
    if (!mounted) return;
    ref.read(accesoEnMarchaProvider.notifier).state = false;
    setState(() {
      _entrando = false;
      _error = mensaje;
      if (mensaje != null) _fallos++;
    });
    if (mensaje != null) Haptica.accion();
  }

  /// Todos los accesos pasan por aquí. Si va bien no hay que hacer nada más:
  /// el cambio de sesión lleva a la app.
  Future<void> _entrar(Future<void> Function() accion) async {
    if (_entrando) return;
    FocusScope.of(context).unfocus();
    ref.read(accesoEnMarchaProvider.notifier).state = true;
    setState(() {
      _entrando = true;
      _error = null;
    });
    await accion();
    if (!mounted) return;
    final estado = ref.read(authNotifierProvider);
    if (estado.hasError) {
      _fallar(_explicar(estado.error!));
    } else if (FirebaseAuth.instance.currentUser == null) {
      _fallar(null); // cancelado
    }
  }

  /// Error en palabras; `null` si la persona lo canceló.
  String? _explicar(Object e) {
    final l = AppLocalizations.of(context);
    final codigo = e is FirebaseAuthException ? e.code : '$e';
    if (codigo.contains('cancel') || codigo.contains('popup-closed')) {
      return null;
    }
    return switch (codigo) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-email' =>
        l.authWrongCredentials,
      'email-already-in-use' => l.authEmailInUse,
      'account-exists-with-different-credential' => l.authOtherMethod,
      'network-request-failed' => l.authNoConnection,
      'too-many-requests' => l.authTooManyAttempts,
      _ => l.authFailed,
    };
  }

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
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _fallos++);
      return;
    }
    final notifier = ref.read(authNotifierProvider.notifier);
    await _entrar(() => _mode == _AuthMode.signIn
        ? notifier.signInWithEmail(_emailCtrl.text, _passCtrl.text)
        : notifier.signUpWithEmail(
            email: _emailCtrl.text,
            password: _passCtrl.text,
            displayName: _nameCtrl.text.trim(),
          ));
  }

  Future<void> _signInWithStrava() async {
    if (_entrando) return;
    final l = AppLocalizations.of(context);
    ref.read(accesoEnMarchaProvider.notifier).state = true;
    setState(() {
      _entrando = true;
      _error = null;
    });
    try {
      // Móvil: completa el login y devuelve true (el listener de authState navega).
      // Web: redirige la pestaña a Strava y devuelve false (vuelve tras autorizar).
      final started = await ref.read(stravaServiceProvider).signInWithStrava();
      if (!started) _fallar(kIsWeb ? null : l.stravaCancelled);
    } catch (e) {
      _fallar(l.stravaError(localizedStravaErrorDetails(l, e)));
    }
  }

  Future<void> _signInWithGoogle() =>
      _entrar(ref.read(authNotifierProvider.notifier).signInWithGoogle);

  Future<void> _signInWithApple() =>
      _entrar(ref.read(authNotifierProvider.notifier).signInWithApple);

  // Apple exige "Sign in with Apple" en iOS si hay otros logins sociales.
  // También funciona en web; en Android usamos Google como nativo.
  bool get _showAppleButton =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final alta = _mode == _AuthMode.signUp;
    ref.watch(authNotifierProvider);

    ref.listen(authStateProvider, (_, next) {
      if (next.valueOrNull != null) context.go(AppRoutes.map);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: MediaQuery.paddingOf(context).top),
                // La manzana se queda; lo que cambia es la hoja.
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    children: [
                      const TrazosWordmark(width: 118),
                      const SizedBox(height: 10),
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                            end: (c.maxHeight * (alta ? 0.17 : 0.23))
                                .clamp(84, 210)),
                        duration: Duration(
                            milliseconds: sinMovimiento(context) ? 0 : 320),
                        curve: Curves.easeOutCubic,
                        builder: (_, alto, __) => ManzanaTrazo(
                          progreso: _progreso,
                          desde: 0,
                          esperando: _entrando,
                          fallos: _fallos,
                          alto: alto,
                        ),
                      ),
                    ],
                  ),
                ),
                HojaTrazo(child: _formulario(l, alta)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _formulario(AppLocalizations l, bool alta) => AutofillGroup(
        child: Form(
          key: _formKey,
          // Tras el primer fallo, el aviso se va en cuanto se corrige.
          autovalidateMode: _fallos > 0
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IgnorePointer(
                ignoring: _entrando,
                child: PestanasTrazo(
                  textos: [l.tabHaveAccount, l.tabNewAccount],
                  activa: _mode.index,
                  onCambio: (i) => setState(() {
                    _mode = _AuthMode.values[i];
                    _error = null;
                  }),
                ),
              ),
              const SizedBox(height: 18),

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
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? l.min2Chars : null,
                ),
                const SizedBox(height: 12),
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
                validator: (v) =>
                    (v == null || !v.contains('@')) ? l.invalidEmail : null,
              ),
              const SizedBox(height: 12),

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
                const SizedBox(height: 12),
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

              if (_error != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(_error!,
                      key: const Key('auth-error'),
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.error)),
                ),
              ],

              // ¿Olvidaste la contraseña? (solo inicio de sesión)
              if (!alta)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _entrando ? null : _forgotPassword,
                    child: Text(l.forgotPassword),
                  ),
                )
              else
                const SizedBox(height: 18),

              // La espera la cuenta el trazo: aquí no hace falta rueda.
              ElevatedButton(
                key: const Key('auth-entrar'),
                onPressed: conToque(_entrando ? null : _submit, Haptica.accion),
                child: Text(alta ? l.createAccount : l.signIn),
              ),
              const SizedBox(height: 14),
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(l.orDivider, style: AppTextStyles.caption),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 14),

              // Botón Apple — obligatorio en iOS
              if (_showAppleButton) ...[
                ElevatedButton.icon(
                  onPressed: _entrando ? null : _signInWithApple,
                  icon: const Icon(Icons.apple, size: 22),
                  label: Text(l.continueWithApple),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(children: [
                Expanded(
                  child: _BotonCuenta(
                    texto: 'Strava',
                    etiqueta: l.signInWithStrava,
                    icono: Icons.directions_run,
                    color: AppColors.strava,
                    onTap: _entrando ? null : _signInWithStrava,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BotonCuenta(
                    texto: 'Google',
                    etiqueta: l.continueWithGoogle,
                    icono: Icons.account_circle_rounded,
                    onTap: _entrando ? null : _signInWithGoogle,
                  ),
                ),
              ]),

              // Acceso a Términos y Política de privacidad.
              const SizedBox(height: 6),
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
      );
}

class _BotonCuenta extends StatelessWidget {
  const _BotonCuenta({
    required this.texto,
    required this.etiqueta,
    required this.icono,
    required this.onTap,
    this.color,
  });
  final String texto;
  final String etiqueta;
  final IconData icono;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: color == null ? null : BorderSide(color: color!, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(children: [
            Icon(icono, size: 20),
            const SizedBox(width: 8),
            Text(texto, semanticsLabel: etiqueta),
          ]),
        ),
      );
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
