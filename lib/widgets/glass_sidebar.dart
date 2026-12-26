import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../services/firebase_bootstrap.dart';
import '../state/app_scope.dart';
import '../theme/editorial_theme.dart';

/// Translucent frosted-glass sidebar shell (`BackdropFilter` blur +
/// semi-transparent dark bronze surface + hairline border).
///
/// Renders as a pinned glassy sidebar overlay on desktop/web (`>= 960px`)
/// and as a matching glassy drawer + minimal floating app bar on mobile.
class GlassSidebarShell extends StatelessWidget {
  const GlassSidebarShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  static const double sidebarWidth = 256;
  static const double desktopBreakpoint = 960;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= desktopBreakpoint;
    final showShell = location != '/login' && location != '/register';

    if (!showShell) {
      return Scaffold(
        backgroundColor: EditorialColors.obsidian,
        body: child,
      );
    }

    if (isDesktop) {
      return Scaffold(
        backgroundColor: EditorialColors.obsidian,
        body: Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: sidebarWidth,
              child: _GlassPanel(
                borderSide: const Border(
                  right: BorderSide(color: EditorialColors.glassBorder, width: 1),
                ),
                child: _SidebarContent(
                  location: location,
                  closeDrawerOnNavigate: false,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: EditorialColors.obsidian,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(62),
        child: _GlassPanel(
          borderSide: const Border(
            bottom: BorderSide(color: EditorialColors.glassBorder, width: 1),
          ),
          blurSigma: 18,
          fillColor: const Color(0x8C0E0C0A),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: const Icon(Icons.menu_rounded,
                          color: EditorialColors.ivory),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                      tooltip: 'Navigation',
                    ),
                  ),
                  const SizedBox(width: 4),
                  _BrandMark(compact: true),
                  const Spacer(),
                  _QuickRoleChip(location: location),
                ],
              ),
            ),
          ),
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.transparent,
        elevation: 0,
        width: 280,
        child: _GlassPanel(
          borderSide: const Border(
            right: BorderSide(color: EditorialColors.glassBorder, width: 1),
          ),
          fillColor: const Color(0xC2110E0B),
          child: _SidebarContent(
            location: location,
            closeDrawerOnNavigate: true,
          ),
        ),
      ),
      body: child,
    );
  }

  /// Helper for screens to pad their content clear of the pinned glassy sidebar
  /// on desktop/web while keeping heroes full-bleed across the entire viewport.
  static EdgeInsets contentPadding(BuildContext context,
      {double horizontal = 36, double top = 0, double bottom = 0}) {
    final isDesktop = MediaQuery.sizeOf(context).width >= desktopBreakpoint;
    return EdgeInsets.only(
      left: isDesktop ? sidebarWidth + horizontal : 20,
      right: isDesktop ? horizontal : 20,
      top: top,
      bottom: bottom,
    );
  }

  static double leadingInset(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= desktopBreakpoint;
    return isDesktop ? sidebarWidth : 0;
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    required this.borderSide,
    this.blurSigma = 22,
    this.fillColor = EditorialColors.glassFill,
  });

  final Widget child;
  final Border borderSide;
  final double blurSigma;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: fillColor,
            border: borderSide,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/dashboard'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 30 : 34,
            height: compact ? 30 : 34,
            decoration: BoxDecoration(
              border: Border.all(color: EditorialColors.bronze, width: 1.2),
              borderRadius: BorderRadius.circular(6),
              color: const Color(0x22C49B63),
            ),
            alignment: Alignment.center,
            child: Text(
              'A',
              style: EditorialTheme.displayStyle(
                compact ? 18 : 21,
                color: EditorialColors.bronzeLight,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'AURELIA',
                style: EditorialTheme.displayStyle(
                  compact ? 19 : 22,
                  letterSpacing: 3.0,
                  height: 0.95,
                ),
              ),
              if (!compact)
                Text(
                  'GHANA ESTATES',
                  style: EditorialTheme.eyebrowStyle(
                    size: 9,
                    letterSpacing: 2.2,
                    color: EditorialColors.bronzeLight,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickRoleChip extends StatelessWidget {
  const _QuickRoleChip({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.authOf(context);
    final inAdmin = location.startsWith('/admin');
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        if (inAdmin) {
          context.go('/dashboard');
        } else {
          await auth.activateRole(UserRole.admin);
          if (context.mounted) context.go('/admin');
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EditorialColors.bronze.withAlpha(150)),
          color: const Color(0x24C49B63),
        ),
        child: Text(
          inAdmin ? 'VIEW SITE' : 'ADMIN',
          style: EditorialTheme.eyebrowStyle(
            size: 9.5,
            letterSpacing: 1.5,
            color: EditorialColors.bronzeLight,
          ),
        ),
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.location,
    required this.closeDrawerOnNavigate,
  });

  final String location;
  final bool closeDrawerOnNavigate;

  void _navigate(BuildContext context, String path) {
    if (closeDrawerOnNavigate) Navigator.of(context).pop();
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.authOf(context);
    final user = auth.currentUser;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 28),
              child: _BrandMark(),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 10),
              child: Text(
                'EXPERIENCE',
                style: EditorialTheme.eyebrowStyle(
                  size: 9.5,
                  color: EditorialColors.stone,
                  letterSpacing: 2.2,
                ),
              ),
            ),
            _NavItem(
              index: '01',
              label: 'Showcase',
              icon: Icons.architecture_rounded,
              active: location == '/dashboard' || location == '/',
              onTap: () => _navigate(context, '/dashboard'),
            ),
            _NavItem(
              index: '02',
              label: 'Residences',
              icon: Icons.grid_view_rounded,
              active: location == '/estates' || location.startsWith('/property/'),
              onTap: () => _navigate(context, '/estates'),
            ),
            _NavItem(
              index: '03',
              label: 'Admin Studio',
              icon: Icons.dashboard_customize_outlined,
              active: location.startsWith('/admin'),
              badge: user?.isAdmin == true ? 'LIVE' : null,
              onTap: () async {
                if (!auth.isAdmin) {
                  await auth.activateRole(UserRole.admin);
                }
                if (context.mounted) _navigate(context, '/admin');
              },
            ),
            const SizedBox(height: 24),
            const Divider(color: EditorialColors.hairlineDark),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 10),
              child: Text(
                'ACCESS',
                style: EditorialTheme.eyebrowStyle(
                  size: 9.5,
                  color: EditorialColors.stone,
                  letterSpacing: 2.2,
                ),
              ),
            ),
            _NavItem(
              index: '04',
              label: 'Sign In',
              icon: Icons.login_rounded,
              active: location == '/login',
              onTap: () => _navigate(context, '/login'),
            ),
            _NavItem(
              index: '05',
              label: 'Register',
              icon: Icons.person_add_alt_outlined,
              active: location == '/register',
              onTap: () => _navigate(context, '/register'),
            ),
            const Spacer(),
            // Preview toggle when inside Admin
            if (location.startsWith('/admin')) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _navigate(context, '/dashboard'),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('PREVIEW SITE'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Signed-in user card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0x551B1612),
                border: Border.all(color: EditorialColors.hairlineDark),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: user?.isAdmin == true
                            ? EditorialColors.bronze
                            : EditorialColors.slateWarm,
                        child: Text(
                          user != null && user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : 'G',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: user?.isAdmin == true
                                ? EditorialColors.obsidian
                                : EditorialColors.ivory,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Guest Preview',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: EditorialColors.ivory,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              user?.role.wireValue ?? 'VISITOR',
                              style: EditorialTheme.eyebrowStyle(
                                size: 9,
                                letterSpacing: 1.6,
                                color: user?.isAdmin == true
                                    ? EditorialColors.bronzeLight
                                    : EditorialColors.sandMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (user != null)
                        IconButton(
                          tooltip: 'Sign out',
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            await auth.signOut();
                            if (context.mounted) _navigate(context, '/login');
                          },
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 16,
                            color: EditorialColors.sandMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: EditorialColors.hairlineDark),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: FirebaseBootstrap.isLive
                              ? EditorialColors.emerald
                              : EditorialColors.bronzeLight,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          FirebaseBootstrap.modeLabel,
                          style: const TextStyle(
                            color: EditorialColors.sandMuted,
                            fontSize: 10.5,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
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

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.badge,
  });

  final String index;
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final String? badge;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _hovered;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(9),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: widget.active
                  ? const Color(0x2EC49B63)
                  : _hovered
                      ? const Color(0x14F4EFE6)
                      : Colors.transparent,
              border: Border.all(
                color: widget.active
                    ? EditorialColors.bronze.withAlpha(110)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Text(
                  widget.index,
                  style: EditorialTheme.eyebrowStyle(
                    size: 9.5,
                    letterSpacing: 1.0,
                    color: widget.active
                        ? EditorialColors.bronzeLight
                        : EditorialColors.stone,
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  widget.icon,
                  size: 17,
                  color: highlighted
                      ? EditorialColors.ivory
                      : EditorialColors.sandMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: widget.active ? FontWeight.w600 : FontWeight.w500,
                      color: highlighted
                          ? EditorialColors.ivory
                          : EditorialColors.travertine,
                    ),
                  ),
                ),
                if (widget.badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: EditorialColors.bronze.withAlpha(45),
                      border: Border.all(
                        color: EditorialColors.bronze.withAlpha(130),
                      ),
                    ),
                    child: Text(
                      widget.badge!,
                      style: EditorialTheme.eyebrowStyle(
                        size: 8,
                        letterSpacing: 1.0,
                        color: EditorialColors.bronzeLight,
                      ),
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
