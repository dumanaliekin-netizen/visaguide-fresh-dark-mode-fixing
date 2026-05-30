import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/application.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/features/auth/providers/auth_provider.dart';
import 'package:visaguide/features/home/providers/home_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:visaguide/shared/services/notification_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedAppIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.93);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = ref.watch(translationsProvider);
    final lang = ref.watch(languageProvider);
    final user = ref.watch(authStateProvider).valueOrNull;
    final applicationsAsync = ref.watch(applicationsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _HeroBanner(tr: tr, user: user),
          SliverToBoxAdapter(child: _VisaTypeSection(tr: tr)),
          SliverToBoxAdapter(
            child: _MyApplicationSection(
              tr: tr,
              lang: lang,
              applicationsAsync: applicationsAsync,
              selectedIndex: _selectedAppIndex,
              pageController: _pageController,
              onIndexChanged: (i) => setState(() => _selectedAppIndex = i),
            ),
          ),
          applicationsAsync.maybeWhen(
            data: (apps) {
              if (apps.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
              final idx = _selectedAppIndex.clamp(0, apps.length - 1);
              return SliverToBoxAdapter(
                child: _DocumentChecklistSection(
                  tr: tr,
                  lang: lang,
                  app: apps[idx],
                  ref: ref,
                ),
              );
            },
            orElse: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
          ),
          SliverToBoxAdapter(child: _NeedHelpCTA(tr: tr)),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sliver 1 — Hero Banner
// ---------------------------------------------------------------------------

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.tr, required this.user});

  final Map<String, String> tr;
  final firebase_auth.User? user;

  String _greeting(Map<String, String> tr) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return tr.t('greeting_morning');
    if (hour >= 12 && hour < 18) return tr.t('greeting_afternoon');
    return tr.t('greeting_evening');
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _greeting(tr);
    final displayName = user?.displayName;
    final firstName =
        (displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim().split(' ').first
            : null;

    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surface,
      title: const Text(
        'VisaGuide',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.surface,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Image.asset(
              'assets/images/hero_banner.png',
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
            // Dark overlay for text readability
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xCC1565C0), Color(0x881565C0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            // Content
            SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.surface,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      if (firstName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '$firstName! \u{1F44B}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.surface,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        tr.t('dashboard_subtitle'),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: Color(0xB3FFFFFF),
                          height: 1.4,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      const Spacer(),
                      // New Application button
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/application/new'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.primary,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppRadius.full),
                              ),
                            ),
                            elevation: 0,
                            textStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: Text(tr.t('new_application')),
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

// ---------------------------------------------------------------------------
// Sliver 2 — Visa Type Cards
// ---------------------------------------------------------------------------

class _VisaTypeSection extends ConsumerStatefulWidget {
  const _VisaTypeSection({required this.tr});

  final Map<String, String> tr;

  @override
  ConsumerState<_VisaTypeSection> createState() => _VisaTypeSectionState();
}

class _VisaTypeSectionState extends ConsumerState<_VisaTypeSection> {
  String? _loadingVisaTypeId;

  Future<void> _createApplication(String visaTypeId) async {
    if (_loadingVisaTypeId != null) return;
    setState(() => _loadingVisaTypeId = visaTypeId);
    try {
      final app = await ref
          .read(applicationCreatorProvider.notifier)
          .create(visaTypeId);
      if (mounted) context.push('/application/${app.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingVisaTypeId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr.t('choose_visa_type'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/application/new'),
                child: Text(
                  tr.t('view_all'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 220,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _VisaCard(
                  illustration: Image.asset(
                    'assets/images/visa_schengen.png',
                    fit: BoxFit.cover,
                  ),
                  accentColor: AppColors.primary,
                  name: tr.t('visa_schengen'),
                  subtitle: tr.t('visa_schengen_subtitle'),
                  isLoading: false,
                  onTap: () => context.push('/schengen-select'),
                ),
                _VisaCard(
                  illustration: Image.asset(
                    'assets/images/visa_us_b1b2.png',
                    fit: BoxFit.cover,
                  ),
                  accentColor: AppColors.secondary,
                  name: tr.t('visa_us_b1b2'),
                  subtitle: tr.t('visa_us_b1b2_subtitle'),
                  isLoading: _loadingVisaTypeId == 'us_b1b2',
                  onTap: () => _createApplication('us_b1b2'),
                ),
                _VisaCard(
                  illustration: Image.asset(
                    'assets/images/visa_us_f1.png',
                    fit: BoxFit.cover,
                  ),
                  accentColor: const Color(0xFF5E35B1),
                  name: tr.t('visa_us_f1'),
                  subtitle: tr.t('visa_us_f1_subtitle'),
                  isLoading: _loadingVisaTypeId == 'us_f1',
                  onTap: () => _createApplication('us_f1'),
                ),
                _VisaCard(
                  illustration: Image.asset(
                    'assets/images/visa_uk_visitor.png',
                    fit: BoxFit.cover,
                  ),
                  accentColor: const Color(0xFFD84315),
                  name: tr.t('visa_uk_visitor'),
                  subtitle: tr.t('visa_uk_visitor_subtitle'),
                  isLoading: _loadingVisaTypeId == 'uk_visitor',
                  onTap: () => _createApplication('uk_visitor'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisaCard extends StatelessWidget {
  const _VisaCard({
    required this.illustration,
    required this.accentColor,
    required this.name,
    required this.subtitle,
    required this.isLoading,
    required this.onTap,
  });

  final Widget illustration;
  final Color accentColor;
  final String name;
  final String subtitle;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 158,
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
              ),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: illustration,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: isLoading
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accentColor,
                            ),
                          )
                        : Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.surface,
                              size: 14,
                            ),
                          ),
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

// ---------------------------------------------------------------------------
// Sliver 3 — My Application
// ---------------------------------------------------------------------------

class _MyApplicationSection extends StatelessWidget {
  const _MyApplicationSection({
    required this.tr,
    required this.lang,
    required this.applicationsAsync,
    required this.selectedIndex,
    required this.pageController,
    required this.onIndexChanged,
  });

  final Map<String, String> tr;
  final String lang;
  final AsyncValue<List<Application>> applicationsAsync;
  final int selectedIndex;
  final PageController pageController;
  final ValueChanged<int> onIndexChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr.t('home_title'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/applications'),
                child: Text(
                  tr.t('view_all'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          applicationsAsync.when(
            loading: () => _ShimmerCard(),
            error: (e, _) => _ErrorCard(message: e.toString()),
            data: (apps) {
              if (apps.isEmpty) {
                return _EmptyApplicationCard(tr: tr);
              }
              return Column(
                children: [
                  SizedBox(
                    height: apps.length == 1 ? null : 210,
                    child: apps.length == 1
                        ? _ApplicationCard(app: apps.first, tr: tr, lang: lang)
                        : PageView.builder(
                            controller: pageController,
                            itemCount: apps.length,
                            onPageChanged: onIndexChanged,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                              ),
                              child: _ApplicationCard(
                                app: apps[index],
                                tr: tr,
                                lang: lang,
                              ),
                            ),
                          ),
                  ),
                  if (apps.length > 1) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _PageDots(count: apps.length, current: selectedIndex),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      child: Text(
        message,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}

class _EmptyApplicationCard extends StatelessWidget {
  const _EmptyApplicationCard({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.flight_takeoff_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 40,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            tr.t('no_active_applications'),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.push('/application/new'),
            style: TextButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.full)),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(tr.t('start_application')),
          ),
        ],
      ),
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  const _ApplicationCard({required this.app, required this.tr, required this.lang});

  final Application app;
  final Map<String, String> tr;
  final String lang;

  String _visaLabel(String visaTypeId, String lang) {
    if (visaTypeId.startsWith('schengen_')) {
      return visaDisplayName(visaTypeId, lang);
    }
    return tr.t('visa_$visaTypeId');
  }

  String _flagEmoji(String visaTypeId) {
    if (visaTypeId.startsWith('us_')) return '\u{1F1FA}\u{1F1F8}';
    if (visaTypeId == 'uk_visitor') return '\u{1F1EC}\u{1F1E7}';
    if (visaTypeId.startsWith('schengen_')) {
      final code = visaTypeId.substring('schengen_'.length);
      return countryFlagEmoji(code);
    }
    return '\u{1F310}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed =
        app.documentChecklist.values.where((v) => v).length;
    final total = app.documentChecklist.length;
    final progress = total > 0 ? completed / total : 0.0;

    return GestureDetector(
      onTap: () => context.push('/application/${app.id}'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _flagEmoji(app.visaTypeId),
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _visaLabel(app.visaTypeId, lang),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
                _StatusChip(status: app.status, tr: tr),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr.t('overall_progress'),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.full),
                ),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$completed / $total ${tr.t('documents_required')}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.start,
              ),
              const SizedBox(height: AppSpacing.xs),
              if (app.appointmentDate != null)
                _AppointmentBadge(
                  appointmentDate: app.appointmentDate!,
                  tr: tr,
                )
              else
                _AddAppointmentPrompt(app: app, tr: tr, ref: ref),
            ],
          ],
        ),
      ),
    );
  }
}

class _AppointmentBadge extends StatelessWidget {
  const _AppointmentBadge({
    required this.appointmentDate,
    required this.tr,
  });

  final DateTime appointmentDate;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysUntil = appointmentDate.difference(today).inDays;

    final Color color;
    final String label;

    if (daysUntil < 0) {
      color = AppColors.textHint;
      label = tr.t('appointment_passed');
    } else if (daysUntil == 1) {
      color = AppColors.error;
      label = '⚠️ ${tr.t('appointment_one_day_remaining')}';
    } else if (daysUntil <= 7) {
      color = AppColors.error;
      label = '⚠️ ${tr.t('appointment_days_remaining').replaceAll('{n}', daysUntil.toString())}';
    } else if (daysUntil <= 30) {
      color = AppColors.warning;
      label = tr.t('appointment_days_remaining').replaceAll('{n}', daysUntil.toString());
    } else {
      color = AppColors.success;
      label = tr.t('appointment_days_remaining').replaceAll('{n}', daysUntil.toString());
    }

    return Row(
      children: [
        Icon(Icons.event_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: daysUntil >= 0 && daysUntil <= 7
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: color,
            ),
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}

class _AddAppointmentPrompt extends StatelessWidget {
  const _AddAppointmentPrompt({
    required this.app,
    required this.tr,
    required this.ref,
  });

  final Application app;
  final Map<String, String> tr;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 30)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
        );
        if (picked != null) {
          await ref
              .read(appointmentDateUpdaterProvider.notifier)
              .setDate(app.id, picked);
          NotificationService.scheduleAppointmentReminders(
            app.id,
            picked,
            app.documentChecklist.values.where((v) => !v).length,
          );
        }
      },
      child: Text(
        tr.t('appointment_add_date_prompt'),
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontStyle: FontStyle.italic,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.tr});

  final ApplicationStatus status;
  final Map<String, String> tr;

  Color _color(BuildContext context) => switch (status) {
        ApplicationStatus.draft => Theme.of(context).colorScheme.onSurfaceVariant,
        ApplicationStatus.inProgress => AppColors.warning,
        ApplicationStatus.submitted => Theme.of(context).colorScheme.primary,
        ApplicationStatus.approved => AppColors.success,
        ApplicationStatus.rejected => AppColors.error,
      };

  String _label() => switch (status) {
        ApplicationStatus.draft => tr.t('status_draft'),
        ApplicationStatus.inProgress => tr.t('status_in_progress'),
        ApplicationStatus.submitted => tr.t('status_submitted'),
        ApplicationStatus.approved => tr.t('status_approved'),
        ApplicationStatus.rejected => tr.t('document_status_rejected'),
      };

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.full)),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        _label(),
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sliver 4 — Document Checklist
// ---------------------------------------------------------------------------

