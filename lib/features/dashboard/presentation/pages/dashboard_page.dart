import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../models/feedback_model.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../feedback/presentation/bloc/feedback_bloc.dart';
import '../../../feedback/presentation/bloc/feedback_event.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_event.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/feedback_card.dart';
import '../widgets/stat_card.dart';

/// Owner dashboard displaying KPI metrics, search, category filters, and feed.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const DashboardLoaded());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= maxScroll - 220) {
      context.read<DashboardBloc>().add(const DashboardLoadMoreRequested());
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) {
        context.read<DashboardBloc>().add(DashboardSearchChanged(value));
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _greetingText(String? displayName) {
    final hour = DateTime.now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final first = displayName?.trim().split(' ').firstOrNull;
    return first != null && first.isNotEmpty ? '$prefix, $first' : prefix;
  }

  void _startNewFeedback() {
    context.read<FeedbackBloc>().add(const FeedbackResetRequested());
    context.read<MediaBloc>().add(const MediaCleared());
    context.go(AppRoutes.userDetails);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthenticationBloc>().state;
    final authUser = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startNewFeedback,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.plus, size: 19),
        label: const Text('New Feedback'),
      ),
      body: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state.actionMessage != null) {
            AppSnackBar.show(
              context,
              message: state.actionMessage!,
              type: AppSnackBarType.success,
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<DashboardBloc>().add(const DashboardRefreshed());
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/images/feedbackly_logo.svg',
                            width: 40,
                            height: 40,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greetingText(authUser?.displayName),
                                  style: theme.textTheme.titleMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'FEEDBACKLY Owner Workspace',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Export CSV',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: AppColors.primaryDark,
                            ),
                            onPressed: () => context.push(AppRoutes.export),
                            icon: const Icon(LucideIcons.download, size: 19),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              (authUser?.displayName?.isNotEmpty ?? false)
                                  ? authUser!.displayName![0].toUpperCase()
                                  : (authUser?.email.isNotEmpty ?? false)
                                      ? authUser!.email[0].toUpperCase()
                                      : 'O',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // KPI Stats Grid
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.75,
                        children: [
                          StatCard(
                            label: 'Total Feedback',
                            value: state.stats.totalCount,
                            icon: LucideIcons.inbox,
                            accentColor: AppColors.primary,
                            softColor: AppColors.secondary,
                          ),
                          StatCard(
                            label: 'Bug Reports',
                            value: state.stats.bugReportCount,
                            icon: LucideIcons.bug,
                            accentColor: AppColors.warning,
                            softColor: AppColors.warningSoft,
                          ),
                          StatCard(
                            label: 'Feature Requests',
                            value: state.stats.featureRequestCount,
                            icon: LucideIcons.sparkles,
                            accentColor: AppColors.success,
                            softColor: AppColors.successSoft,
                          ),
                          StatCard(
                            label: 'Critical Issues',
                            value: state.stats.criticalCount,
                            icon: LucideIcons.flame,
                            accentColor: AppColors.error,
                            softColor: AppColors.errorSoft,
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
                    ),
                  ),

                  // Search & Category Filters
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText:
                                  'Search by ID, title, description, or category...',
                              prefixIcon: const Icon(
                                LucideIcons.search,
                                size: 19,
                                color: AppColors.secondaryText,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(LucideIcons.x, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        context
                                            .read<DashboardBloc>()
                                            .add(const DashboardSearchChanged(''));
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 40,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('All'),
                                    selected: state.selectedCategory == null,
                                    onSelected: (_) => context
                                        .read<DashboardBloc>()
                                        .add(const DashboardCategoryChanged(null)),
                                  ),
                                ),
                                ...FeedbackCategory.values.map(
                                  (cat) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(cat.shortLabel),
                                      selected: state.selectedCategory == cat,
                                      onSelected: (_) => context
                                          .read<DashboardBloc>()
                                          .add(DashboardCategoryChanged(cat)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Feedback List Content
                  if (state.status == DashboardStatus.loading)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: FeedbackListSkeleton(),
                      ),
                    )
                  else if (state.status == DashboardStatus.failure)
                    SliverToBoxAdapter(
                      child: ErrorState(
                        title: 'Could not load feedback',
                        message: state.errorMessage ?? 'Database read error.',
                        onRetry: () => context
                            .read<DashboardBloc>()
                            .add(const DashboardLoaded()),
                      ),
                    )
                  else if (state.items.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyState(
                        title: state.searchQuery.isNotEmpty ||
                                state.selectedCategory != null
                            ? 'No matching reports'
                            : 'No feedback collected yet',
                        subtitle: state.searchQuery.isNotEmpty ||
                                state.selectedCategory != null
                            ? 'Try adjusting your search query or category filter.'
                            : 'Submit your first bug report or user feedback entry to see it organized here.',
                        actionLabel: state.searchQuery.isNotEmpty ||
                                state.selectedCategory != null
                            ? null
                            : 'Submit Feedback',
                        onAction: _startNewFeedback,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                      sliver: SliverList.separated(
                        itemCount: state.items.length + (state.hasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index >= state.items.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          }
                          final bundle = state.items[index];
                          return FeedbackCard(
                            bundle: bundle,
                            onTap: () => context.push(
                              '/dashboard/details/${bundle.feedback.id}',
                              extra: bundle,
                            ),
                          );
                        },
                      ),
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
