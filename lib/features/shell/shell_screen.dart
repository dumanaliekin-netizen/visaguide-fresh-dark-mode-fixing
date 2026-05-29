import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class ShellScreen extends ConsumerWidget {
  const ShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _CustomBottomNav(
        currentBranchIndex: navigationShell.currentIndex,
        tr: tr,
        onTap: (visualIndex) {
          if (visualIndex == 2) {
            context.push('/application/new');
            return;
          }
          // Map visual index to branch index (skip center button at visual 2)
          final branchIndex = visualIndex < 2 ? visualIndex : visualIndex - 1;
          navigationShell.goBranch(
            branchIndex,
            initialLocation: navigationShell.currentIndex == branchIndex,
          );
        },
      ),
    );
  }
}

class _CustomBottomNav extends StatelessWidget {
  const _CustomBottomNav({
    required this.currentBranchIndex,
    required this.tr,
    required this.onTap,
  });

  final int currentBranchIndex;
  final Map<String, String> tr;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Visual 0: Home → branch 0
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: tr.t('nav_home'),
                  isSelected: currentBranchIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              // Visual 1: Applications → branch 1
              Expanded(
                child: _NavItem(
                  icon: Icons.description_outlined,
                  selectedIcon: Icons.description_rounded,
                  label: tr.t('nav_applications'),
                  isSelected: currentBranchIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
              // Visual 2: Center action button (no branch)
              SizedBox(
                width: 72,
                child: _CenterActionButton(
                  label: tr.t('nav_new'),
                  onTap: () => onTap(2),
                ),
              ),
              // Visual 3: Documents → branch 2
              Expanded(
                child: _NavItem(
                  icon: Icons.folder_outlined,
                  selectedIcon: Icons.folder_rounded,
                  label: tr.t('nav_documents'),
                  isSelected: currentBranchIndex == 2,
                  onTap: () => onTap(3),
                ),
              ),
              // Visual 4: Profile → branch 3
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outlined,
                  selectedIcon: Icons.person_rounded,
                  label: tr.t('nav_profile'),
                  isSelected: currentBranchIndex == 3,
                  onTap: () => onTap(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textHint;

    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? selectedIcon : icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CenterActionButton extends StatelessWidget {
  const _CenterActionButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.translate(
            offset: const Offset(0, -8),
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3D1565C0),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add,
                color: AppColors.surface,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
