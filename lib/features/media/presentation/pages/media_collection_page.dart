import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/step_progress_bar.dart';
import '../../../feedback/presentation/bloc/feedback_bloc.dart';
import '../../../feedback/presentation/bloc/feedback_event.dart';
import '../../../feedback/presentation/bloc/feedback_state.dart';
import '../../../user_details/presentation/bloc/user_details_bloc.dart';
import '../bloc/media_bloc.dart';
import '../bloc/media_event.dart';
import '../bloc/media_state.dart';
import '../widgets/media_attachment_card.dart';

/// Screen 4: Screenshot & video attachment collection + final feedback submission.
class MediaCollectionPage extends StatelessWidget {
  const MediaCollectionPage({super.key});

  Future<void> _showImageSourceSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attach Image or Screenshot',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(LucideIcons.image, color: AppColors.primary),
                  title: const Text('Choose from Photo Library'),
                  subtitle: const Text('PNG, JPG, WEBP up to 15 MB'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context
                        .read<MediaBloc>()
                        .add(const MediaPickImageRequested(ImageSource.gallery));
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.camera, color: AppColors.primary),
                  title: const Text('Take Photo with Camera'),
                  subtitle: const Text('Capture issue directly'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context
                        .read<MediaBloc>()
                        .add(const MediaPickImageRequested(ImageSource.camera));
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.folderOpen, color: AppColors.primary),
                  title: const Text('Browse Device Files'),
                  subtitle: const Text('Select screenshot or recording file'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context
                        .read<MediaBloc>()
                        .add(const MediaPickDocumentRequested());
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showVideoSourceSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attach Video Recording',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(LucideIcons.film, color: AppColors.primary),
                  title: const Text('Choose Video from Gallery'),
                  subtitle: const Text('MP4, MOV, M4V up to 60 MB'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context
                        .read<MediaBloc>()
                        .add(const MediaPickVideoRequested(ImageSource.gallery));
                  },
                ),
                ListTile(
                  leading: const Icon(LucideIcons.video, color: AppColors.primary),
                  title: const Text('Record Video with Camera'),
                  subtitle: const Text('Record up to 3 minutes'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context
                        .read<MediaBloc>()
                        .add(const MediaPickVideoRequested(ImageSource.camera));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context) {
    final user = context.read<UserDetailsBloc>().state.user;
    if (user == null) {
      AppSnackBar.show(
        context,
        message: 'Please save your user details before submitting.',
        type: AppSnackBarType.warning,
      );
      return;
    }
    final attachments = context.read<MediaBloc>().state.attachments;
    context.read<FeedbackBloc>().add(
          FeedbackSubmitted(
            user: user,
            attachments: attachments,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attach Evidence'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<MediaBloc, MediaState>(
            listener: (context, mediaState) {
              if (mediaState.status == MediaStatus.failure &&
                  mediaState.errorMessage != null) {
                AppSnackBar.show(
                  context,
                  message: mediaState.errorMessage!,
                  type: AppSnackBarType.error,
                );
              }
            },
          ),
          BlocListener<FeedbackBloc, FeedbackState>(
            listenWhen: (prev, curr) => prev.status != curr.status,
            listener: (context, feedbackState) {
              if (feedbackState.status == FeedbackStatus.submitted) {
                context.go(AppRoutes.thankYou);
              } else if (feedbackState.status == FeedbackStatus.failure &&
                  feedbackState.errorMessage != null) {
                AppSnackBar.show(
                  context,
                  message: feedbackState.errorMessage!,
                  type: AppSnackBarType.error,
                );
              }
            },
          ),
        ],
        child: BlocBuilder<MediaBloc, MediaState>(
          builder: (context, mediaState) {
            final isPicking = mediaState.status == MediaStatus.picking;
            final attachments = mediaState.attachments;

            return BlocBuilder<FeedbackBloc, FeedbackState>(
              builder: (context, feedbackState) {
                final isSubmitting =
                    feedbackState.status == FeedbackStatus.submitting;

                return SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const StepProgressBar(
                                currentStep: 3,
                                totalSteps: 3,
                                stepLabel: 'Media Evidence',
                              ),
                              const SizedBox(height: 24),

                              Text(
                                'Show us what happened',
                                style: theme.textTheme.headlineMedium,
                              ).animate().fadeIn(duration: 300.ms),
                              const SizedBox(height: 8),
                              Text(
                                'Attach screenshots or recordings to help us understand the issue.',
                                style: theme.textTheme.bodyMedium,
                              ),

                              const SizedBox(height: 22),

                              // Two prominent selection options
                              Row(
                                children: [
                                  Expanded(
                                    child: _MediaOptionCard(
                                      icon: LucideIcons.imagePlus,
                                      title: 'Upload Image / Screenshot',
                                      subtitle: 'PNG, JPG, WEBP',
                                      onTap: isPicking || isSubmitting
                                          ? null
                                          : () =>
                                              _showImageSourceSheet(context),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _MediaOptionCard(
                                      icon: LucideIcons.video,
                                      title: 'Upload Video',
                                      subtitle: 'MP4, MOV, M4V',
                                      onTap: isPicking || isSubmitting
                                          ? null
                                          : () =>
                                              _showVideoSourceSheet(context),
                                    ),
                                  ),
                                ],
                              ),

                              if (isPicking) ...[
                                const SizedBox(height: 16),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: const LinearProgressIndicator(
                                    minHeight: 5,
                                    color: AppColors.primary,
                                    backgroundColor: AppColors.secondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Processing selected media...',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],

                              const SizedBox(height: 24),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Attached Media (${attachments.length}/${AppConstants.maxMediaAttachments})',
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  if (attachments.isNotEmpty)
                                    TextButton(
                                      onPressed: isSubmitting
                                          ? null
                                          : () => context.read<MediaBloc>().add(
                                                const MediaCleared(
                                                  deleteFiles: true,
                                                ),
                                              ),
                                      child: const Text('Clear All'),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              if (attachments.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 28,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: const BoxDecoration(
                                          color: AppColors.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          LucideIcons.paperclip,
                                          color: AppColors.primaryDark,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No attachments added yet',
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Attachments are optional — you can submit feedback right away or add up to ${AppConstants.maxMediaAttachments} files.',
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                )
                              else
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: attachments.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.92,
                                  ),
                                  itemBuilder: (context, index) {
                                    return MediaAttachmentCard(
                                      media: attachments[index],
                                      onRemove: isSubmitting
                                          ? null
                                          : () => context.read<MediaBloc>().add(
                                                MediaAttachmentRemoved(index),
                                              ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          border: Border(
                            top: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: PrimaryButton(
                          label: 'Submit Feedback',
                          icon: LucideIcons.send,
                          isLoading: isSubmitting,
                          onPressed: isPicking || isSubmitting
                              ? null
                              : () => _submit(context),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MediaOptionCard extends StatelessWidget {
  const _MediaOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: theme.textTheme.titleSmall,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
