import 'package:flutter/material.dart';

/// Colours shared across the app, for MediQore.
/// Risk colours follow the scope's Green / Yellow / Red classification (M4).
abstract final class AppColors {
  /// Deep Plum: headers, primary buttons and highlights.
  static const Color primary = Color(0xFF723D67);

  /// Dark plum: text and icons on rose, pressed states.
  static const Color primaryDark = Color(0xFF53294A);

  /// A lighter plum for secondary emphasis with white text.
  static const Color primaryAccent = Color(0xFF87517C);

  /// Shared fill for plum screen headers in both languages.
  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF572B4F), primary, primaryAccent],
  );

  /// Soft Rose: selected controls, chips and village headings.
  static const Color primaryLight = Color(0xFFF4E4EE);

  /// Pale rose: information panels inside a form.
  static const Color primarySoft = Color(0xFFFAEFF5);

  /// Screen background behind the white cards.
  static const Color background = Color(0xFFFFFBF8);

  /// Card and field surfaces.
  static const Color surface = Colors.white;

  /// Main text.
  static const Color text = Color(0xFF30282F);

  /// Dividers inside cards.
  static const Color border = Color(0xFFEAE0E6);

  /// Outline of an input field that does not have focus.
  static const Color fieldBorder = Color(0xFF9C8596);

  /// Secondary text: labels, hints, IDs under a name.
  static const Color mutedText = Color(0xFF645360);

  /// The soft shadow under cards and floating buttons.
  static const Color shadow = Color(0x1F53294A);

  static const Color riskGreen = Color(0xFF2E7D32);
  static const Color riskYellow = Color(0xFFF9A825);
  static const Color riskRed = Color(0xFFC62828);
  static const Color requiredOnPlum = Color(0xFFFFB4AB);

  /// Text and icon colours that stay readable on each risk colour.
  static const Color onRiskGreen = Colors.white;
  static const Color onRiskYellow = Color(0xFF212121);
  static const Color onRiskRed = Colors.white;

  /// The sync status strip and chips (M3 FE-2): a soft background with a
  /// strong text colour, so the state is clear without alarming the LHW.
  static const Color statusOffline = Color(0xFF455A64);
  static const Color statusOfflineBackground = Color(0xFFE9EEF0);
  static const Color statusPending = Color(0xFF8A4B08);
  static const Color statusPendingBackground = Color(0xFFFFF1DC);
  static const Color statusSynced = Color(0xFF1E6B3A);
  static const Color statusSyncedBackground = Color(0xFFE3F4E8);
  static const Color statusProblem = Color(0xFFB3261E);
  static const Color statusProblemBackground = Color(0xFFFCE8E6);

  static const Color syncFeedbackBackground = Color(0xFFE3F0FF);
  static const Color syncFeedbackText = Color(0xFF214C75);
}
