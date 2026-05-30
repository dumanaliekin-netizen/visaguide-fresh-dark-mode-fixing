import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/data/models/document_submission.dart';
import 'package:visaguide/data/visa_requirements.dart';
import 'package:visaguide/features/application/providers/application_provider.dart';
import 'package:visaguide/features/application/providers/document_provider.dart';
import 'package:visaguide/shared/providers/language_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DocumentDetailScreen extends ConsumerWidget {
  const DocumentDetailScreen({
    super.key,
    required this.applicationId,
    required this.docId,
  });

  final String applicationId;
  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    final lang = ref.watch(languageProvider);
    final appAsync = ref.watch(singleApplicationProvider(applicationId));
    final submissionsAsync =
        ref.watch(documentSubmissionsProvider(applicationId));

    return appAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(tr.t('error_unknown'), style: AppTextStyles.bodyMedium),
        ),
      ),
      data: (app) {
        if (app == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
                tr.t('error_unknown'),
                style: AppTextStyles.bodyMedium,
              ),
            ),
          );
        }

        final visaReq = visaRequirements.firstWhere(
          (v) => v.visaTypeId == app.visaTypeId,
          orElse: () => VisaRequirement(
            visaTypeId: app.visaTypeId,
            nameEn: app.visaTypeId,
            nameTr: app.visaTypeId,
            nameAr: app.visaTypeId,
            documents: const [],
          ),
        );

        final docReq = visaReq.documents.firstWhere(
          (d) => d.id == docId,
          orElse: () => DocumentRequirement(
            id: docId,
            nameEn: docId,
            nameTr: docId,
            nameAr: docId,
            descriptionEn: '',
            descriptionTr: '',
            descriptionAr: '',
            isRequired: false,
            category: 'other',
          ),
        );

        final docName = switch (lang) {
          'en' => docReq.nameEn,
          'ar' => docReq.nameAr,
          _ => docReq.nameTr,
        };

        final docDescription = switch (lang) {
          'en' => docReq.descriptionEn,
          'ar' => docReq.descriptionAr,
          _ => docReq.descriptionTr,
        };

        final submissions =
            submissionsAsync.whenData((s) => s).valueOrNull ?? {};
        final submission = submissions[docId];

        return Scaffold(
          appBar: AppBar(
            title: Text(
              docName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  top: AppSpacing.md,
                  bottom: 100,
                ),
                children: [
                  _DocumentHeader(
                    name: docName,
                    isRequired: docReq.isRequired,
                    tr: tr,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _DescriptionCard(description: docDescription),
                  const SizedBox(height: AppSpacing.md),
                  if (submission != null)
                    _SubmissionSection(
                      submission: submission,
                      tr: tr,
                      applicationId: applicationId,
                      docId: docId,
                    ),
                ],
              ),
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.lg,
                child: _UploadButton(
                  applicationId: applicationId,
                  docId: docId,
                  tr: tr,
                  submission: submission,
                  documentType: docReq.nameEn,
                  visaType: app.visaTypeId,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Document header — name + required/optional badge
// ---------------------------------------------------------------------------

class _DocumentHeader extends StatelessWidget {
  const _DocumentHeader({
    required this.name,
    required this.isRequired,
    required this.tr,
  });

  final String name;
  final bool isRequired;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              name,
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.start,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _RequiredBadge(isRequired: isRequired, tr: tr),
        ],
      ),
    );
  }
}

class _RequiredBadge extends StatelessWidget {
  const _RequiredBadge({required this.isRequired, required this.tr});

  final bool isRequired;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    final color = isRequired
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final bgColor = isRequired
        ? Theme.of(context).colorScheme.primaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHigh;
    final label = isRequired
        ? tr.t('documents_required')
        : tr.t('documents_optional');

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius:
            const BorderRadius.all(Radius.circular(AppRadius.full)),
        border: Border.all(color: color.withAlpha(77)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Description card
// ---------------------------------------------------------------------------

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    if (description.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        description,
        style: AppTextStyles.bodyMedium.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.6,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Submission section — shows status, thumbnail, actions, and verification result
// ---------------------------------------------------------------------------

class _SubmissionSection extends StatelessWidget {
  const _SubmissionSection({
    required this.submission,
    required this.tr,
    required this.applicationId,
    required this.docId,
  });

  final DocumentSubmission submission;
  final Map<String, String> tr;
  final String applicationId;
  final String docId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StatusCard(submission: submission, tr: tr),
        const SizedBox(height: AppSpacing.sm),
        _DocumentActions(
          submission: submission,
          tr: tr,
          applicationId: applicationId,
          docId: docId,
        ),
        if (submission.status == DocumentStatus.verified ||
            submission.status == DocumentStatus.rejected) ...[
          const SizedBox(height: AppSpacing.md),
          _VerificationResultCard(submission: submission, tr: tr),
        ],
      ],
    );
  }
}

