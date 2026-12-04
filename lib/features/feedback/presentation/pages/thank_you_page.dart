import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_event.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';

/// Screen 5: Submission confirmation with Lottie checkmark & compact summary.
class ThankYouPage extends StatelessWidget {
  const ThankYouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: BlocBuilder<FeedbackBloc, FeedbackState>(
        builder: (context, state) {
          final bundle = state.submittedBundle;
          if (bundle == null) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: PrimaryButton(
                    label: 'Go to Dashboard',
                    onPressed: () => context.go(AppRoutes.dashboard),
                  ),
                ),
              ),
            );
          }

          final fb = bundle.feedback;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Lottie Success Animation
                  SizedBox(
                    width: 156,
                    height: 156,
                    child: Lottie.asset(
                      'assets/animations/success_check.json',
                      repeat: false,
                      errorBuilder: (_, _, _) => Container(
                        decoration: const BoxDecoration(
                          color: AppColors.successSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          LucideIcons.check,
                          color: AppColors.success,
                          size: 64,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Feedback received!',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall,
                  ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.1),

                  const SizedBox(height: 10),

                  Text(
                    'Thank you for helping us build better experiences.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ).animate().fadeIn(delay: 100.ms, duration: 350.ms),

                  const SizedBox(height: 20),

                  // Generated Feedback ID Pill
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: fb.feedbackUid));
                      AppSnackBar.show(
                        context,
                        message: 'Feedback ID ${fb.feedbackUid} copied.',
                        type: AppSnackBarType.success,
                      );
                    },
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.hash,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            fb.feedbackUid,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.primaryDark,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            LucideIcons.copy,
                            size: 14,
                            color: AppColors.primaryDark,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Compact Summary Card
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
                        Text(
                          'Submission Summary',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        _SummaryRow(label: 'Title', value: fb.title),
                        const Divider(height: 20),
                        _SummaryRow(label: 'Category', value: fb.category.label),
                        const Divider(height: 20),
                        _SummaryRow(label: 'Severity', value: fb.severity.label),
                        const Divider(height: 20),
                        _SummaryRow(
                          label: 'Attachments',
                          value: '${bundle.media.length} file(s)',
                        ),
                        const Divider(height: 20),
                        _SummaryRow(
                          label: 'Submitted by',
                          value: bundle.user.name,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 180.ms, duration: 350.ms),

                  const SizedBox(height: 28),

                  PrimaryButton(
                    label: 'Submit Another Feedback',
                    icon: LucideIcons.plus,
                    onPressed: () {
                      context
                          .read<FeedbackBloc>()
                          .add(const FeedbackResetRequested());
                      context.read<MediaBloc>().add(const MediaCleared());
                      context.go(AppRoutes.userDetails);
                    },
                  ),

                  const SizedBox(height: 12),

                  SecondaryButton(
                    label: 'View All Feedback',
                    icon: LucideIcons.layoutDashboard,
                    onPressed: () {
                      context
                          .read<FeedbackBloc>()
                          .add(const FeedbackResetRequested());
                      context.read<MediaBloc>().add(const MediaCleared());
                      context.go(AppRoutes.dashboard);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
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
    );
  }
}
