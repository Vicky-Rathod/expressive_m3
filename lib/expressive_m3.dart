/// Material 3 Expressive design tokens, motion and widgets for Flutter.
///
/// A drop-in expressive layer: emphasized easing + duration tokens, the M3
/// spring matrix as native `SpringDescription`s, the full corner / spacing /
/// elevation / type scales, the expressive polygon shapes, and a set of widgets
/// (shape-morphing loading indicator, pull-to-refresh, wavy progress gauge,
/// spring press response, shared-axis page transitions, spring page physics,
/// fade-through tab switch).
library;

// ── Motion ────────────────────────────────────────────────────────────────
export 'src/motion/expressive_motion.dart';
export 'src/motion/motion_scheme_scope.dart';
export 'src/motion/page_transitions.dart';
export 'src/motion/spring_page_physics.dart';
export 'src/motion/spring_scheme.dart';
export 'src/motion/tab_switch_transition.dart';

// ── Theme tokens ────────────────────────────────────────────────────────────
export 'src/theme/elevation.dart';
export 'src/theme/emphasized_text_theme.dart';
export 'src/theme/radius.dart';
export 'src/theme/shape_tokens.dart';
export 'src/theme/spacing.dart';
export 'src/theme/text_theme.dart';

// ── Shapes ──────────────────────────────────────────────────────────────────
export 'src/shapes/expressive_shapes.dart';

// ── Widgets ─────────────────────────────────────────────────────────────────
export 'src/widgets/button_group.dart';
export 'src/widgets/circular_wavy_progress.dart';
export 'src/widgets/fab_menu.dart';
export 'src/widgets/loader.dart';
export 'src/widgets/loading_indicator.dart';
export 'src/widgets/pressable_scale.dart';
export 'src/widgets/refresh_indicator.dart';
export 'src/widgets/toolbar.dart';
export 'src/widgets/wavy_progress.dart';

// ── Haptics ─────────────────────────────────────────────────────────────────
export 'src/haptics.dart';
