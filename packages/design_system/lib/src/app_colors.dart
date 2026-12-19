import 'package:material_ui/material_ui.dart';

import 'generated/tokens.g.dart';

/// Color roles of the design system that [ColorScheme] does not name:
/// "Certo" (success), "Ainda não" (notYet), medals (reward) and the
/// keyboard focus ring.
///
/// Registered in [ThemeData.extensions] by `AppTheme`; read it with
/// [AppColors.of].
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  /// Creates an [AppColors].
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.notYet,
    required this.onNotYet,
    required this.notYetContainer,
    required this.onNotYetContainer,
    required this.reward,
    required this.onReward,
    required this.rewardContainer,
    required this.onRewardContainer,
    required this.focus,
  });

  /// Colors of the light theme.
  static const light = AppColors(
    success: Color(LightColors.success),
    onSuccess: Color(LightColors.onSuccess),
    successContainer: Color(LightColors.successContainer),
    onSuccessContainer: Color(LightColors.onSuccessContainer),
    notYet: Color(LightColors.error),
    onNotYet: Color(LightColors.onError),
    notYetContainer: Color(LightColors.errorContainer),
    onNotYetContainer: Color(LightColors.onErrorContainer),
    reward: Color(LightColors.reward),
    onReward: Color(LightColors.onReward),
    rewardContainer: Color(LightColors.rewardContainer),
    onRewardContainer: Color(LightColors.onRewardContainer),
    focus: Color(LightColors.focus),
  );

  /// Colors of the dark theme.
  static const dark = AppColors(
    success: Color(DarkColors.success),
    onSuccess: Color(DarkColors.onSuccess),
    successContainer: Color(DarkColors.successContainer),
    onSuccessContainer: Color(DarkColors.onSuccessContainer),
    notYet: Color(DarkColors.error),
    onNotYet: Color(DarkColors.onError),
    notYetContainer: Color(DarkColors.errorContainer),
    onNotYetContainer: Color(DarkColors.onErrorContainer),
    reward: Color(DarkColors.reward),
    onReward: Color(DarkColors.onReward),
    rewardContainer: Color(DarkColors.rewardContainer),
    onRewardContainer: Color(DarkColors.onRewardContainer),
    focus: Color(DarkColors.focus),
  );

  /// "Certo": icon, border and text on the surface.
  final Color success;

  /// Text and icons on [success].
  final Color onSuccess;

  /// Background of a right answer.
  final Color successContainer;

  /// Text and icons on [successContainer].
  final Color onSuccessContainer;

  /// "Ainda não" (never "Errado"): icon, border and text on the surface.
  final Color notYet;

  /// Text and icons on [notYet].
  final Color onNotYet;

  /// Background of a "not yet" answer.
  final Color notYetContainer;

  /// Text and icons on [notYetContainer].
  final Color onNotYetContainer;

  /// Medals and points.
  final Color reward;

  /// Text and icons on [reward].
  final Color onReward;

  /// Background of an earned medal.
  final Color rewardContainer;

  /// Text and icons on [rewardContainer].
  final Color onRewardContainer;

  /// The 3 dp keyboard focus ring.
  final Color focus;

  /// The [AppColors] of the nearest theme; falls back to the token colors of
  /// the theme's brightness when the extension is missing.
  static AppColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? notYet,
    Color? onNotYet,
    Color? notYetContainer,
    Color? onNotYetContainer,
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
    notYet: notYet ?? this.notYet,
    onNotYet: onNotYet ?? this.onNotYet,
    notYetContainer: notYetContainer ?? this.notYetContainer,
    onNotYetContainer: onNotYetContainer ?? this.onNotYetContainer,
    reward: reward ?? this.reward,
    onReward: onReward ?? this.onReward,
    rewardContainer: rewardContainer ?? this.rewardContainer,
    onRewardContainer: onRewardContainer ?? this.onRewardContainer,
    focus: focus ?? this.focus,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      successContainer: mix(successContainer, other.successContainer),
      onSuccessContainer: mix(onSuccessContainer, other.onSuccessContainer),
      notYet: mix(notYet, other.notYet),
      onNotYet: mix(onNotYet, other.onNotYet),
      notYetContainer: mix(notYetContainer, other.notYetContainer),
      onNotYetContainer: mix(onNotYetContainer, other.onNotYetContainer),
      reward: mix(reward, other.reward),
      onReward: mix(onReward, other.onReward),
      rewardContainer: mix(rewardContainer, other.rewardContainer),
      onRewardContainer: mix(onRewardContainer, other.onRewardContainer),
      focus: mix(focus, other.focus),
    );
  }
}
