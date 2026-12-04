import 'package:curnectgate/core/appErrorBody/LoadingState.dart';
import 'package:curnectgate/core/appErrorBody/buildEmptyBody.dart';
import 'package:curnectgate/core/appErrorBody/buildErroUl.dart';
import 'package:curnectgate/core/appErrorBody/expireSessionBody.dart';
import 'package:curnectgate/core/appErrorBody/restricted_access.dart';
import 'package:curnectgate/core/style/colors.dart';
import 'package:curnectgate/features/member_management/estate_settings/provider/getProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EstateSettingsDatas<T> extends ConsumerWidget {
  final Widget Function(BuildContext context, T data) builder;

  const EstateSettingsDatas({super.key, required this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashbordProviderAsync = ref.watch(emergencyProvider);

    return RefreshIndicator(
      color: AppColors.instance.yellow500,
      onRefresh:
          () => ref
              .read(emergencyProvider.notifier)
              .refreshEstateSettings(context, ref),
      child: dashbordProviderAsync.when(
        data: (profile) {
          final userData = profile?.data;
          if (userData != null) {
            return builder(context, userData as T);
          } else {
            return EmptyBodys(message: "No emergency contacts available.");
          }
        },
        loading: () {
          final cachedProfile = ref.read(emergencyProvider).value;
          if (cachedProfile?.data != null) {
            return builder(context, cachedProfile?.data as T);
          } else {
            return Loadingstates();
          }
        },
        error: (error, stack) {
          try {
            if (PermissionDeniedException.isRestriction(error)) {
              return Builderroul(
                error: error.toString(),
                onTap:
                    () => ref
                        .read(emergencyProvider.notifier)
                        .refreshEstateSettings(context, ref),
                firstMessage: "Failed to load emergency contacts.",
                isBottomSheet: true,
              );
            }

            // Handle actual 401 session expiration only (not 403 permission errors)
            if (error.toString().contains("Unauthorized. Please log in again.")) {
              return Expiresessionbody();
            }

            // Try to show cached data
            final cachedProfile = ref.read(emergencyProvider).value;
            if (cachedProfile?.data?.settings != null) {
              return builder(context, cachedProfile?.data as T);
            }

            // No cached data available
            return Builderroul(
              error: error.toString(),
              onTap:
                  () => ref
                      .read(emergencyProvider.notifier)
                      .refreshEstateSettings(context, ref),
              firstMessage: "Failed to load emergency contacts.",
              isBottomSheet: true,
            );
          } catch (e) {
            return Builderroul(
              error: error.toString(),
              onTap:
                  () => ref
                      .read(emergencyProvider.notifier)
                      .refreshEstateSettings(context, ref),
              firstMessage: "Failed to load emergency contacts.",
              isBottomSheet: true,
            );
          }
        },
      ),
    );
  }
}
