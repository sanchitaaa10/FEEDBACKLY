import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/google_sign_in_button.dart';

/// Screen 1: Google Sign-In & device-owner security gate.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _confirmOwnerReset(BuildContext context, String? ownerEmail) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Reset Authorized Owner?',
      message: ownerEmail != null && ownerEmail.isNotEmpty
          ? 'This device is currently bound to $ownerEmail. Resetting removes that binding so a different Google account can sign in.'
          : 'Resetting clears the current authorized owner binding on this device.',
      confirmLabel: 'Reset Owner',
      isDestructive: true,
      icon: LucideIcons.shieldAlert,
    );

    if (confirmed && context.mounted) {
      context.read<AuthenticationBloc>().add(const AuthOwnerResetRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: BlocConsumer<AuthenticationBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailureState) {
            AppSnackBar.show(
              context,
              message: state.message,
              type: AppSnackBarType.error,
            );
          } else if (state is AuthUnauthenticated && state.infoMessage != null) {
            AppSnackBar.show(
              context,
              message: state.infoMessage!,
              type: AppSnackBarType.info,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final boundEmail = switch (state) {
            AuthUnauthenticated s => s.boundOwnerEmail,
            AuthFailureState s => s.boundOwnerEmail,
            AuthAuthenticated s => s.boundOwnerEmail,
            _ => null,
          };
          final isFirebaseConfigured = switch (state) {
            AuthUnauthenticated s => s.isFirebaseConfigured,
            AuthFailureState s => s.isFirebaseConfigured,
            _ => true,
          };

          return Stack(
            children: [
              // Subtle animated ambient background orbs
              Positioned(
                top: -90,
                right: -60,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondary.withValues(alpha: 0.75),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(0.96, 0.96),
                      end: const Offset(1.06, 1.06),
                      duration: 3600.ms,
                      curve: Curves.easeInOut,
                    ),
              ),
              Positioned(
                bottom: -70,
                left: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.14),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(1.04, 1.04),
                      end: const Offset(0.95, 0.95),
                      duration: 4200.ms,
                      curve: Curves.easeInOut,
                    ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 40,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Brand Header
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/feedbackly_logo.svg',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'FEEDBACKLY',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          letterSpacing: 0.8,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        'Smart Bug & Feedback Suite',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ).animate().fadeIn(duration: 350.ms).slideY(
                                    begin: -0.15,
                                    end: 0,
                                  ),

                              const SizedBox(height: 28),

                              // Hero Illustration Card
                              Center(
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: AppColors.border),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.06),
                                        blurRadius: 24,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: SvgPicture.asset(
                                    'assets/images/login_illustration.svg',
                                    height: 190,
                                  ),
                                ),
                              )
                                  .animate()
                                  .fadeIn(delay: 100.ms, duration: 400.ms)
                                  .slideY(begin: 0.08, end: 0),

                              const SizedBox(height: 28),

                              // Headline & Supporting Copy
                              Text(
                                'Your feedback drives better experiences.',
                                style: theme.textTheme.displaySmall,
                              )
                                  .animate()
                                  .fadeIn(delay: 180.ms, duration: 400.ms)
                                  .slideY(begin: 0.1, end: 0),

                              const SizedBox(height: 12),

                              Text(
                                'Capture structured bug reports, attach screenshots or screen recordings, and securely export verified CSV insights with biometric protection.',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: AppColors.secondaryText,
                                  fontSize: 15,
                                ),
                              ).animate().fadeIn(delay: 240.ms, duration: 400.ms),

                              if (!isFirebaseConfigured) ...[
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.warningSoft,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.warning
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        LucideIcons.triangleAlert,
                                        color: AppColors.warning,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Firebase project config is not attached yet. Add google-services.json or GoogleService-Info.plist (see README.md) to enable live Google Sign-In.',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              if (boundEmail != null &&
                                  boundEmail.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary
                                        .withValues(alpha: 0.65),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        LucideIcons.lock,
                                        size: 16,
                                        color: AppColors.primaryDark,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Device bound to $boundEmail',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: isLoading
                                            ? null
                                            : () => _confirmOwnerReset(
                                                context, boundEmail),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text('Owner Reset'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const Spacer(),
                              const SizedBox(height: 24),

                              GoogleSignInButton(
                                isLoading: isLoading,
                                onPressed: () => context
                                    .read<AuthenticationBloc>()
                                    .add(const AuthSignInRequested()),
                              )
                                  .animate()
                                  .fadeIn(delay: 300.ms, duration: 400.ms)
                                  .slideY(begin: 0.12, end: 0),

                              const SizedBox(height: 14),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    LucideIcons.shieldCheck,
                                    size: 14,
                                    color: AppColors.secondaryText,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'Owner-locked via Firebase Auth & local encrypted SQLite storage',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
