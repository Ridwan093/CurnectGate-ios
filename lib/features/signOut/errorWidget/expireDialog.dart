import 'package:curnectgate/core/constants/asset_paths.dart';
import 'package:curnectgate/core/style/colors.dart';
import 'package:curnectgate/core/style/fontStyle.dart';
import 'package:flutter/material.dart';

Future<bool> showSessionExpiredDialog(BuildContext context) async {
  return await showGeneralDialog<bool>(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'Session Expired',
        barrierColor: Colors.black.withOpacity(0.55),
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const _SessionExpiredDialog();
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn,
          );
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          );

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
                child: child,
              ),
            ),
          );
        },
      ) ??
      false;
}

class _SessionExpiredDialog extends StatefulWidget {
  const _SessionExpiredDialog();

  @override
  State<_SessionExpiredDialog> createState() => _SessionExpiredDialogState();
}

class _SessionExpiredDialogState extends State<_SessionExpiredDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1.0, end: 1.16).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.45, end: 0.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.instance;

    return PopScope(
      canPop: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Material(
            color: Colors.white,
            elevation: 16,
            shadowColor: Colors.black.withOpacity(0.18),
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.grey200,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.grey300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            AssetPaths.appLogos,
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 6),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Curnect',
                                  style: TextStyle(
                                    fontFamily: FontFamilies.interDisplay,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: colors.black600,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Gate',
                                  style: TextStyle(
                                    fontFamily: FontFamilies.interDisplay,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: colors.yellow500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Animated security icon emblem
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, _) {
                              return Transform.scale(
                                scale: _pulseScale.value,
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.teal200.withOpacity(
                                      _pulseOpacity.value,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.teal100,
                              border: Border.all(
                                color: colors.teal200,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.lock_clock_rounded,
                              size: 30,
                              color: colors.teal500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Title
                    Text(
                      'Session Expired',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamilies.interDisplay,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colors.black600,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Description
                    Text(
                      'For your security, your session has timed out. Please sign in again to continue.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamilies.interDisplay,
                        fontSize: 14,
                        fontWeight: FontFamilies.regular,
                        color: colors.black400,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Primary CTA
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: Material(
                        color: colors.teal300,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(context).pop(true),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.login_rounded,
                                size: 18,
                                color: colors.black600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Log In Again',
                                style: TextStyle(
                                  fontFamily: FontFamilies.interDisplay,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: colors.black600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