class _DocumentChecklistSection extends StatelessWidget {
  const _DocumentChecklistSection({
    required this.tr,
    required this.lang,
    required this.app,
    required this.ref,
  });

  final Map<String, String> tr;
  final String lang;
  final Application app;
  final WidgetRef ref;

  IconData _categoryIcon(String category) => switch (category) {
        'identity' => Icons.badge_outlined,
        'financial' => Icons.account_balance_outlined,
        'travel' => Icons.flight_outlined,
        'employment' => Icons.work_outline,
        'academic' => Icons.school_outlined,
        'insurance' => Icons.health_and_safety_outlined,
        'form' => Icons.description_outlined,
        _ => Icons.insert_drive_file_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final visaReqList = visaRequirements.where(
      (v) => v.visaTypeId == app.visaTypeId,
    );

    // For schengen_XX visa types we won't find an exact match — fall back gracefully
    final visaReq = visaReqList.isNotEmpty ? visaReqList.first : null;
    if (visaReq == null) return const SizedBox.shrink();

    final required = visaReq.documents.where((d) => d.isRequired).toList();
    final optional = visaReq.documents.where((d) => !d.isRequired).toList();
    final topDocs = [...required, ...optional].take(4).toList();

    final submissionsAsync = ref.watch(documentSubmissionsProvider(app.id));

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr.t('doc_checklist'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/application/${app.id}'),
                child: Text(
                  tr.t('view_all'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          submissionsAsync.when(
            loading: () => Column(
              children: List.generate(
                4,
                (i) => Container(
                  height: 68,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (submissions) => Column(
              children: topDocs
                  .map(
                    (doc) => _DocItem(
                      doc: doc,
                      lang: lang,
                      submission: submissions[doc.id],
                      tr: tr,
                      appId: app.id,
                      icon: _categoryIcon(doc.category),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocItem extends StatelessWidget {
  const _DocItem({
    required this.doc,
    required this.lang,
    required this.submission,
    required this.tr,
    required this.appId,
    required this.icon,
  });

  final DocumentRequirement doc;
  final String lang;
  final DocumentSubmission? submission;
  final Map<String, String> tr;
  final String appId;
  final IconData icon;

  String _docName() {
    return switch (lang) {
      'ar' => doc.nameAr,
      'en' => doc.nameEn,
      _ => doc.nameTr,
    };
  }

  ({Color color, IconData icon, String label}) _statusInfo(BuildContext context) {
    final status = submission?.status;
    return switch (status) {
      DocumentStatus.uploaded => (
          color: Theme.of(context).colorScheme.primary,
          icon: Icons.circle,
          label: tr.t('document_status_uploaded'),
        ),
      DocumentStatus.pendingVerification => (
          color: AppColors.warning,
          icon: Icons.circle,
          label: tr.t('document_status_pending_verification'),
        ),
      DocumentStatus.verified => (
          color: AppColors.success,
          icon: Icons.check_circle_rounded,
          label: tr.t('document_status_verified'),
        ),
      DocumentStatus.rejected => (
          color: AppColors.error,
          icon: Icons.cancel_rounded,
          label: tr.t('document_status_rejected'),
        ),
      _ => (
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          icon: Icons.circle,
          label: tr.t('document_status_pending'),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final info = _statusInfo(context);

    return GestureDetector(
      onTap: () => context.push('/application/$appId/document/${doc.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _docName(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    info.label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: info.color,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              info.icon,
              color: info.color,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Page Indicator Dots
// ---------------------------------------------------------------------------

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == current ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == current ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
            borderRadius: const BorderRadius.all(
              Radius.circular(AppRadius.full),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sliver 5 — Need Help CTA
// ---------------------------------------------------------------------------

class _NeedHelpCTA extends StatelessWidget {
  const _NeedHelpCTA({required this.tr});

  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr.t('need_help'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.surface,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 4),
                Text(
                  tr.t('need_help_desc'),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xCCFFFFFF),
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr.t('coming_soon'))),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(AppRadius.full),
                      ),
                    ),
                    elevation: 0,
                    textStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(tr.t('get_expert_review')),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Opacity(
            opacity: 0.3,
            child: const Icon(
              Icons.lightbulb_rounded,
              color: AppColors.surface,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }
}
