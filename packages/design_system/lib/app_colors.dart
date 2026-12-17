import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// A theme extension that holds colors for semantic roles not covered by [ColorScheme].
///
/// This class is registered in [ThemeData.extensions] by [AppTheme].
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.reward,
    required this.onReward,
    required this.rewardContainer,
    required this.onRewardContainer,
    required this.focus,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color reward;
  final Color onReward;
  final Color rewardContainer;
  final Color onRewardContainer;
  final Color focus;

  static const light = AppColors(
    success: Color(LightColors.success),
    onSuccess: Color(LightColors.onSuccess),
    successContainer: Color(LightColors.successContainer),
    onSuccessContainer: Color(LightColors.onSuccessContainer),
    reward: Color(LightColors.reward),
    onReward: Color(LightColors.onReward),
    rewardContainer: Color(LightColors.rewardContainer),
    onRewardContainer: Color(LightColors.onRewardContainer),
    focus: Color(LightColors.focus),
  );

  static const dark = AppColors(
    success: Color(DarkColors.success),
    onSuccess: Color(DarkColors.onSuccess),
    successContainer: Color(DarkColors.successContainer),
    onSuccessContainer: Color(DarkColors.onSuccessContainer),
    reward: Color(DarkColors.reward),
    onReward: Color(DarkColors.onReward),
    rewardContainer: Color(DarkColors.rewardContainer),
    onRewardContainer: Color(DarkColors.onRewardContainer),
    focus: Color(DarkColors.focus),
  );

  /// Helper to get the [AppColors] extension from the nearest [Theme].
  static AppColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    if (ext != null) return ext;
    // Fallback when extension not registered (e.g., during testing or early init)
    return Theme.of(context).brightness == Brightness.light ? light : dark;
  }

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? reward,
    Color? onReward,
    Color? rewardContainer,
    Color? onRewardContainer,
    Color? focus,
  }) => AppColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    reward: reward ?? this.reward,
    onReward: onReward ?? this.onReward,
    rewardContainer: rewardContainer ?? this.rewardContainer,
    onRewardContainer: onRewardContainer ?? this.onRewardContainer,
    focus: focus ?? this.focus,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      reward: Color.lerp(reward, other.reward, t)!,
      onReward: Color.lerp(onReward, other.onReward, t)!,
      rewardContainer: Color.lerp(rewardContainer, other.rewardContainer, t)!,
      onRewardContainer: Color.lerp(
        onRewardContainer,
        other.onRewardContainer,
        t,
      )!,
      focus: Color.lerp(focus, other.focus, t)!,
    );
  }

  // Material colorScheme fallbacks (from tokens; use [AppColors.of] in light,
  // and the darkTheme extension in dark — getters below are the light tokens
  // kept for the extension-only helper. Prefer Theme.of(context).colorScheme
  // for primary/surface/error in components.)
  Color get primary => Color(LightColors.primary);
  Color get onPrimary => Color(LightColors.onPrimary);
  Color get surface => Color(LightColors.surface);
  Color get onSurface => Color(LightColors.onSurface);
  Color get onSurfaceVariant => Color(LightColors.onSurfaceVariant);
  Color get surfaceContainer => Color(LightColors.surfaceContainer);
  Color get error => Color(LightColors.error);
  Color get onError => Color(LightColors.onError);
  Color get errorContainer => Color(LightColors.errorContainer);
  Color get onErrorContainer => Color(LightColors.onErrorContainer);
  Color get primaryContainer => Color(LightColors.primaryContainer);
  Color get onPrimaryContainer => Color(LightColors.onPrimaryContainer);
}
