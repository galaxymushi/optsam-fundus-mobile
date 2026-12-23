import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../auth.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';

/// Email and password sign-in with Firebase Authentication.
/// Users can also create a new clinic account on the same screen.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _createMode = false;
  bool _obscure = true;
  bool _busy = false;
  bool _resetBusy = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _switchMode(bool create) {
    if (_busy || _createMode == create) return;
    setState(() {
      _createMode = create;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_createMode) {
        await AuthService.instance.signUp(
          _emailCtrl.text,
          _passwordCtrl.text,
        );
      } else {
        await AuthService.instance.signIn(
          _emailCtrl.text,
          _passwordCtrl.text,
        );
      }
      // AuthGate listens to the auth stream and opens the app.
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = AuthService.instance.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    if (_resetBusy) return;
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = t('Enter a valid email address'));
      return;
    }
    setState(() {
      _resetBusy = true;
      _error = null;
    });
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (!mounted) return;
      showAppToast(context, t('Password reset link sent to your email.'));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = AuthService.instance.errorText(e));
    } finally {
      if (mounted) setState(() => _resetBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE9F1FF), AppColors.page, Color(0xFFFFFFFF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/optsam_logo.png',
                      height: 30,
                      semanticLabel: 'Optsam Fundus',
                    ),
                    const Spacer(),
                    const LanguageToggle(showToast: false),
                  ],
                ),
                const SizedBox(height: 30),
                Entrance(
                  offsetY: 12,
                  scale: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        t(_createMode ? 'Create account' : 'Sign in'),
                        icon: AppIcons.lock,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        t(
                          _createMode
                              ? 'Create your account'
                              : 'Welcome back',
                        ),
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t(
                          'Sign in to request clinic access. Every clinic is approved by Optsam before use.',
                        ),
                        style: AppText.screenSub,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Entrance(
                  delay: const Duration(milliseconds: 90),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Mode switch: sign in / create account.
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.page,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ModeTab(
                                    label: t('Sign in'),
                                    active: !_createMode,
                                    onTap: () => _switchMode(false),
                                  ),
                                ),
                                Expanded(
                                  child: _ModeTab(
                                    label: t('Create account'),
                                    active: _createMode,
                                    onTap: () => _switchMode(true),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            t('Email'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            autofillHints: const [AutofillHints.email],
                            decoration: InputDecoration(
                              hintText: 'you@clinic.com',
                              prefixIcon: const Icon(
                                AppIcons.mail,
                                size: 20,
                                color: AppColors.hint,
                              ),
                            ),
                            validator: (value) {
                              final v = (value ?? '').trim();
                              if (v.isEmpty) {
                                return t('Enter your email');
                              }
                              final ok = RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(v);
                              if (!ok) {
                                return t('Enter a valid email address');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Text(
                            t('Password'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const Icon(
                                AppIcons.lock,
                                size: 20,
                                color: AppColors.hint,
                              ),
                              suffixIcon: IconButton(
                                tooltip: t(
                                  _obscure ? 'Show password' : 'Hide password',
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? AppIcons.eye
                                      : AppIcons.visibilityOff,
                                  size: 20,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final v = value ?? '';
                              if (v.isEmpty) {
                                return t('Enter your password');
                              }
                              if (v.length < 6) {
                                return t(
                                  'Password must be at least 6 characters',
                                );
                              }
                              return null;
                            },
                          ),
                          if (!_createMode) ...[
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _resetBusy ? null : _forgotPassword,
                                child: Text(t('Forgot password?')),
                              ),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(
                                      AppIcons.warning,
                                      size: 17,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          AppButton(
                            label: t(_createMode ? 'Create account' : 'Sign in'),
                            icon: _createMode
                                ? AppIcons.user
                                : AppIcons.arrowRight,
                            expand: true,
                            loading: _busy,
                            onPressed: _busy ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Entrance(
                  delay: const Duration(milliseconds: 150),
                  offsetY: 8,
                  scale: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        AppIcons.shieldCheck,
                        size: 16,
                        color: AppColors.hint,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t(
                            'Each clinic has private records. Only Optsam can approve a clinic.',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.96,
      child: Material(
        color: active ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        elevation: active ? 1 : 0,
        shadowColor: const Color(0x220B1229),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.primary : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
