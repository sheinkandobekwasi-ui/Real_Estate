import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/estate_image.dart';

/// Editorial split-screen login with `CLIENT` / `ADMIN` role selector.
/// Selecting `ADMIN` persists `role: 'ADMIN'` & active status straight to
/// `/users/{uid}` and routes directly to `/admin` (zero approval queues).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'admin@aurelia.gh');
  final _passwordCtrl = TextEditingController(text: 'password');
  UserRole _selectedRole = UserRole.admin;
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = AppScope.authOf(context);
    final user = await auth.login(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      role: _selectedRole,
    );
    if (!mounted || user == null) return;
    context.go(user.isAdmin ? '/admin' : '/dashboard');
  }

  void _fillDemo(UserRole role) {
    setState(() {
      _selectedRole = role;
      _emailCtrl.text =
          role == UserRole.admin ? 'admin@aurelia.gh' : 'client@aurelia.gh';
      _passwordCtrl.text = 'password';
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.authOf(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    final formColumn = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => context.go('/dashboard'),
                  style: TextButton.styleFrom(
                    foregroundColor: EditorialColors.sandMuted,
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text(
                    'BACK TO SHOWCASE',
                    style: EditorialTheme.eyebrowStyle(
                      size: 10,
                      color: EditorialColors.sandMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text('MEMBER ACCESS', style: EditorialTheme.eyebrowStyle()),
                const SizedBox(height: 8),
                Text(
                  'SIGN IN TO AURELIA',
                  style: EditorialTheme.displayStyle(44),
                ),
                const SizedBox(height: 8),
                Text(
                  'Select your workspace role below. Choosing ADMIN grants immediate access to /admin with no approval queue.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 26),

                // Role selector (CLIENT / ADMIN)
                Text(
                  'ACCESS ROLE',
                  style: EditorialTheme.eyebrowStyle(
                    size: 9.5,
                    color: EditorialColors.sandMuted,
                  ),
                ),
                const SizedBox(height: 10),
                _RoleSelectorBar(
                  selected: _selectedRole,
                  onChanged: (role) => setState(() => _selectedRole = role),
                ),
                const SizedBox(height: 22),

                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email address'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 4)
                      ? 'Password must be at least 4 characters'
                      : null,
                ),
                if (auth.error != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EditorialColors.crimson.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: EditorialColors.crimson),
                    ),
                    child: Text(
                      auth.error!,
                      style: const TextStyle(
                        color: EditorialColors.ivory,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isBusy ? null : _submit,
                    child: auth.isBusy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: EditorialColors.obsidian,
                            ),
                          )
                        : Text(
                            _selectedRole == UserRole.admin
                                ? 'ENTER ADMIN STUDIO'
                                : 'SIGN IN TO SHOWCASE',
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                // Instant demo presets
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _fillDemo(UserRole.admin),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('PRESET: ADMIN',
                            style: TextStyle(fontSize: 10.5)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _fillDemo(UserRole.client),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('PRESET: CLIENT',
                            style: TextStyle(fontSize: 10.5)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'New to Aurelia? ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        auth.clearError();
                        context.go('/register');
                      },
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          color: EditorialColors.bronzeLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!isDesktop) return formColumn;

    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const EstateImage(
                path: 'assets/images/estates/east_legon_villa.jpg',
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xD80E0C0A),
                      Colors.black.withAlpha(60),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 48,
                right: 48,
                bottom: 52,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EAST LEGON  •  ACCRA',
                        style: EditorialTheme.eyebrowStyle()),
                    const SizedBox(height: 10),
                    Text(
                      'ARCHITECTURAL\nSTEWARDSHIP,\nWITHOUT FRICTION.',
                      style: EditorialTheme.displayStyle(56, height: 0.94),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: Container(color: EditorialColors.obsidian, child: formColumn),
        ),
      ],
    );
  }
}

class _RoleSelectorBar extends StatelessWidget {
  const _RoleSelectorBar({
    required this.selected,
    required this.onChanged,
  });

  final UserRole selected;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: UserRole.values.map((role) {
        final active = role == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: role == UserRole.client ? 10 : 0),
            child: InkWell(
              onTap: () => onChanged(role),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: active
                      ? EditorialColors.bronze.withAlpha(42)
                      : EditorialColors.charcoal,
                  border: Border.all(
                    color: active
                        ? EditorialColors.bronze
                        : EditorialColors.hairlineDark,
                    width: active ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      role == UserRole.admin
                          ? Icons.admin_panel_settings_outlined
                          : Icons.person_outline_rounded,
                      size: 18,
                      color: active
                          ? EditorialColors.bronzeLight
                          : EditorialColors.sandMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      role.wireValue,
                      style: EditorialTheme.eyebrowStyle(
                        size: 11,
                        letterSpacing: 1.8,
                        color: active
                            ? EditorialColors.bronzeLight
                            : EditorialColors.travertine,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
