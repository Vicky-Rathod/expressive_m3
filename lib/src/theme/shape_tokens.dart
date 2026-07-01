import 'package:flutter/material.dart';

import 'radius.dart';

/// Semantic, role-keyed shape tokens built on [ExpressiveRadius].
///
/// Material 3 Expressive leans on shape to carry hierarchy and brand. Mapping
/// component *roles* to a small shared set of shapes — rather than ad-hoc radii
/// at call sites — keeps the look consistent. Aim for one bold radius per
/// screen: a hero [sheet] OR a [button] pill, not both competing.
class ExpressiveShapeTokens {
  const ExpressiveShapeTokens._();

  /// CTAs / filled buttons — the expressive pill.
  static const RoundedRectangleBorder button = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpressiveRadius.pill)),
  );

  /// Cards, list rows.
  static const RoundedRectangleBorder card = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpressiveRadius.xl)),
  );

  /// Chips / segmented controls at rest (selected state morphs larger).
  static const RoundedRectangleBorder chip = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpressiveRadius.lg)),
  );

  /// Inputs / small containers.
  static const RoundedRectangleBorder field = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpressiveRadius.md)),
  );

  /// Hero surfaces — dialogs, fully-rounded sheets.
  static const RoundedRectangleBorder sheet = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpressiveRadius.xxl)),
  );

  /// Top-rounded variant for docked / bottom-anchored sheets.
  static const RoundedRectangleBorder sheetTop = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(ExpressiveRadius.xxl),
    ),
  );
}
