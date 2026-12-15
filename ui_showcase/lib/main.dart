import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import 'catalog/widget_catalog_page.dart';

void main() {
  runApp(const ForuiShowcaseApp());
}

class ForuiShowcaseApp extends StatefulWidget {
  const ForuiShowcaseApp({super.key});

  @override
  State<ForuiShowcaseApp> createState() => _ForuiShowcaseAppState();
}

class _ForuiShowcaseAppState extends State<ForuiShowcaseApp> {
  Brightness _brightness = Brightness.light;
  FPlatformVariant _platform =
      (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android)
          ? FPlatformVariant.iOS
          : FPlatformVariant.macOS;

  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = _brightness == Brightness.light ? FColors.neutralLight : FColors.neutralDark;
    final theme = FThemeData(touch: !_platform.desktop, colors: colors);
    final demos = buildAllForuiWidgetDemos();

    return MaterialApp(
      title: 'Forui Widget Showcase',
      debugShowCheckedModeBanner: false,
      locale: const Locale('en', 'US'),
      localizationsDelegates: FLocalizations.localizationsDelegates,
      supportedLocales: FLocalizations.supportedLocales,
      theme: theme.toApproximateMaterialTheme(),
      builder: (context, child) => FTheme(
        data: theme,
        platform: _platform,
        child: FToaster(
          child: FTooltipGroup(child: child!),
        ),
      ),
      home: Builder(
        builder: (context) {
          if (_selectedIndex != null) {
            final currentIndex = _selectedIndex!;
            final item = demos[currentIndex];
            return FScaffold(
              header: FHeader.nested(
                title: Text('${currentIndex + 1}/${demos.length} · ${item.name}'),
                prefixes: [
                  FHeaderAction.back(onPress: () => setState(() => _selectedIndex = null)),
                ],
                suffixes: [
                  FHeaderAction(
                    icon: Icon(_platform.desktop ? FLucideIcons.smartphone : FLucideIcons.monitor),
                    onPress: () => setState(() {
                      _platform = _platform.desktop ? FPlatformVariant.iOS : FPlatformVariant.macOS;
                    }),
                  ),
                  FHeaderAction(
                    icon: Icon(_brightness == Brightness.dark ? FLucideIcons.sun : FLucideIcons.moon),
                    onPress: () => setState(() {
                      _brightness = _brightness == Brightness.light ? Brightness.dark : Brightness.light;
                    }),
                  ),
                ],
              ),
              footer: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: FButton(
                        variant: .outline,
                        onPress: currentIndex > 0 ? () => setState(() => _selectedIndex = currentIndex - 1) : null,
                        prefix: const Icon(FLucideIcons.chevronLeft),
                        child: const Text('Previous'),
                      ),
                    ),
                    Expanded(
                      child: FButton(
                        onPress: currentIndex < demos.length - 1
                            ? () => setState(() => _selectedIndex = currentIndex + 1)
                            : null,
                        suffix: const Icon(FLucideIcons.chevronRight),
                        child: const Text('Next'),
                      ),
                    ),
                  ],
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    FAlert(
                      title: Text('${item.name} (${item.category})'),
                      subtitle: Text(item.description),
                    ),
                    const FDivider(),
                    item.builder(context),
                  ],
                ),
              ),
            );
          }

          final categories = <String>[];
          for (final demo in demos) {
            if (!categories.contains(demo.category)) {
              categories.add(demo.category);
            }
          }

          return FScaffold(
            header: FHeader(
              title: const Text('Forui Showcase'),
              suffixes: [
                FHeaderAction(
                  icon: Icon(_platform.desktop ? FLucideIcons.smartphone : FLucideIcons.monitor),
                  onPress: () => setState(() {
                    _platform = _platform.desktop ? FPlatformVariant.iOS : FPlatformVariant.macOS;
                  }),
                ),
                FHeaderAction(
                  icon: Icon(_brightness == Brightness.dark ? FLucideIcons.sun : FLucideIcons.moon),
                  onPress: () => setState(() {
                    _brightness = _brightness == Brightness.light ? Brightness.dark : Brightness.light;
                  }),
                ),
              ],
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                FButton(
                  onPress: () => setState(() => _selectedIndex = 0),
                  prefix: const Icon(FLucideIcons.play),
                  child: Text('View One-by-One (1 / ${demos.length})'),
                ),
                const SizedBox(height: 16),
                for (final category in categories) ...[
                  FTileGroup(
                    label: Text(category),
                    divider: .indented,
                    children: [
                      for (final (index, demo) in demos.indexed)
                        if (demo.category == category)
                          .tile(
                            title: Text(demo.name),
                            subtitle: Text(demo.description),
                            details: Text('#${index + 1}'),
                            suffix: const Icon(FLucideIcons.chevronRight),
                            onPress: () => setState(() => _selectedIndex = index),
                          ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
