import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';
import '../widgets/estate_image.dart';

/// Editorial registration screen with `CLIENT` / `ADMIN` role selector.
/// Selecting `ADMIN` writes `role: 'ADMIN'` and `status: 'ACTIVE'` directly
/// to `/users/{uid}` in Cloud Firestore — NO approval queue or lockout.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  UserRole _selectedRole = UserRole.client;
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = AppScope.authOf(context);
    final user = await auth.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      role: _selectedRole,
    );
    if (!mounted || user == null) return;
    context.go(user.isAdmin ? '/admin' : '/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.authOf(context);
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    final formColumn = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
                const SizedBox(height: 24),
                Text('NEW PROFILE', style: EditorialTheme.eyebrowStyle()),
                const SizedBox(height: 8),
                Text(
                  'CREATE YOUR ACCOUNT',
                  style: EditorialTheme.displayStyle(44),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose CLIENT to browse & book viewings, or ADMIN for instant listing & booking management.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                // Role selector (CLIENT / ADMIN)
                Text(
                  'SELECT ACCOUNT ROLE',
                  style: EditorialTheme.eyebrowStyle(
                    size: 9.5,
                    color: EditorialColors.sandMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: UserRole.values.map((role) {
                    final active = role == _selectedRole;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            right: role == UserRole.client ? 10 : 0),
                        child: InkWell(
                          onTap: () => setState(() => _selectedRole = role),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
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
                            child: Column(
                              children: [
                                Icon(
                                  role == UserRole.admin
                                      ? Icons.admin_panel_settings_outlined
                                      : Icons.person_outline_rounded,
                                  size: 20,
                                  color: active
                                      ? EditorialColors.bronzeLight
                                      : EditorialColors.sandMuted,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  role.wireValue,
                                  style: EditorialTheme.eyebrowStyle(
                                    size: 10.5,
                                    color: active
                                        ? EditorialColors.bronzeLight
                                        : EditorialColors.travertine,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  role == UserRole.admin
                                      ? 'Instant Studio'
                                      : 'Browse & Book',
                                  style: const TextStyle(
                                    color: EditorialColors.stone,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_selectedRole == UserRole.admin) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: EditorialColors.emerald.withAlpha(24),
                      border: Border.all(
                          color: EditorialColors.emerald.withAlpha(110)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_outlined,
                            color: EditorialColors.emerald, size: 17),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Instant Admin: writes role 'ADMIN' & status 'ACTIVE' directly to /users/{uid}.",
                            style: TextStyle(
                              color: EditorialColors.travertine,
                              fontSize: 11.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'e.g. Efua Mensah',
                    prefixIcon: Icon(Icons.badge_outlined, size: 19),
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Please enter your full name'
                      : null,
                ),
                const SizedBox(height: 15),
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
                const SizedBox(height: 15),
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
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Use at least 6 characters'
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
                                ? 'CREATE INSTANT ADMIN PROFILE'
                                : 'CREATE CLIENT PROFILE',
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already registered? ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        auth.clearError();
                        context.go('/login');
                      },
                      child: const Text(
                        'Sign In',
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
          flex: 5,
          child: Container(color: EditorialColors.obsidian, child: formColumn),
        ),
        Expanded(
          flex: 6,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const EstateImage(
                path: 'assets/images/estates/cantonments_residence.jpg',
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color(0xD80E0C0A),
                      Colors.black.withAlpha(55),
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
                    Text('CANTONMENTS  •  ACCRA',
                        style: EditorialTheme.eyebrowStyle()),
                    const SizedBox(height: 10),
                    Text(
                      'CURATE & EXPLORE\nGHANA’S FINEST\nADDRESSES.',
                      style: EditorialTheme.displayStyle(56, height: 0.94),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
