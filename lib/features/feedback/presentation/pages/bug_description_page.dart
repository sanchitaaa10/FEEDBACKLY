import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/step_progress_bar.dart';
import '../../../../models/feedback_model.dart';
import '../bloc/feedback_bloc.dart';
import '../bloc/feedback_event.dart';
import '../bloc/feedback_state.dart';
import '../widgets/category_chip_selector.dart';
import '../widgets/device_info_card.dart';
import '../widgets/severity_selector_cards.dart';

/// Screen 3: Structured bug description, severity, reproducibility & device capture.
class BugDescriptionPage extends StatefulWidget {
  const BugDescriptionPage({super.key});

  @override
  State<BugDescriptionPage> createState() => _BugDescriptionPageState();
}

class _BugDescriptionPageState extends State<BugDescriptionPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _expectedController;
  late final TextEditingController _actualController;
  late final TextEditingController _stepsController;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<FeedbackBloc>();
    final draft = bloc.state.draft;
    _titleController = TextEditingController(text: draft.title);
    _descriptionController = TextEditingController(text: draft.description);
    _expectedController = TextEditingController(text: draft.expectedResult);
    _actualController = TextEditingController(text: draft.actualResult);
    _stepsController = TextEditingController(text: draft.reproductionSteps);

    bloc.add(const FeedbackInitialized());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _expectedController.dispose();
    _actualController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _syncAndContinue() {
    final bloc = context.read<FeedbackBloc>();
    bloc.add(
      FeedbackDraftUpdated(
        title: _titleController.text,
        description: _descriptionController.text,
        expectedResult: _expectedController.text,
        actualResult: _actualController.text,
        reproductionSteps: _stepsController.text,
      ),
    );

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    bloc.add(const FeedbackValidatedForMedia());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<FeedbackBloc, FeedbackState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == FeedbackStatus.readyForMedia) {
            context.push(AppRoutes.mediaCollection);
          } else if (state.status == FeedbackStatus.validationError &&
              state.errorMessage != null) {
            AppSnackBar.show(
              context,
              message: state.errorMessage!,
              type: AppSnackBarType.warning,
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StepProgressBar(
                      currentStep: 2,
                      totalSteps: 3,
                      stepLabel: 'Bug Description',
                    ),
                    const SizedBox(height: 24),

                    Text(
                      "What's the issue?",
                      style: theme.textTheme.headlineMedium,
                    ).animate().fadeIn(duration: 300.ms),
                    const SizedBox(height: 8),
                    Text(
                      'Describe what happened. The more details you provide, the easier it is to investigate.',
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 22),

                    // 1. Category
                    Text('Feedback Category', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 10),
                    CategoryChipSelector(
                      selected: state.draft.category,
                      onSelected: (cat) => context
                          .read<FeedbackBloc>()
                          .add(FeedbackDraftUpdated(category: cat)),
                    ),

                    const SizedBox(height: 22),

                    // 2 & 3. Title & Description
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _titleController,
                            label: 'Bug Title *',
                            hint: 'Short summary of the problem',
                            prefixIcon: LucideIcons.fileText,
                            maxLength: AppConstants.maxTitleLength,
                            textInputAction: TextInputAction.next,
                            errorText: state.fieldErrors['title'],
                            validator: Validators.validateBugTitle,
                            onChanged: (v) => context
                                .read<FeedbackBloc>()
                                .add(FeedbackDraftUpdated(title: v)),
                          ),
                          const SizedBox(height: 18),
                          CustomTextField(
                            controller: _descriptionController,
                            label: 'Detailed Description *',
                            hint:
                                'Explain what happened, when it occurs, and any context...',
                            minLines: 4,
                            maxLines: 7,
                            maxLength: AppConstants.maxDescriptionLength,
                            helperText:
                                'Minimum ${AppConstants.minDescriptionLength} characters',
                            errorText: state.fieldErrors['description'],
                            validator: Validators.validateBugDescription,
                            onChanged: (v) => context
                                .read<FeedbackBloc>()
                                .add(FeedbackDraftUpdated(description: v)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // 4. Severity
                    Text('Severity', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 10),
                    SeveritySelectorCards(
                      selected: state.draft.severity,
                      onSelected: (sev) => context
                          .read<FeedbackBloc>()
                          .add(FeedbackDraftUpdated(severity: sev)),
                    ),

                    const SizedBox(height: 22),

                    // 5. Reproducibility
                    Text('Reproducibility', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: Reproducibility.values.map((rep) {
                        final isSelected = state.draft.reproducibility == rep;
                        return ChoiceChip(
                          label: Text(rep.label),
                          selected: isSelected,
                          onSelected: (_) => context
                              .read<FeedbackBloc>()
                              .add(FeedbackDraftUpdated(reproducibility: rep)),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 22),

                    // 6. Auto Device Info
                    DeviceInfoCard(deviceInfo: state.deviceInfo),

                    const SizedBox(height: 22),

                    // 7. Additional Context
                    Container(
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
                            'Additional Investigation Details',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Optional context that speeds up debugging.',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _expectedController,
                            label: 'Expected Result',
                            hint: 'What should have happened?',
                            maxLines: 2,
                            onChanged: (v) => context
                                .read<FeedbackBloc>()
                                .add(FeedbackDraftUpdated(expectedResult: v)),
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            controller: _actualController,
                            label: 'Actual Result',
                            hint: 'What actually happened instead?',
                            maxLines: 2,
                            onChanged: (v) => context
                                .read<FeedbackBloc>()
                                .add(FeedbackDraftUpdated(actualResult: v)),
                          ),
                          const SizedBox(height: 14),
                          CustomTextField(
                            controller: _stepsController,
                            label: 'Steps to Reproduce',
                            hint: '1. Open screen...\n2. Tap button...\n3. Observe...',
                            minLines: 3,
                            maxLines: 6,
                            onChanged: (v) => context
                                .read<FeedbackBloc>()
                                .add(FeedbackDraftUpdated(reproductionSteps: v)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    PrimaryButton(
                      label: 'Next: Attach Media',
                      icon: LucideIcons.arrowRight,
                      onPressed: _syncAndContinue,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
