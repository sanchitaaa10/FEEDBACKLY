import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../bloc/export_bloc.dart';
import '../bloc/export_event.dart';
import '../bloc/export_state.dart';

/// Biometric-protected CSV export screen.
class ExportPage extends StatefulWidget {
  const ExportPage({super.key});

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  @override
  void initState() {
    super.initState();
    context.read<ExportBloc>().add(const ExportScreenLoaded());
  }

  String _resolveOwnerLabel(AuthState authState) {
    if (authState is AuthAuthenticated) {
      return authState.user.email.isNotEmpty
          ? authState.user.email
          : authState.user.uid;
    }
    return 'Authorized Owner';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthenticationBloc>().state;
    final ownerLabel = _resolveOwnerLabel(authState);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Export'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<ExportBloc, ExportState>(
        listener: (context, state) {
          if (state.status == ExportStatus.success &&
              state.lastExportResult != null) {
            AppSnackBar.show(
              context,
              message:
                  'Exported ${state.lastExportResult!.recordCount} record(s) to CSV.',
              type: AppSnackBarType.success,
            );
          } else if ((state.status == ExportStatus.failure ||
                  state.status == ExportStatus.authCancelled ||
                  state.status == ExportStatus.authUnavailable) &&
              state.errorMessage != null) {
            AppSnackBar.show(
              context,
              message: state.errorMessage!,
              type: state.status == ExportStatus.authCancelled
                  ? AppSnackBarType.warning
                  : AppSnackBarType.error,
            );
          }
        },
        builder: (context, state) {
          final isBusy = state.status == ExportStatus.authenticating ||
              state.status == ExportStatus.generating ||
              state.status == ExportStatus.loading;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Export your feedback',
                    style: theme.textTheme.headlineMedium,
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 8),
                  Text(
                    'Securely download all collected feedback.',
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 22),

                  // Biometric Protection Banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEEEDFF), Color(0xFFF6F5FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            LucideIcons.fingerprintPattern,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Biometric Verification Required',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.biometricAvailable
                                    ? 'Face ID, fingerprint, or device lock verification runs before CSV generation.'
                                    : 'Device security lock unavailable. Configure PIN or biometrics in system settings to export.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Summary Details Card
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
                          'Export Overview',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        _ExportInfoRow(
                          label: 'Total feedback records',
                          value: '${state.totalRecords}',
                        ),
                        const Divider(height: 22),
                        const _ExportInfoRow(
                          label: 'Export format',
                          value: 'CSV (UTF-8, RFC 4180)',
                        ),
                        const Divider(height: 22),
                        _ExportInfoRow(
                          label: 'Last export date',
                          value: state.lastExportDate != null
                              ? Formatters.formatDateTime(state.lastExportDate!)
                              : 'Never exported',
                        ),
                        const Divider(height: 22),
                        _ExportInfoRow(
                          label: 'Authorized owner',
                          value: ownerLabel,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Export Columns Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.fileSpreadsheet,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Includes Device Owner, User Details, Bug/Issue summary, User Device metadata, Description & Media Links, plus structured individual columns for spreadsheet filtering.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (state.status == ExportStatus.authenticating ||
                      state.status == ExportStatus.generating) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.status == ExportStatus.authenticating
                                  ? 'Waiting for biometric or device credential confirmation...'
                                  : 'Joining SQLite records and generating CSV file...',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if ((state.status == ExportStatus.authCancelled ||
                          state.status == ExportStatus.authUnavailable ||
                          state.status == ExportStatus.failure) &&
                      state.errorMessage != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.errorSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.shieldOff,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (state.status == ExportStatus.success &&
                      state.lastExportResult != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                LucideIcons.circleCheck,
                                color: AppColors.success,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'CSV Ready',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.lastExportResult!.fileName,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Saved to: ${state.lastExportResult!.locationDescription}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 26),

                  PrimaryButton(
                    label: state.status == ExportStatus.authCancelled ||
                            state.status == ExportStatus.failure
                        ? 'Retry Export CSV'
                        : 'Export CSV',
                    icon: LucideIcons.shieldCheck,
                    isLoading: isBusy,
                    onPressed: isBusy
                        ? null
                        : () => context.read<ExportBloc>().add(
                              ExportCsvRequested(deviceOwner: ownerLabel),
                            ),
                  ),

                  if (state.lastExportResult != null) ...[
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Share Exported CSV',
                      icon: LucideIcons.share2,
                      onPressed: () => context
                          .read<ExportBloc>()
                          .add(const ExportShareRequested()),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ExportInfoRow extends StatelessWidget {
  const _ExportInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(label, style: theme.textTheme.bodyMedium),
        ),
        Expanded(
          flex: 6,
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
