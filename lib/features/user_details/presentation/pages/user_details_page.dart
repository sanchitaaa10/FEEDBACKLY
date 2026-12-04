import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/step_progress_bar.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_event.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../bloc/user_details_bloc.dart';
import '../bloc/user_details_event.dart';
import '../bloc/user_details_state.dart';

/// Screen 2: Collects and validates reporter/user contact details.
class UserDetailsPage extends StatefulWidget {
  const UserDetailsPage({super.key});

  @override
  State<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _orgController = TextEditingController();
  final _roleController = TextEditingController();

  bool _didPrefill = false;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthenticationBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<UserDetailsBloc>().add(UserDetailsLoaded(authState.user));
    }
  }

  void _applyPrefill(UserDetailsState state) {
    if (_didPrefill) return;
    if (state.user != null) {
      _nameController.text = state.user!.name;
      _emailController.text = state.user!.email;
      _phoneController.text = state.user!.phone;
      _orgController.text = state.user!.organization ?? '';
      _roleController.text = state.user!.designation ?? '';
      _didPrefill = true;
    } else if (state.status == UserDetailsStatus.ready) {
      if (_nameController.text.isEmpty) {
        _nameController.text = state.prefilledName;
      }
      if (_emailController.text.isEmpty) {
        _emailController.text = state.prefilledEmail;
      }
      _didPrefill = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _orgController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  void _onContinue(String googleUid) {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return;

    context.read<UserDetailsBloc>().add(
          UserDetailsSubmitted(
            googleUid: googleUid,
            name: _nameController.text,
            email: _emailController.text,
            phone: _phoneController.text,
            organization: _orgController.text,
            designation: _roleController.text,
          ),
        );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await ConfirmationDialog.show(
      context,
      title: 'Sign Out?',
      message:
          'You can sign back in anytime using your authorized owner Google account.',
      confirmLabel: 'Sign Out',
      icon: LucideIcons.logOut,
    );
    if (ok && context.mounted) {
      context.read<AuthenticationBloc>().add(const AuthSignOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthenticationBloc>().state;
    final authUser =
        authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FEEDBACKLY'),
        actions: [
          IconButton(
            tooltip: 'Feedback Dashboard',
            onPressed: () => context.push(AppRoutes.dashboard),
            icon: const Icon(LucideIcons.layoutDashboard, size: 21),
          ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(LucideIcons.logOut, size: 20),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocConsumer<UserDetailsBloc, UserDetailsState>(
        listener: (context, state) {
          _applyPrefill(state);
          if (state.status == UserDetailsStatus.saved) {
            context.push(AppRoutes.bugDescription);
          } else if (state.status == UserDetailsStatus.failure &&
              state.errorMessage != null) {
            AppSnackBar.show(
              context,
              message: state.errorMessage!,
              type: AppSnackBarType.error,
            );
          }
        },
        builder: (context, state) {
          _applyPrefill(state);
          final isSaving = state.status == UserDetailsStatus.saving;
          final fieldErrors = state.fieldErrors;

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
                      currentStep: 1,
                      totalSteps: 3,
                      stepLabel: 'User Details',
                    ),
                    const SizedBox(height: 24),

                    Text(
                      "Let's get to know you",
                      style: theme.textTheme.headlineMedium,
                    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.08),

                    const SizedBox(height: 8),

                    Text(
                      'Tell us a little about yourself before submitting your feedback.',
                      style: theme.textTheme.bodyMedium,
                    ),

                    if (authUser != null) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.secondary,
                              child: Text(
                                (authUser.displayName?.isNotEmpty ?? false)
                                    ? authUser.displayName![0].toUpperCase()
                                    : authUser.email[0].toUpperCase(),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Verified Google Account',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    authUser.email,
                                    style: theme.textTheme.titleSmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              LucideIcons.badgeCheck,
                              color: AppColors.success,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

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
                            controller: _nameController,
                            label: 'Full Name *',
                            hint: 'e.g. Alex Morgan',
                            prefixIcon: LucideIcons.user,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            errorText: fieldErrors['name'],
                            validator: Validators.validateName,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _emailController,
                            label: 'Email Address *',
                            hint: 'name@company.com',
                            prefixIcon: LucideIcons.mail,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            errorText: fieldErrors['email'],
                            validator: Validators.validateEmail,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _phoneController,
                            label: 'Phone Number *',
                            hint: '+1 (555) 234-5678',
                            prefixIcon: LucideIcons.phone,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.telephoneNumber],
                            errorText: fieldErrors['phone'],
                            validator: Validators.validatePhone,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _orgController,
                            label: 'Organization / Company (Optional)',
                            hint: 'e.g. Acme Studio',
                            prefixIcon: LucideIcons.building2,
                            textInputAction: TextInputAction.next,
                            errorText: fieldErrors['organization'],
                            validator: (v) => Validators.validateOptionalText(
                              v,
                              fieldLabel: 'Organization',
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _roleController,
                            label: 'Role / Designation (Optional)',
                            hint: 'e.g. QA Engineer, Product Manager',
                            prefixIcon: LucideIcons.briefcase,
                            textInputAction: TextInputAction.done,
                            errorText: fieldErrors['designation'],
                            validator: (v) => Validators.validateOptionalText(
                              v,
                              fieldLabel: 'Role / Designation',
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms, duration: 350.ms),

                    const SizedBox(height: 24),

                    PrimaryButton(
                      label: 'Continue',
                      icon: LucideIcons.arrowRight,
                      isLoading: isSaving,
                      onPressed: authUser == null
                          ? null
                          : () => _onContinue(authUser.uid),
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
