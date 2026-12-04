import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../models/feedback_bundle.dart';
import '../../../feedback/domain/repositories/feedback_repository.dart';
import '../../../feedback/presentation/widgets/severity_selector_cards.dart';
import '../../../media/presentation/widgets/media_attachment_card.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';

/// Full inspection screen for a collected feedback entry, reporter, device & media.
class FeedbackDetailsPage extends StatefulWidget {
  const FeedbackDetailsPage({
    super.key,
    required this.feedbackId,
    this.initialBundle,
  });

  final int feedbackId;
  final FeedbackBundle? initialBundle;

  @override
  State<FeedbackDetailsPage> createState() => _FeedbackDetailsPageState();
}

class _FeedbackDetailsPageState extends State<FeedbackDetailsPage> {
  FeedbackBundle? _bundle;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialBundle != null) {
      _bundle = widget.initialBundle;
      _loading = false;
    } else {
      _fetchDetails();
    }
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result =
          await getIt<FeedbackRepository>().getFeedbackDetails(widget.feedbackId);
      if (mounted) {
        setState(() {
          _bundle = result;
          _loading = false;
          if (result == null) {
            _error = 'This feedback record no longer exists.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Unable to load feedback details.';
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Feedback Entry?',
      message:
          'This will permanently remove the feedback record and any attached local media files.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: LucideIcons.trash2,
    );

    if (confirmed && mounted) {
      context
          .read<DashboardBloc>()
          .add(DashboardDeleteRequested(widget.feedbackId));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_bundle?.feedback.feedbackUid ?? 'Feedback Details'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_bundle != null)
            IconButton(
              tooltip: 'Delete Feedback',
              onPressed: _confirmDelete,
              icon: const Icon(LucideIcons.trash2, color: AppColors.error),
            ),
        ],
      ),
      body: _loading
          ? const LoadingWidget(message: 'Loading report details...')
          : _error != null || _bundle == null
              ? ErrorState(
                  title: 'Report Unavailable',
                  message: _error ?? 'Could not load feedback record.',
                  onRetry: _fetchDetails,
                )
              : _buildContent(context, theme, _bundle!),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    FeedbackBundle bundle,
  ) {
    final fb = bundle.feedback;
    final user = bundle.user;
    final (sevColor, sevBg, sevIcon) =
        SeveritySelectorCards.styleFor(fb.severity);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Badges Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Pill(
                        label: fb.category.label,
                        bg: AppColors.secondary,
                        fg: AppColors.primaryDark,
                      ),
                      _Pill(
                        label: fb.severity.label,
                        bg: sevBg,
                        fg: sevColor,
                        icon: sevIcon,
                      ),
                      _Pill(
                        label: fb.reproducibility.label,
                        bg: AppColors.surfaceMuted,
                        fg: AppColors.primaryText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(fb.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.clock,
                        size: 14,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Submitted ${Formatters.formatDateTime(fb.createdAt)}',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Full Description & Expected/Actual/Steps
            _SectionCard(
              title: 'Bug Description',
              icon: LucideIcons.fileText,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fb.description, style: theme.textTheme.bodyLarge),
                  if (fb.expectedResult.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text('Expected Result', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(fb.expectedResult, style: theme.textTheme.bodyMedium),
                  ],
                  if (fb.actualResult.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text('Actual Result', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(fb.actualResult, style: theme.textTheme.bodyMedium),
                  ],
                  if (fb.reproductionSteps.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Steps to Reproduce',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fb.reproductionSteps,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Reporter Info
            _SectionCard(
              title: 'User Details',
              icon: LucideIcons.user,
              child: Column(
                children: [
                  _KeyValueRow('Name', user.name),
                  _KeyValueRow('Email', user.email),
                  _KeyValueRow('Phone', user.phone),
                  if (user.organization != null &&
                      user.organization!.isNotEmpty)
                    _KeyValueRow('Organization', user.organization!),
                  if (user.designation != null && user.designation!.isNotEmpty)
                    _KeyValueRow('Designation', user.designation!),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Device Info
            _SectionCard(
              title: 'Device Environment',
              icon: LucideIcons.smartphone,
              child: Column(
                children: [
                  _KeyValueRow('Device Model', fb.deviceModel),
                  _KeyValueRow('Operating System', fb.operatingSystem),
                  _KeyValueRow('OS Version', fb.osVersion),
                  _KeyValueRow('App Version', fb.appVersion),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Attachments
            _SectionCard(
              title: 'Media Attachments (${bundle.media.length})',
              icon: LucideIcons.paperclip,
              child: bundle.media.isEmpty
                  ? Text(
                      'No screenshots or videos were attached to this report.',
                      style: theme.textTheme.bodyMedium,
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bundle.media.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.92,
                      ),
                      itemBuilder: (context, index) {
                        return MediaAttachmentCard(media: bundle.media[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
