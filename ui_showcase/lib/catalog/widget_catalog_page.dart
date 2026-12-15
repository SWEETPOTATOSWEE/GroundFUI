import 'package:flutter/material.dart' hide Card, Checkbox, Dialog, Radio, Slider, Switch, TextField, Tooltip;
import 'package:forui/forui.dart';

class WidgetDemoItem {
  final String name;
  final String category;
  final String description;
  final Widget Function(BuildContext context) builder;

  const WidgetDemoItem({
    required this.name,
    required this.category,
    required this.description,
    required this.builder,
  });
}

enum _SampleOption { first, second, third }

List<WidgetDemoItem> buildAllForuiWidgetDemos() => [
  // 1. Data
  WidgetDemoItem(
    name: 'FAccordion',
    category: 'Data',
    description: 'Expandable and collapsible accordion sections.',
    builder: (_) => const FAccordion(
      control: .managed(max: 2),
      children: [
        FAccordionItem(
          initiallyExpanded: true,
          title: Text('Is it accessible?'),
          child: Text('Yes. It adheres to the WAI-ARIA design pattern.'),
        ),
        FAccordionItem(
          title: Text('Is it unstyled?'),
          child: Text('No. It comes with default styles that match the rest of the components.'),
        ),
        FAccordionItem(
          title: Text('Can it be animated?'),
          child: Text('Yes. It is animated by default, with support for reduced motion.'),
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FAvatar',
    category: 'Data',
    description: 'Circular image or fallback user representation.',
    builder: (_) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 16,
      children: [
        FAvatar.raw(child: const Text('AB')),
        FAvatar.raw(child: const Text('CD')),
        FAvatar.raw(child: const Icon(FLucideIcons.user)),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FBadge',
    category: 'Data',
    description: 'Compact status and category labels in 4 variants.',
    builder: (_) => Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FBadge(variant: .primary, child: const Text('Primary')),
        FBadge(variant: .secondary, child: const Text('Secondary')),
        FBadge(variant: .outline, child: const Text('Outline')),
        FBadge(variant: .destructive, child: const Text('Destructive')),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FCalendar (Grid)',
    category: 'Data',
    description: 'Monthly grid calendar with single date selection.',
    builder: (_) => Center(
      child: FCalendar.grid(
        control: FGridCalendarControl(start: DateTime.utc(2020), end: DateTime.utc(2035)),
        selectionControl: .managedSingle(),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FCalendar (Split Grid)',
    category: 'Data',
    description: 'Split-grid calendar for month/year and date selection.',
    builder: (_) => Center(
      child: FCalendar.splitGrid(
        control: FGridSplitCalendarControl(start: DateTime.utc(2020), end: DateTime.utc(2035)),
        selectionControl: .managedSingle(),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FCard',
    category: 'Data',
    description: 'Surface container for grouping related content.',
    builder: (context) {
      final cardStyle = context.theme.cardStyle;
      return FCard(
        child: Padding(
          padding: cardStyle.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              DefaultTextStyle.merge(style: cardStyle.titleTextStyle, child: const Text('Notifications')),
              DefaultTextStyle.merge(
                style: cardStyle.subtitleTextStyle,
                child: const Text('You have 3 unread messages.'),
              ),
              FButton(onPress: () {}, child: const Text('Mark all as read')),
            ],
          ),
        ),
      );
    },
  ),
  WidgetDemoItem(
    name: 'FItem',
    category: 'Data',
    description: 'Individual list row with prefix, title, subtitle, details, and suffix.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        FItem(
          prefix: const Icon(FLucideIcons.user),
          title: const Text('Profile'),
          subtitle: const Text('Manage your personal information'),
          details: const Text('Active'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
        FItem(
          variant: .destructive,
          prefix: const Icon(FLucideIcons.trash2),
          title: const Text('Delete Account'),
          onPress: () {},
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FItemGroup',
    category: 'Data',
    description: 'Grouped list of FItem widgets with dividers.',
    builder: (_) => FItemGroup(
      divider: .indented,
      children: [
        FItem(
          prefix: const Icon(FLucideIcons.user),
          title: const Text('Account'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
        FItem(
          prefix: const Icon(FLucideIcons.bell),
          title: const Text('Notifications'),
          details: const Text('Enabled'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
        FItem(
          prefix: const Icon(FLucideIcons.shield),
          title: const Text('Privacy & Security'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FLineCalendar',
    category: 'Data',
    description: 'Horizontal scrollable single-line date selector.',
    builder: (_) => FLineCalendar(control: .managed()),
  ),

  // 2. Feedback
  WidgetDemoItem(
    name: 'FAlert',
    category: 'Feedback',
    description: 'Callout banner for primary and destructive messages.',
    builder: (_) => const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        FAlert(
          variant: .primary,
          title: Text('Heads Up!'),
          subtitle: Text('You can add components to your app using the CLI.'),
        ),
        FAlert(
          variant: .destructive,
          title: Text('Error'),
          subtitle: Text('Your session has expired. Please log in again.'),
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FProgress',
    category: 'Feedback',
    description: 'Indeterminate linear progress bar.',
    builder: (_) => const FProgress(),
  ),
  WidgetDemoItem(
    name: 'FDeterminateProgress',
    category: 'Feedback',
    description: 'Determinate linear progress bar with interactive value.',
    builder: (_) => const _DeterminateProgressDemo(),
  ),
  WidgetDemoItem(
    name: 'FCircularProgress',
    category: 'Feedback',
    description: 'Circular spinner indicators (default, loader, pinwheel).',
    builder: (_) => const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 24,
      children: [
        FCircularProgress(),
        FCircularProgress.loader(),
        FCircularProgress.pinwheel(),
      ],
    ),
  ),

  // 3. Form
  WidgetDemoItem(
    name: 'FAutocomplete',
    category: 'Form',
    description: 'Text input with filterable autocomplete suggestions.',
    builder: (_) => FAutocomplete.text(
      label: const Text('Country'),
      hint: 'Type to search',
      clearable: (value) => value.text.isNotEmpty,
      items: const [
        'Argentina',
        'Australia',
        'Brazil',
        'Canada',
        'France',
        'Germany',
        'Japan',
        'South Korea',
        'United Kingdom',
        'United States',
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FButton (Variants)',
    category: 'Form',
    description: 'All 5 button variants (primary, secondary, destructive, outline, ghost) + loading.',
    builder: (_) => Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FButton(mainAxisSize: .min, onPress: () {}, child: const Text('Primary')),
        FButton(mainAxisSize: .min, variant: .secondary, onPress: () {}, child: const Text('Secondary')),
        FButton(mainAxisSize: .min, variant: .destructive, onPress: () {}, child: const Text('Destructive')),
        FButton(mainAxisSize: .min, variant: .outline, onPress: () {}, child: const Text('Outline')),
        FButton(mainAxisSize: .min, variant: .ghost, onPress: () {}, child: const Text('Ghost')),
        FButton(
          mainAxisSize: .min,
          prefix: const FCircularProgress(),
          onPress: null,
          child: const Text('Loading'),
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FButton (Sizes & Icon)',
    category: 'Form',
    description: 'All button sizes (xs, sm, md, lg) and icon-only button.',
    builder: (_) => Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: [
        FButton(size: .xs, mainAxisSize: .min, onPress: () {}, child: const Text('Extra Small')),
        FButton(size: .sm, mainAxisSize: .min, onPress: () {}, child: const Text('Small')),
        FButton(size: .md, mainAxisSize: .min, onPress: () {}, child: const Text('Medium')),
        FButton(size: .lg, mainAxisSize: .min, onPress: () {}, child: const Text('Large')),
        FButton.icon(onPress: () {}, child: const Icon(FLucideIcons.plus)),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FCheckbox',
    category: 'Form',
    description: 'Interactive checkbox with label, description, and disabled state.',
    builder: (_) => const _CheckboxDemo(),
  ),
  WidgetDemoItem(
    name: 'FDateField',
    category: 'Form',
    description: 'Date selection form field with calendar popover and text input.',
    builder: (_) => FDateField(
      label: const Text('Appointment Date'),
      description: const Text('Select a date for your appointment.'),
      clearable: true,
    ),
  ),
  WidgetDemoItem(
    name: 'FDateTimePicker',
    category: 'Form',
    description: 'Wheel-based combined date and time picker.',
    builder: (_) => SizedBox(
      height: 220,
      child: FDateTimePicker(control: .managed(initial: DateTime.now())),
    ),
  ),
  WidgetDemoItem(
    name: 'FLabel',
    category: 'Form',
    description: 'Form field wrapper providing label, description, and error text.',
    builder: (_) => const FLabel(
      layout: .vertical,
      label: Text('Username'),
      description: Text('This is your public display name.'),
      error: Text('Username is already taken.'),
      child: FTextField(hint: 'Enter username'),
    ),
  ),
  WidgetDemoItem(
    name: 'FMultiSelect',
    category: 'Form',
    description: 'Multi-value tag selector dropdown with search and rich items.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        FMultiSelect<String>.search(
          const {
            'Apple': 'Apple',
            'Banana': 'Banana',
            'Blueberry': 'Blueberry',
            'Grapes': 'Grapes',
            'Mango': 'Mango',
            'Orange': 'Orange',
          },
          label: const Text('Searchable MultiSelect'),
          hint: const Text('Select fruits'),
          clearable: true,
        ),
        FMultiSelect<String>.rich(
          label: const Text('Rich MultiSelect'),
          description: const Text('Select one or more items.'),
          hint: const Text('Select frameworks'),
          clearable: true,
          format: Text.new,
          children: [
            for (final item in ['Flutter', 'React', 'Vue', 'Svelte', 'Solid', 'Angular'])
              .item(title: Text(item), value: item),
          ],
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FOtpField',
    category: 'Form',
    description: 'One-time password segmented input field with divider.',
    builder: (_) => FOtpField(
      control: const .managed(
        children: [
          FOtpItem(),
          FOtpItem(),
          FOtpItem(),
          FOtpDivider(),
          FOtpItem(),
          FOtpItem(),
          FOtpItem(),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FPicker',
    category: 'Form',
    description: 'Multi-wheel spinner picker.',
    builder: (_) => SizedBox(
      height: 200,
      child: FPicker(
        children: [
          const FPickerWheel(
            flex: 3,
            loop: true,
            children: [
              Text('January'),
              Text('February'),
              Text('March'),
              Text('April'),
              Text('May'),
              Text('June'),
              Text('July'),
              Text('August'),
              Text('September'),
              Text('October'),
              Text('November'),
              Text('December'),
            ],
          ),
          FPickerWheel.builder(flex: 2, builder: (_, index) => Text('${(index % 31) + 1}')),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FRadio',
    category: 'Form',
    description: 'Single radio button with label and description.',
    builder: (_) => const _RadioDemo(),
  ),
  WidgetDemoItem(
    name: 'FSelect',
    category: 'Form',
    description: 'Single-value dropdown select with search and rich items.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        FSelect<String>.search(
          label: const Text('Searchable Select'),
          hint: 'Select a fruit',
          clearable: true,
          items: const {
            'Apple': 'Apple',
            'Banana': 'Banana',
            'Blueberry': 'Blueberry',
            'Grapes': 'Grapes',
            'Mango': 'Mango',
            'Orange': 'Orange',
          },
        ),
        FSelect<String>.rich(
          label: const Text('Rich Select'),
          hint: 'Select issue type',
          format: (s) => s,
          children: [
            .item(
              prefix: const Icon(FLucideIcons.bug),
              title: const Text('Bug'),
              subtitle: const Text('An unexpected problem'),
              value: 'Bug',
            ),
            .item(
              prefix: const Icon(FLucideIcons.sparkles),
              title: const Text('Feature'),
              subtitle: const Text('A new feature or enhancement'),
              value: 'Feature',
            ),
          ],
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FSelectGroup',
    category: 'Form',
    description: 'Checkbox and radio selection groups.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        FSelectGroup<_SampleOption>(
          control: const .managed(initial: {_SampleOption.first}),
          label: const Text('Checkbox Group'),
          description: const Text('Select multiple options.'),
          children: [
            .checkbox(value: _SampleOption.first, label: const Text('Option 1')),
            .checkbox(value: _SampleOption.second, label: const Text('Option 2')),
            .checkbox(value: _SampleOption.third, label: const Text('Option 3')),
          ],
        ),
        FSelectGroup<_SampleOption>(
          control: const .managedRadio(initial: _SampleOption.first),
          label: const Text('Radio Group'),
          description: const Text('Select a single option.'),
          children: [
            .radio(value: _SampleOption.first, label: const Text('All messages')),
            .radio(value: _SampleOption.second, label: const Text('Direct mentions only')),
            .radio(value: _SampleOption.third, label: const Text('Nothing')),
          ],
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FSlider',
    category: 'Form',
    description: 'Continuous range slider and discrete stepped slider.',
    builder: (_) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 40,
        children: [
          FSlider(
            control: .managedContinuousRange(initial: FSliderValue(min: 0.25, max: 0.75)),
            label: const Text('Continuous Range'),
            tooltipBuilder: (_, value) => Text('${(value * 100).round()}%'),
            marks: const [
              .mark(value: 0, label: Text('0%')),
              .mark(value: 0.5, label: Text('50%')),
              .mark(value: 1, label: Text('100%')),
            ],
          ),
          FSlider(
            control: .managedDiscrete(initial: FSliderValue(max: 0.5)),
            label: const Text('Discrete Steps'),
            marks: const [
              .mark(value: 0, label: Text('Low')),
              .mark(value: 0.25),
              .mark(value: 0.5, label: Text('Mid')),
              .mark(value: 0.75),
              .mark(value: 1, label: Text('High')),
            ],
          ),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FSwitch',
    category: 'Form',
    description: 'Toggle switch control.',
    builder: (_) => const _SwitchDemo(),
  ),
  WidgetDemoItem(
    name: 'FTextField',
    category: 'Form',
    description: 'Standard, clearable, password, and multiline text fields.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        FTextField(
          label: const Text('Standard TextField'),
          hint: 'Enter text...',
          clearable: (value) => value.text.isNotEmpty,
        ),
        FTextField.email(
          label: const Text('Email'),
          hint: 'john@doe.com',
        ),
        FTextField.password(
          label: const Text('Password'),
        ),
        const FTextField.multiline(
          label: Text('Multiline'),
          hint: 'Write a longer message...',
          maxLines: 3,
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FTimeField',
    category: 'Form',
    description: 'Time input field with input and wheel picker variants.',
    builder: (_) => const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        FTimeField(
          label: Text('Input TimeField'),
          description: Text('Enter a time.'),
        ),
        FTimeField.picker(
          label: Text('Picker TimeField'),
          description: Text('Select a time from the wheel popover.'),
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FTimePicker',
    category: 'Form',
    description: 'Wheel-based time picker (12h / 24h).',
    builder: (_) => SizedBox(
      height: 200,
      child: FTimePicker(control: .managed(initial: FTime.now())),
    ),
  ),

  // 4. Layout
  WidgetDemoItem(
    name: 'FDivider',
    category: 'Layout',
    description: 'Horizontal and vertical visual separator lines.',
    builder: (_) => const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Section A'),
        FDivider(),
        Text('Section B'),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FResizable',
    category: 'Layout',
    description: 'Split pane container with draggable divider.',
    builder: (_) => SizedBox(
      height: 240,
      child: FResizable(
        axis: Axis.vertical,
        crossAxisExtent: 320,
        children: [
          .fixed(
            extent: 100,
            minExtent: 60,
            builder: (_, _, _) => const Center(child: Text('Top Pane (Drag Divider)')),
          ),
          .flex(
            builder: (_, _, _) => const Center(child: Text('Bottom Pane')),
          ),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FScaffold',
    category: 'Layout',
    description: 'Page layout structure with header, child, and footer.',
    builder: (_) => SizedBox(
      height: 260,
      child: FScaffold(
        header: FHeader.nested(
          title: const Text('Scaffold Header'),
          prefixes: [FHeaderAction.back(onPress: () {})],
        ),
        footer: FBottomNavigationBar(
          index: 0,
          children: const [
            FBottomNavigationBarItem(icon: Icon(FLucideIcons.house), label: Text('Home')),
            FBottomNavigationBarItem(icon: Icon(FLucideIcons.settings), label: Text('Settings')),
          ],
        ),
        child: const Center(child: Text('FScaffold Body Content')),
      ),
    ),
  ),

  // 5. Navigation
  WidgetDemoItem(
    name: 'FBottomNavigationBar',
    category: 'Navigation',
    description: 'Bottom navigation bar with selectable items.',
    builder: (_) => const _BottomNavDemo(),
  ),
  WidgetDemoItem(
    name: 'FBreadcrumb',
    category: 'Navigation',
    description: 'Navigation trail with collapsible menu items.',
    builder: (_) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: FBreadcrumb(
        children: [
          FBreadcrumbItem(onPress: () {}, child: const Text('Forui')),
          FBreadcrumbItem.collapsed(
            menu: [
              FItemGroup(
                children: [
                  FItem(title: const Text('Documentation'), onPress: () {}),
                  FItem(title: const Text('Components'), onPress: () {}),
                ],
              ),
            ],
          ),
          FBreadcrumbItem(onPress: () {}, child: const Text('Navigation')),
          const FBreadcrumbItem(current: true, child: Text('Breadcrumb')),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FHeader',
    category: 'Navigation',
    description: 'Root header and nested header with prefix/suffix actions.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        FHeader(
          title: const Text('Root Header'),
          suffixes: [
            FHeaderAction(icon: const Icon(FLucideIcons.search), onPress: () {}),
            FHeaderAction(icon: const Icon(FLucideIcons.ellipsis), onPress: () {}),
          ],
        ),
        FHeader.nested(
          title: const Text('Nested Header'),
          prefixes: [FHeaderAction.back(onPress: () {})],
          suffixes: [FHeaderAction.x(onPress: () {})],
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FPagination',
    category: 'Navigation',
    description: 'Page number navigation bar.',
    builder: (_) => const FPagination(control: .managed(pages: 10)),
  ),
  WidgetDemoItem(
    name: 'FSidebar',
    category: 'Navigation',
    description: 'Hierarchical sidebar navigation with groups and nested items.',
    builder: (_) => SizedBox(
      height: 360,
      child: FSidebar(
        children: [
          FSidebarGroup(
            label: const Text('Overview'),
            children: [
              FSidebarItem(
                icon: const Icon(FLucideIcons.school),
                label: const Text('Getting Started'),
                initiallyExpanded: true,
                onPress: () {},
                children: [
                  FSidebarItem(label: const Text('Installation'), selected: true, onPress: () {}),
                  FSidebarItem(label: const Text('Themes'), onPress: () {}),
                ],
              ),
              FSidebarItem(
                icon: const Icon(FLucideIcons.box),
                label: const Text('Widgets'),
                onPress: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FTabs',
    category: 'Navigation',
    description: 'Tabbed view switcher.',
    builder: (_) => FTabs(
      children: [
        .entry(
          label: const Text('Account'),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Make changes to your account here.'),
          ),
        ),
        .entry(
          label: const Text('Password'),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Change your password here.'),
          ),
        ),
      ],
    ),
  ),

  // 6. Overlay
  WidgetDemoItem(
    name: 'FContextMenu',
    category: 'Overlay',
    description: 'Long-press or right-click context menu.',
    builder: (_) => FContextMenu(
      menu: [
        .group(
          children: [
            .item(prefix: const Icon(FLucideIcons.scissors), title: const Text('Cut'), onPress: () {}),
            .item(prefix: const Icon(FLucideIcons.copy), title: const Text('Copy'), onPress: () {}),
            .item(prefix: const Icon(FLucideIcons.clipboardPaste), title: const Text('Paste'), onPress: () {}),
          ],
        ),
      ],
      child: FCard(
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Long-press or right-click here to open FContextMenu')),
        ),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FDialog',
    category: 'Overlay',
    description: 'Modal alert and confirmation dialog.',
    builder: (context) => Center(
      child: FButton(
        mainAxisSize: .min,
        onPress: () => showFDialog(
          context: context,
          builder: (context, style, animation) => FDialog(
            style: style,
            animation: animation,
            builder: (context, style) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  DefaultTextStyle.merge(
                    style: style.titleTextStyle,
                    child: const Text('Are you absolutely sure?'),
                  ),
                  DefaultTextStyle.merge(
                    style: style.bodyTextStyle,
                    child: const Text('This action cannot be undone.'),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      FButton(
                        variant: .outline,
                        size: .sm,
                        mainAxisSize: .min,
                        onPress: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      FButton(
                        size: .sm,
                        mainAxisSize: .min,
                        onPress: () => Navigator.of(context).pop(),
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        child: const Text('Show FDialog'),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FSheet (Modal Sheet)',
    category: 'Overlay',
    description: 'Slide-in modal sheet from bottom, top, left, or right.',
    builder: (context) => Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (final (side, label) in [
          (FLayout.btt, 'Bottom Sheet'),
          (FLayout.ttb, 'Top Sheet'),
          (FLayout.ltr, 'Left Sheet'),
          (FLayout.rtl, 'Right Sheet'),
        ])
          FButton(
            variant: .outline,
            size: .sm,
            mainAxisSize: .min,
            onPress: () => showFSheet(
              context: context,
              side: side,
              builder: (context) => FScaffold(
                header: FHeader.nested(
                  title: Text(label),
                  suffixes: [FHeaderAction.x(onPress: () => Navigator.of(context).pop())],
                ),
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      FTextField(label: Text('Name'), hint: 'John Doe'),
                      FTextField(label: Text('Email'), hint: 'john@example.com'),
                    ],
                  ),
                ),
              ),
            ),
            child: Text(label),
          ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FPopover',
    category: 'Overlay',
    description: 'Floating popover anchored to a trigger widget.',
    builder: (_) => Center(
      child: FPopover(
        popoverAnchor: Alignment.topCenter,
        childAnchor: Alignment.bottomCenter,
        popoverBuilder: (context, _) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text('Dimensions'),
                FTextField(label: Text('Width'), hint: '100%'),
                FTextField(label: Text('Height'), hint: '25px'),
              ],
            ),
          ),
        ),
        builder: (_, controller, _) => FButton(
          variant: .outline,
          mainAxisSize: .min,
          onPress: controller.toggle,
          child: const Text('Open FPopover'),
        ),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FPopoverMenu',
    category: 'Overlay',
    description: 'Menu popover with grouped action items and submenus.',
    builder: (_) => Center(
      child: FPopoverMenu(
        menuAnchor: Alignment.topCenter,
        childAnchor: Alignment.bottomCenter,
        menu: [
          .group(
            children: [
              .item(prefix: const Icon(FLucideIcons.user), title: const Text('Personalization'), onPress: () {}),
              .item(prefix: const Icon(FLucideIcons.paperclip), title: const Text('Add attachments'), onPress: () {}),
              .item(prefix: const Icon(FLucideIcons.qrCode), title: const Text('Scan Document'), onPress: () {}),
            ],
          ),
          .group(
            children: [
              .item(prefix: const Icon(FLucideIcons.list), title: const Text('List View'), onPress: () {}),
              .item(prefix: const Icon(FLucideIcons.layoutGrid), title: const Text('Grid View'), onPress: () {}),
            ],
          ),
        ],
        builder: (_, controller, _) => FButton(
          variant: .outline,
          mainAxisSize: .min,
          onPress: controller.toggle,
          child: const Text('Open FPopoverMenu'),
        ),
      ),
    ),
  ),
  WidgetDemoItem(
    name: 'FToast & FToaster',
    category: 'Overlay',
    description: 'Primary and destructive toast notifications.',
    builder: (context) => Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FButton(
          variant: .outline,
          size: .sm,
          mainAxisSize: .min,
          onPress: () => showFToast(
            context: context,
            icon: const Icon(FLucideIcons.info),
            title: const Text('Event has been created'),
            description: const Text('Friday, May 23, 2025 at 9:00 AM'),
          ),
          child: const Text('Primary Toast'),
        ),
        FButton(
          variant: .destructive,
          size: .sm,
          mainAxisSize: .min,
          onPress: () => showFToast(
            context: context,
            variant: .destructive,
            icon: const Icon(FLucideIcons.circleX),
            title: const Text('Something went wrong'),
            description: const Text('There was a problem with your request.'),
          ),
          child: const Text('Destructive Toast'),
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FTooltip',
    category: 'Overlay',
    description: 'Hover or long-press contextual tooltip.',
    builder: (_) => Center(
      child: FTooltipGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            FTooltip(
              tipBuilder: (_, _) => const Text('Bold'),
              child: FButton.icon(variant: .outline, onPress: () {}, child: const Icon(FLucideIcons.bold)),
            ),
            FTooltip(
              tipBuilder: (_, _) => const Text('Italic'),
              child: FButton.icon(variant: .outline, onPress: () {}, child: const Icon(FLucideIcons.italic)),
            ),
            FTooltip(
              tipBuilder: (_, _) => const Text('Underline'),
              child: FButton.icon(variant: .outline, onPress: () {}, child: const Icon(FLucideIcons.underline)),
            ),
          ],
        ),
      ),
    ),
  ),

  // 7. Tile
  WidgetDemoItem(
    name: 'FTile',
    category: 'Tile',
    description: 'Tappable list tile with prefix, title, subtitle, details, and suffix.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        FTile(
          prefix: const Icon(FLucideIcons.user),
          title: const Text('Personalization'),
          subtitle: const Text('Manage your preferences'),
          details: const Text('Default'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
        FTile(
          variant: .destructive,
          prefix: const Icon(FLucideIcons.logOut),
          title: const Text('Sign Out'),
          onPress: () {},
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FTileGroup',
    category: 'Tile',
    description: 'Grouped tiles with label, description, and dividers.',
    builder: (_) => FTileGroup(
      label: const Text('Settings'),
      description: const Text('Personalize your experience.'),
      divider: .indented,
      children: [
        .tile(
          prefix: const Icon(FLucideIcons.user),
          title: const Text('Personalization'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
        .tile(
          prefix: const Icon(FLucideIcons.wifi),
          title: const Text('WiFi'),
          details: const Text('Connected'),
          suffix: const Icon(FLucideIcons.chevronRight),
          onPress: () {},
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FSelectTileGroup',
    category: 'Tile',
    description: 'Multi-select and radio-select tile groups.',
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        FSelectTileGroup<_SampleOption>(
          control: const .managed(initial: {_SampleOption.first}),
          label: const Text('Multi-Select Tiles'),
          children: const [
            .tile(title: Text('Recents'), suffix: Icon(FLucideIcons.timer), value: _SampleOption.first),
            .tile(title: Text('Home'), suffix: Icon(FLucideIcons.house), value: _SampleOption.second),
            .tile(title: Text('Applications'), suffix: Icon(FLucideIcons.appWindowMac), value: _SampleOption.third),
          ],
        ),
        FSelectTileGroup<_SampleOption>(
          control: const .managedRadio(initial: _SampleOption.first),
          label: const Text('Radio Tiles'),
          children: const [
            FSelectTile.suffix(prefix: Icon(FLucideIcons.list), title: Text('List View'), value: _SampleOption.first),
            FSelectTile.suffix(
              prefix: Icon(FLucideIcons.layoutGrid),
              title: Text('Grid View'),
              value: _SampleOption.second,
            ),
          ],
        ),
      ],
    ),
  ),
  WidgetDemoItem(
    name: 'FSelectMenuTile',
    category: 'Tile',
    description: 'Tile that opens a selectable popover menu.',
    builder: (_) => FSelectMenuTile<_SampleOption>.fromMap(
      const {
        'All': _SampleOption.first,
        'Direct Messages': _SampleOption.second,
        'None': _SampleOption.third,
      },
      selectControl: const .managed(initial: {_SampleOption.first}),
      prefix: const Icon(FLucideIcons.bell),
      title: const Text('Notifications'),
      detailsBuilder: (_, values, _) => Text(switch (values.firstOrNull) {
        _SampleOption.first => 'All',
        _SampleOption.second => 'Direct Messages',
        _ => 'None',
      }),
    ),
  ),
];

class _DeterminateProgressDemo extends StatefulWidget {
  const _DeterminateProgressDemo();

  @override
  State<_DeterminateProgressDemo> createState() => _DeterminateProgressDemoState();
}

class _DeterminateProgressDemoState extends State<_DeterminateProgressDemo> {
  double _value = 0.4;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      FDeterminateProgress(value: _value),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          FButton(
            variant: .outline,
            size: .sm,
            mainAxisSize: .min,
            onPress: () => setState(() => _value = (_value - 0.2).clamp(0.0, 1.0)),
            child: const Text('-20%'),
          ),
          FButton(
            variant: .outline,
            size: .sm,
            mainAxisSize: .min,
            onPress: () => setState(() => _value = (_value + 0.2).clamp(0.0, 1.0)),
            child: const Text('+20%'),
          ),
        ],
      ),
    ],
  );
}

class _CheckboxDemo extends StatefulWidget {
  const _CheckboxDemo();

  @override
  State<_CheckboxDemo> createState() => _CheckboxDemoState();
}

class _CheckboxDemoState extends State<_CheckboxDemo> {
  bool _checked = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      FCheckbox(
        label: const Text('Accept terms and conditions'),
        description: const Text('You agree to our terms and conditions.'),
        value: _checked,
        onChange: (value) => setState(() => _checked = value),
      ),
      FCheckbox(
        label: const Text('Disabled checkbox'),
        description: const Text('This checkbox is disabled.'),
        enabled: false,
        value: false,
        onChange: (_) {},
      ),
    ],
  );
}

class _RadioDemo extends StatefulWidget {
  const _RadioDemo();

  @override
  State<_RadioDemo> createState() => _RadioDemoState();
}

class _RadioDemoState extends State<_RadioDemo> {
  bool _value = true;

  @override
  Widget build(BuildContext context) => FRadio(
    label: const Text('Default Option'),
    description: const Text('The description of the default option.'),
    value: _value,
    onChange: (value) => setState(() => _value = value),
  );
}

class _SwitchDemo extends StatefulWidget {
  const _SwitchDemo();

  @override
  State<_SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<_SwitchDemo> {
  bool _value = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      FSwitch(
        label: const Text('Airplane Mode'),
        description: const Text('Disable all wireless connections.'),
        value: _value,
        onChange: (value) => setState(() => _value = value),
      ),
      FSwitch(
        label: const Text('Disabled Switch'),
        enabled: false,
        value: false,
        onChange: (_) {},
      ),
    ],
  );
}

class _BottomNavDemo extends StatefulWidget {
  const _BottomNavDemo();

  @override
  State<_BottomNavDemo> createState() => _BottomNavDemoState();
}

class _BottomNavDemoState extends State<_BottomNavDemo> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => FBottomNavigationBar(
    index: _index,
    onChange: (index) => setState(() => _index = index),
    children: const [
      FBottomNavigationBarItem(icon: Icon(FLucideIcons.house), label: Text('Home')),
      FBottomNavigationBarItem(icon: Icon(FLucideIcons.layoutGrid), label: Text('Browse')),
      FBottomNavigationBarItem(icon: Icon(FLucideIcons.search), label: Text('Search')),
      FBottomNavigationBarItem(icon: Icon(FLucideIcons.settings), label: Text('Settings')),
    ],
  );
}