class _DocumentActions extends ConsumerStatefulWidget {
  const _DocumentActions({
    required this.submission,
    required this.tr,
    required this.applicationId,
    required this.docId,
  });

  final DocumentSubmission submission;
  final Map<String, String> tr;
  final String applicationId;
  final String docId;

  @override
  ConsumerState<_DocumentActions> createState() => _DocumentActionsState();
}

class _DocumentActionsState extends ConsumerState<_DocumentActions> {
  bool _isDeleting = false;

  Future<void> _viewDocument() async {
    final url = widget.submission.storageUrl;
    if (url == null) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      pageBuilder: (dialogContext, _, __) => _DocumentViewerPage(
        url: url,
        storagePath: widget.submission.storagePath,
        tr: widget.tr,
      ),
    );
  }

  Future<void> _deleteDocument() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          widget.tr.t('delete_confirm_title'),
          style: AppTextStyles.titleLarge,
        ),
        content: Text(
          widget.tr.t('delete_confirm_message'),
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(widget.tr.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(widget.tr.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await ref.read(documentUploaderProvider.notifier).delete(
            appId: widget.applicationId,
            docId: widget.docId,
            storagePath: widget.submission.storagePath,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.tr.t('document_deleted'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = widget.submission.storageUrl != null;
    return Row(
      children: [
        if (hasUrl) ...[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _viewDocument,
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: Text(widget.tr.t('view_document')),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
                padding:
                    const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                textStyle: AppTextStyles.labelMedium,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isDeleting ? null : _deleteDocument,
            icon: _isDeleting
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.error),
                    ),
                  )
                : const Icon(Icons.delete_outline, size: 16),
            label: Text(widget.tr.t('delete_document')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              textStyle: AppTextStyles.labelMedium,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.submission, required this.tr});

  final DocumentSubmission submission;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (submission.storageUrl != null)
            _ThumbnailImage(
              url: submission.storageUrl!,
              semanticLabel: tr.t('document_thumbnail_label'),
            ),
          if (submission.storageUrl != null)
            const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (submission.status == DocumentStatus.pendingVerification)
                  _VerifyingIndicator(
                    label: tr.t('document_status_pending_verification'),
                  )
                else
                  _InlineStatusBadge(status: submission.status, tr: tr),
                if (submission.uploadedAt != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _formatDate(submission.uploadedAt!),
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.start,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }
}

class _ThumbnailImage extends StatelessWidget {
  const _ThumbnailImage({required this.url, required this.semanticLabel});

  final String url;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
      child: Image.network(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        errorBuilder: (_, __, ___) => Container(
          width: 60,
          height: 60,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.broken_image_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _InlineStatusBadge extends StatelessWidget {
  const _InlineStatusBadge({required this.status, required this.tr});

  final DocumentStatus status;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (color, bgColor, icon, key) = switch (status) {
      DocumentStatus.pending => (
          cs.onSurfaceVariant,
          cs.surfaceContainerHigh,
          Icons.schedule,
          'document_status_pending',
        ),
      DocumentStatus.uploaded => (
          cs.onSecondaryContainer,
          cs.secondaryContainer,
          Icons.cloud_done_outlined,
          'document_status_uploaded',
        ),
      DocumentStatus.pendingVerification => (
          cs.onSecondaryContainer,
          cs.secondaryContainer,
          Icons.hourglass_empty,
          'document_status_pending_verification',
        ),
      DocumentStatus.verified => (
          AppColors.success,
          AppColors.success.withAlpha(30),
          Icons.check_circle_outline,
          'document_status_verified',
        ),
      DocumentStatus.rejected => (
          cs.onErrorContainer,
          cs.errorContainer,
          Icons.cancel_outlined,
          'document_status_rejected',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius:
            const BorderRadius.all(Radius.circular(AppRadius.full)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            tr.t(key),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifyingIndicator extends StatelessWidget {
  const _VerifyingIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius:
            const BorderRadius.all(Radius.circular(AppRadius.full)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Verification result card
// ---------------------------------------------------------------------------

class _VerificationResultCard extends StatelessWidget {
  const _VerificationResultCard({
    required this.submission,
    required this.tr,
  });

  final DocumentSubmission submission;
  final Map<String, String> tr;

  @override
  Widget build(BuildContext context) {
    final result = submission.verificationResult;
    final isVerified = submission.status == DocumentStatus.verified;

    final isValid = result?['isValid'] as bool? ?? isVerified;
    final confidence = (result?['confidence'] as num?)?.toDouble();
    final issues = (result?['issues'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    final suggestions = (result?['suggestions'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];

    final cs = Theme.of(context).colorScheme;
    final headerColor = isValid ? AppColors.success : cs.error;
    final headerBg = isValid ? AppColors.success.withAlpha(30) : cs.errorContainer;
    final headerIcon = isValid ? Icons.check_circle : Icons.cancel;
    final headerLabel =
        isValid ? tr.t('verification_valid') : tr.t('verification_invalid');

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            color: headerBg,
            child: Row(
              children: [
                Icon(headerIcon, color: headerColor, size: 24),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  headerLabel,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: headerColor,
                  ),
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
          if (confidence != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Text(
                    tr.t('verification_confidence'),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(confidence * 100).round()}%',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: headerColor,
                    ),
                  ),
                ],
              ),
            ),
          if (issues.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Text(
                tr.t('verification_issues'),
                style: AppTextStyles.labelMedium.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.start,
              ),
            ),
            ...issues.map(
              (issue) => Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 14,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        issue,
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (suggestions.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Text(
                tr.t('verification_suggestions'),
                style: AppTextStyles.labelMedium.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.start,
              ),
            ),
            ...suggestions.map(
              (suggestion) => Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 14,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        suggestion,
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// In-app document viewer page
// ---------------------------------------------------------------------------

class _DocumentViewerPage extends StatefulWidget {
  const _DocumentViewerPage({
    required this.url,
    required this.storagePath,
    required this.tr,
  });

  final String url;
  final String? storagePath;
  final Map<String, String> tr;

  static bool _isImage(String? path) {
    if (path == null) return false;
    final ext = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'heic', 'heif', 'gif', 'webp']
        .contains(ext);
  }

  static bool _isPdf(String? path) {
    if (path == null) return false;
    return path.split('.').last.toLowerCase() == 'pdf';
  }

  @override
  State<_DocumentViewerPage> createState() => _DocumentViewerPageState();
}

class _DocumentViewerPageState extends State<_DocumentViewerPage> {
  late final WebViewController _webViewController;
  bool _isWebViewLoading = true;

  @override
  void initState() {
    super.initState();
    if (_DocumentViewerPage._isPdf(widget.storagePath)) {
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) => setState(() => _isWebViewLoading = true),
            onPageFinished: (_) => setState(() => _isWebViewLoading = false),
            onWebResourceError: (_) => setState(() => _isWebViewLoading = false),
          ),
        )
        ..loadRequest(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isImage = _DocumentViewerPage._isImage(widget.storagePath);
    final isPdf = _DocumentViewerPage._isPdf(widget.storagePath);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.tr.t('view_document'),
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: isImage
            ? InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.network(
                    widget.url,
                    fit: BoxFit.contain,
                    loadingBuilder: (_, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.tr.t('error_unknown'),
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : isPdf
                ? Stack(
                    children: [
                      WebViewWidget(controller: _webViewController),
                      if (_isWebViewLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                    ],
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.insert_drive_file_outlined,
                          color: Colors.white54,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            widget.tr.t('preview_unavailable'),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Upload button + bottom sheet
// ---------------------------------------------------------------------------

class _UploadButton extends ConsumerStatefulWidget {
  const _UploadButton({
    required this.applicationId,
    required this.docId,
    required this.tr,
    required this.submission,
    required this.documentType,
    required this.visaType,
  });

  final String applicationId;
  final String docId;
  final Map<String, String> tr;
  final DocumentSubmission? submission;
  final String documentType;
  final String visaType;

  @override
  ConsumerState<_UploadButton> createState() => _UploadButtonState();
}

class _UploadButtonState extends ConsumerState<_UploadButton> {
  bool _isUploading = false;

  Future<void> _uploadFile(File file) async {
    setState(() => _isUploading = true);
    try {
      await ref.read(documentUploaderProvider.notifier).upload(
            appId: widget.applicationId,
            docId: widget.docId,
            file: file,
            documentType: widget.documentType,
            visaType: widget.visaType,
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (xFile == null) return;
    await _uploadFile(File(xFile.path));
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'heic', 'doc', 'docx'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    await _uploadFile(File(result.files.single.path!));
  }

  void _showPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(sheetContext).colorScheme.outlineVariant,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(AppRadius.full)),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: Theme.of(sheetContext).colorScheme.primary,
                ),
                title: Text(
                  widget.tr.t('take_photo'),
                  style: AppTextStyles.titleMedium,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: Theme.of(sheetContext).colorScheme.primary,
                ),
                title: Text(
                  widget.tr.t('choose_from_gallery'),
                  style: AppTextStyles.titleMedium,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.folder_outlined,
                  color: Theme.of(sheetContext).colorScheme.primary,
                ),
                title: Text(
                  widget.tr.t('choose_from_documents'),
                  style: AppTextStyles.titleMedium,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickDocument();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPendingVerification =
        widget.submission?.status == DocumentStatus.pendingVerification;
    final isDisabled = _isUploading || isPendingVerification;

    return ElevatedButton.icon(
      onPressed: isDisabled ? null : _showPickerSheet,
      icon: _isUploading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          : const Icon(Icons.upload_outlined),
      label: Text(widget.tr.t('upload_document')),
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        disabledBackgroundColor: Theme.of(context).colorScheme.onSurface.withAlpha(31),
        minimumSize: const Size(double.infinity, 52),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
        ),
        elevation: 2,
        shadowColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
