import 'dart:developer';
import 'dart:io';

import 'package:curnectgate/core/%20utils/api/getApi_Method.dart';
import 'package:curnectgate/core/%20utils/api/getApi_service.dart';
import 'package:curnectgate/core/config/biometric_faceID/Helper/device_info_helper.dart';
import 'package:curnectgate/core/local_store/getUserprofile_file_provider.dart';
import 'package:curnectgate/core/local_store/share_prefrence.dart';
import 'package:curnectgate/core/navigation/route_path.dart';
import 'package:curnectgate/core/style/colors.dart';
import 'package:curnectgate/features/chat/services/reverb_service.dart';
import 'package:curnectgate/features/member_management/onbording_prosecc/widget/customtoast.dart';
import 'package:curnectgate/features/member_management/profile_form/provider/form_provider.dart';
import 'package:curnectgate/features/member_management/tabState/tab_state.dart';
import 'package:curnectgate/features/signOut/errorWidget/SignOut_dialog.dart';
import 'package:curnectgate/features/signOut/errorWidget/expireDialog.dart';
import 'package:curnectgate/features/signOut/provider/authProvider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final getApiServiceProvider = Provider<GetApiService>((ref) {
  return GetApiService(ref.read(dioProvider));
});

class SignOutNotifier extends StateNotifier<SharedPrefsService> {
  SignOutNotifier() : super((SharedPrefsService()));

  void logOut({required WidgetRef ref, required BuildContext context}) async {
    final shouldSignOut = await showSignOutDialog(context);
    if (shouldSignOut != true) return;

    ref.read(formProvider.notifier).updateLogOutLoadin(true);

    String message = "Signed out successfully.";
    bool serverConfirmed = false;

    try {
      // 1. Stop push notifications to this device while the session is still
      //    valid (the request needs it).
      try {
        final data = await DeviceInfoHelper.deviceInfo();
        await ref
            .read(profileRepositoryProvider)
            .removedDeviceTokens(requestData: data, context: context);
      } catch (e) {
        log("Removing device push token failed: $e");
      }

      // 2. Revoke the session on the server.
      final token = ref.read(accessTokenProvider).value;
      final response = await ref
          .read(getApiServiceProvider)
          .signOut(token: token ?? "");
      serverConfirmed = response['status'] == true;
      if (serverConfirmed && response['message'] != null) {
        message = response['message'].toString();
      }
    } on DioException catch (e) {
      log("Server sign-out failed: $e");
      if (e.error is SocketException) {
        message =
            "Signed out on this device. You were offline, so other sessions may stay active until they expire.";
      }
    } catch (e) {
      log("Server sign-out failed: $e");
    }

    // 3. Always finish signing out on the device, even if the server could
    //    not be reached or the session had already expired.
    try {
      ReverbService.disconnect();
      await state.clearAuthData();
      await ref.read(profilePicProvider.notifier).clearAllProfilePics();
      ref.read(tabStateProvider.notifier).resetToMainTab();
      ref.read(sessionExpiredProvider.notifier).reset();
    } finally {
      ref.read(formProvider.notifier).updateLogOutLoadin(false);
    }

    if (context.mounted) {
      showCustomSuccessToast(
        context: context,
        message: message,
        color: serverConfirmed
            ? AppColors.instance.teal300
            : AppColors.instance.yellow600,
        icon: serverConfirmed ? Icons.done_all_rounded : Icons.info_outline,
        iconColors: AppColors.instance.grey200,
        positionNumber: 70,
      );
      context.goNamed(AppRoutes.signIN);
    }
  }

  void sessionExpire(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showSessionExpiredDialog(context);

    if (shouldLogout) {
      // 2. Clear states only after user confirms
      ReverbService.disconnect();
      await state.clearAuthData();

      await ref.read(profilePicProvider.notifier).clearAllProfilePics();
      ref.read(tabStateProvider.notifier).resetToMainTab();
      // 3. Navigate to login screen
      if (context.mounted) {
        context.goNamed(AppRoutes.signIN);
      }

      ref.read(sessionExpiredProvider.notifier).reset();
    } else {
      ref.read(sessionExpiredProvider.notifier).reset();
    }
  }
}

final authProvider = StateNotifierProvider<SignOutNotifier, SharedPrefsService>(
  (ref) {
    return SignOutNotifier();
  },
);
