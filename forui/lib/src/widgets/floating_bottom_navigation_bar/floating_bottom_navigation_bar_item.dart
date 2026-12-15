import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';

part 'floating_bottom_navigation_bar_item.design.dart';

/// A [FFloatingBottomNavigationBar] item.
class FFloatingBottomNavigationBarItem extends StatelessWidget {
  /// The style.
  ///
  /// To modify the current style:
  /// ```dart
  /// style: .delta(...)
  /// ```
  ///
  /// To replace the style:
  /// ```dart
  /// style: FFloatingBottomNavigationBarItemStyle(...)
  /// ```
  final FFloatingBottomNavigationBarItemStyleDelta style;

  /// The icon, wrapped in an [IconTheme].
  final Widget icon;

  /// The label.
  final Widget? label;

  /// {@macro forui.foundation.doc_templates.semanticsLabel}
  ///
  /// It is strongly recommended to provide this if an item has no [label] so screen readers can announce it.
  final String? semanticsLabel;

  /// {@macro forui.foundation.doc_templates.autofocus}
  final bool autofocus;

  /// {@macro forui.foundation.doc_templates.focusNode}
  final FocusNode? focusNode;

  /// {@macro forui.foundation.doc_templates.onFocusChange}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro forui.foundation.FTappable.onHoverChange}
  final ValueChanged<bool>? onHoverChange;

  /// {@macro forui.foundation.FTappable.onVariantChange}
  final FTappableVariantChangeCallback? onVariantChange;

  /// Creates a [FFloatingBottomNavigationBarItem].
  const FFloatingBottomNavigationBarItem({
    required this.icon,
    this.label,
    this.semanticsLabel,
    this.style = const .context(),
    this.autofocus = false,
    this.focusNode,
    this.onFocusChange,
    this.onHoverChange,
    this.onVariantChange,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final FFloatingBottomNavigationBarData(:itemStyle, :selected, :index, :length, :onChange) = .of(context);
    final style = this.style(itemStyle);
    final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();

    return MergeSemantics(
      child: FTappable(
        style: style.tappableStyle,
        focusedOutlineStyle: style.focusedOutlineStyle,
        semanticsLabel: semanticsLabel,
        autofocus: autofocus,
        focusNode: focusNode,
        onFocusChange: onFocusChange,
        onHoverChange: onHoverChange,
        onVariantChange: onVariantChange,
        behavior: .opaque,
        selected: selected,
        onPress: () => onChange?.call(index),
        builder: (context, variants, _) {
          final decoration = style.decoration.resolve(variants);
          final content = Padding(
            padding: style.padding,
            child: Row(
              mainAxisSize: .min,
              mainAxisAlignment: .center,
              children: [
                ExcludeSemantics(
                  child: IconTheme(data: style.iconStyle.resolve(variants), child: icon),
                ),
                if (label case final label?) ...[
                  SizedBox(width: style.spacing),
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: style.textStyle.resolve(variants),
                      maxLines: 1,
                      overflow: .ellipsis,
                      child: label,
                    ),
                  ),
                ],
                // We insert semantics as a separate widget here so that the order is always '<label>, <position>',
                // regardless of whether a label and/or semantics label is provided.
                Semantics(label: localizations.bottomNavigationBarTabSemanticsLabel(index + 1, length)),
              ],
            ),
          );

          if (selected && style.backgroundFilter != null) {
            return Stack(
              alignment: .center,
              clipBehavior: .none,
              children: [
                Positioned.fill(
                  child: ImageFiltered(
                    imageFilter: style.backgroundFilter!,
                    child: DecoratedBox(decoration: decoration),
                  ),
                ),
                content,
              ],
            );
          }

          return DecoratedBox(decoration: decoration, child: content);
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('style', style))
      ..add(StringProperty('semanticsLabel', semanticsLabel))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty.has('focusNode', focusNode))
      ..add(ObjectFlagProperty.has('onFocusChange', onFocusChange))
      ..add(ObjectFlagProperty.has('onHoverChange', onHoverChange))
      ..add(ObjectFlagProperty.has('onVariantChange', onVariantChange));
  }
}

/// [FFloatingBottomNavigationBarItem]'s style.
class FFloatingBottomNavigationBarItemStyle with Diagnosticable, _$FFloatingBottomNavigationBarItemStyleFunctions {
  /// The item's decoration.
  @override
  final FVariants<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta> decoration;

  /// An optional blur/filter layer placed directly over the selected indicator decoration and beneath the icon.
  @override
  final ImageFilter? backgroundFilter;

  /// The icon's style.
  @override
  final FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> iconStyle;

  /// The text style.
  @override
  final FVariants<FTappableVariantConstraint, FTappableVariant, TextStyle, TextStyleDelta> textStyle;

  /// The padding. Defaults to `EdgeInsets.symmetric(horizontal: 30, vertical: 12)`.
  @override
  final EdgeInsetsGeometry padding;

  /// The spacing between the icon and the label. Defaults to 8.
  @override
  final double spacing;

  /// The item's tappable's style.
  @override
  final FTappableStyle tappableStyle;

  /// The item's focused outline style.
  @override
  final FFocusedOutlineStyle focusedOutlineStyle;

  /// Creates a [FFloatingBottomNavigationBarItemStyle].
  FFloatingBottomNavigationBarItemStyle({
    required this.decoration,
    required this.iconStyle,
    required this.textStyle,
    required this.tappableStyle,
    required this.focusedOutlineStyle,
    this.backgroundFilter,
    this.padding = const .symmetric(horizontal: 30, vertical: 12),
    this.spacing = 8,
  });

  /// Creates a [FFloatingBottomNavigationBarItemStyle] that inherits its properties.
  FFloatingBottomNavigationBarItemStyle.inherit({
    required FColors colors,
    required FTypography typography,
    required FStyle style,
  }) : this(
         decoration: FVariants.from(
           ShapeDecoration(shape: FG2PillBorder(borderRadius: style.borderRadius.pill)),
           variants: {
             [.hovered, .pressed]: .shapeDelta(color: colors.secondary.withValues(alpha: 0.6)),
             [.selected]: .shapeDelta(color: colors.secondary),
             [.selected.and(.hovered), .selected.and(.pressed)]: .shapeDelta(color: colors.hover(colors.secondary)),
           },
         ),
         iconStyle: FVariants.from(
           IconThemeData(color: colors.mutedForeground, size: 22),
           variants: {
             [.hovered, .pressed]: .delta(color: colors.hover(colors.mutedForeground)),
             [.selected]: .delta(color: colors.secondaryForeground),
           },
         ),
         textStyle: FVariants.from(
           typography.body.sm.copyWith(color: colors.mutedForeground, fontWeight: .w500, height: 1.2),
           variants: {
             [.hovered, .pressed]: .delta(color: colors.hover(colors.mutedForeground)),
             [.selected]: .delta(color: colors.secondaryForeground, fontWeight: .w600),
           },
         ),
         tappableStyle: style.tappableStyle,
         focusedOutlineStyle: style.focusedOutlineStyle.copyWith(borderRadius: style.borderRadius.pill),
       );
}
