import "dart:ui" show ImageByteFormat, PointerDeviceKind;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart" show RenderRepaintBoundary;
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ribbon/material_ribbon.dart";
import "package:mono_nui/app/app_destination.dart";
import "package:mono_nui/app/navigation_style.dart";
import "package:mono_nui/app/theme/theme_palette.dart";
import "package:mono_nui/features/about/data/app_information.dart";
import "package:mono_nui/features/character_appearance/presentation/appearance_module_page.dart";
import "package:mono_nui/features/character_appearance/presentation/character_selection_page.dart";
import "package:mono_nui/features/settings/application/appearance_settings.dart";
import "package:mono_nui/main.dart";

void main() {
  testWidgets("desktop rail switches between the four destinations", (
    tester,
  ) async {
    final info = (await tester.runAsync(
      () => AppInformation.load(rootBundle),
    ))!;
    await _pumpApp(tester, const Size(1280, 800));

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey("welcome-greeting")), findsOneWidget);
    expect(find.text("尚無最近開啟檔案"), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.home)).dy,
      lessThan(tester.getCenter(find.byIcon(Icons.settings)).dy),
    );

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text("調整適合自己的寫作環境"), findsOneWidget);
    expect(find.text("編輯與輸入"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    expect(find.text("使用說明準備中。"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info));
    await tester.pumpAndSettle();
    expect(
      find.text("MonoNui ${info.majorVersion} ${info.stage}"),
      findsOneWidget,
    );
    expect(find.text("Codename ${info.codename}"), findsOneWidget);
    expect(find.text("Ver ${info.version}"), findsOneWidget);
    expect(find.text("Build ${info.build}"), findsOneWidget);
    expect(find.text("角色背景設計"), findsOneWidget);
    expect(find.text("主要功能"), findsOneWidget);
    expect(find.text("開放原始碼授權"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey("welcome-greeting")), findsOneWidget);
  });

  testWidgets("floating actions switch, close and reopen the editor sidebar", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(1280, 1000));
    final home = find.byKey(const ValueKey(AppDestination.home));
    final selection = find.byKey(
      const ValueKey(AppDestination.characterSelection),
    );
    final right = find.byKey(const ValueKey("desktop-right-sidebar"));
    final left = find.byKey(const ValueKey("desktop-sidebar"));
    final preview = find.byKey(const ValueKey("desktop-character-preview"));
    final settings = find.byTooltip("角色設定");
    final adjustments = find.byTooltip("微調選項");
    final close = find.byTooltip("關閉右側欄");
    expect(tester.getTopLeft(selection).dy, tester.getBottomLeft(home).dy);
    final initialDashboard = tester.getRect(right);
    expect(
      find.descendant(of: right, matching: find.text("角色設定")),
      findsOneWidget,
    );

    await tester.tap(selection);
    await tester.pumpAndSettle();
    expect(find.byType(CharacterSelectionPage), findsOneWidget);
    expect(tester.getRect(right), initialDashboard);
    expect(
      tester.getTopLeft(right).dx,
      greaterThan(tester.getTopRight(left).dx),
    );
    expect(tester.getTopRight(right).dx, 1280);
    expect(
      find.descendant(of: right, matching: find.text("角色設定")),
      findsOneWidget,
    );

    final add = find.widgetWithText(FilledButton, "新增角色");
    final fields = find.descendant(
      of: right,
      matching: find.byType(TextFormField),
    );
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, "澪");
    await tester.enterText(fields.last, "測試備註");
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text("未命名角色 2"), findsWidgets);
    await tester.tap(find.widgetWithText(ListTile, "澪"));
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(fields.last).initialValue, "測試備註");

    final eyes = find.byKey(const ValueKey(AppDestination.eyes));
    await tester.tap(eyes);
    await tester.pumpAndSettle();
    expect(fields, findsNWidgets(2));
    expect(
      tester.getRect(preview).contains(tester.getCenter(settings)),
      isTrue,
    );
    expect(
      tester.getRect(preview).contains(tester.getCenter(adjustments)),
      isTrue,
    );
    await tester.tap(adjustments);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: right, matching: find.text("眼睛微調選項")),
      findsOneWidget,
    );
    expect(
      find.descendant(of: right, matching: find.text("目前沒有微調選項。")),
      findsOneWidget,
    );
    expect(
      find.descendant(of: right, matching: find.byType(Slider)),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey(AppDestination.faceShape)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: right, matching: find.text("臉型微調選項")),
      findsOneWidget,
    );
    final previewWidth = tester.getSize(preview).width;
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(right, findsNothing);
    expect(tester.getSize(preview).width, greaterThan(previewWidth));
    await tester.tap(selection);
    await tester.pumpAndSettle();
    expect(right, findsNothing);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(tester.getRect(right), initialDashboard);
    expect(tester.widget<TextFormField>(fields.first).initialValue, "澪");
    expect(tester.widget<TextFormField>(fields.last).initialValue, "測試備註");
    expect(tester.takeException(), isNull);
  });

  testWidgets("preview zoom persists after closing the sidebar and resizing", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(1280, 800));
    final preview = find.byKey(const ValueKey("desktop-character-preview"));
    final right = find.byKey(const ValueKey("desktop-right-sidebar"));
    final zoomIn = find.widgetWithIcon(IconButton, Icons.zoom_in);
    final zoomOut = find.widgetWithIcon(IconButton, Icons.zoom_out);
    final reset = find.widgetWithIcon(IconButton, Icons.center_focus_strong);
    expect(tester.widget<IconButton>(zoomIn).onPressed, isNull);
    await tester.tap(
      find.descendant(
        of: right,
        matching: find.widgetWithText(TextButton, "新增角色"),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey(AppDestination.eyes)));
    await tester.pumpAndSettle();

    final canvasScale = find.descendant(
      of: preview,
      matching: find.byType(AnimatedScale),
    );
    for (var i = 0; i < 4; i++) {
      await tester.tap(zoomIn);
      await tester.pumpAndSettle();
    }
    expect(tester.widget<AnimatedScale>(canvasScale).scale, 2);
    expect(tester.widget<IconButton>(zoomIn).onPressed, isNull);
    expect(tester.getRect(preview).contains(tester.getCenter(zoomIn)), isTrue);

    await tester.tap(find.byTooltip("關閉右側欄"));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(canvasScale).scale, 2);
    expect(right, findsNothing);

    tester.view.physicalSize = const Size(680, 800);
    await tester.pumpAndSettle();
    expect(preview, findsNothing);
    final embeddedScale = find.byType(AnimatedScale);
    expect(tester.widget<AnimatedScale>(embeddedScale).scale, 2);
    await tester.tap(zoomOut);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(embeddedScale).scale, 1.75);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(embeddedScale).scale, 1);
    expect(tester.widget<IconButton>(reset).onPressed, isNull);

    await tester.tap(find.byTooltip("微調選項"));
    await tester.pumpAndSettle();
    expect(right, findsOneWidget);
    expect(find.text("眼睛微調選項"), findsOneWidget);
  });

  testWidgets("character settings stay reachable on compact layouts", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(900, 900));
    const destination = AppDestination.characterSelection;
    final selection = find.byKey(const ValueKey(destination));
    final options = find.byTooltip("角色設定");
    final right = find.byKey(const ValueKey("desktop-right-sidebar"));
    await tester.tap(selection);
    await tester.pumpAndSettle();
    expect(right, findsOneWidget);
    expect(options, findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, "新增角色"));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(390, 800);
    await tester.pumpAndSettle();
    expect(right, findsNothing);
    expect(options, findsOneWidget);
    await tester.tap(find.byIcon(Icons.dashboard_customize_outlined));
    await tester.pumpAndSettle();
    expect(tester.widget<ListTile>(selection).selected, isTrue);
    await tester.tap(selection);
    await tester.pumpAndSettle();

    await tester.tap(options);
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    final field = find
        .descendant(of: sheet, matching: find.byType(TextFormField))
        .first;
    await tester.enterText(field, "杏");
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("關閉右側欄"));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, "杏"), findsOneWidget);
    await tester.tap(find.byTooltip("微調選項"));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: sheet, matching: find.text("目前沒有微調選項。")),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "desktop sidebar scales with available width and keeps source padding",
    (tester) async {
      await _pumpApp(tester, const Size(2400, 800));
      final sidebar = find.byKey(const ValueKey("desktop-sidebar"));
      final divider = find.bySemanticsLabel("調整側欄寬度");
      final greeting = find.byKey(const ValueKey("welcome-greeting"));
      expect(tester.getSize(sidebar).width, 579.75);
      expect(tester.getSize(divider).width, 8);
      expect(
        tester.getTopLeft(greeting).dx - tester.getTopLeft(sidebar).dx,
        16,
      );

      tester.view.physicalSize = const Size(1600, 800);
      await tester.pumpAndSettle();
      final initialWidth = tester.getSize(sidebar).width;
      expect(initialWidth, 400);

      final drag = await tester.startGesture(tester.getCenter(divider));
      await drag.moveBy(const Offset(32, 0));
      await tester.pumpAndSettle();
      final startedWidth = tester.getSize(sidebar).width;
      await drag.moveBy(const Offset(24, 0));
      await drag.moveBy(const Offset(40, 0));
      await drag.up();
      await tester.pumpAndSettle();
      final draggedWidth = tester.getSize(sidebar).width;
      expect(draggedWidth, greaterThan(initialWidth));
      expect(draggedWidth, closeTo(startedWidth + 64, .001));

      final dividerLine = find.descendant(
        of: divider,
        matching: find.byType(VerticalDivider),
      );
      Focus.of(tester.element(dividerLine)).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      final adjustedWidth = tester.getSize(sidebar).width;
      expect(adjustedWidth, closeTo(draggedWidth - 24, .001));

      tester.view.physicalSize = const Size(2400, 800);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(sidebar).width,
        closeTo(adjustedWidth * 2319 / 1519, .001),
      );
      expect(
        tester.getTopLeft(greeting).dx - tester.getTopLeft(sidebar).dx,
        24,
      );

      await tester.drag(divider, const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(tester.getSize(sidebar).width, closeTo(2319 * 0.4, .001));

      tester.view.physicalSize = const Size(840, 800);
      await tester.pumpAndSettle();
      expect(tester.getSize(sidebar).width, closeTo(568.84, .001));
      expect(divider, findsNothing);

      tester.view.physicalSize = const Size(839, 800);
      await tester.pumpAndSettle();
      expect(divider, findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets("narrow layout keeps the selected page and appearance settings", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(600, 800));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    final slider = find.byType(Slider);
    expect(
      tester
          .widget<Padding>(find.byKey(const ValueKey("font-size-setting")))
          .padding,
      const EdgeInsets.symmetric(vertical: 4),
    );
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    final initialFontSize = Theme.of(
      tester.element(slider),
    ).textTheme.bodyMedium!.fontSize!;
    final sliderBounds = tester.getRect(slider);
    await tester.tapAt(sliderBounds.centerRight - const Offset(8, 0));
    await tester.pumpAndSettle();
    expect(find.text("20 sp"), findsOneWidget);
    expect(
      Theme.of(tester.element(slider)).textTheme.bodyMedium!.fontSize,
      closeTo(initialFontSize * 20 / 14, 0.001),
    );

    final darkPreview = find.byKey(const ValueKey("settings-mode-dark"));
    await tester.ensureVisible(darkPreview);
    await tester.tap(darkPreview);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(slider)).brightness, Brightness.dark);

    tester.view.physicalSize = const Size(599, 800);
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.byType(MaterialRibbon), findsOneWidget);
    expect(find.text("桌機導覽樣式"), findsNothing);
    expect(find.text("20 sp"), findsOneWidget);

    tester.view.physicalSize = const Size(320, 560);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    final helpPlaceholder = find.text("使用說明準備中。");
    final helpPane = find.byKey(const ValueKey("help-single-pane"));
    await tester.scrollUntilVisible(
      helpPlaceholder,
      100,
      scrollable: find
          .descendant(of: helpPane, matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(helpPane).contains(tester.getCenter(helpPlaceholder)),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("help follows the two-pane layout and filters its directory", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(3000, 800));
    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();

    final directory = find.byKey(const ValueKey("help-directory"));
    final article = find.byKey(const ValueKey("help-article"));
    expect(
      tester.getTopLeft(directory).dx,
      lessThan(tester.getTopLeft(article).dx),
    );
    expect(find.text("使用說明準備中。"), findsOneWidget);
    await tester.enterText(find.byType(TextField), "找不到的項目");
    await tester.pumpAndSettle();
    expect(find.text("找不到符合的說明"), findsOneWidget);
    await tester.tap(find.text("返回目錄"));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: directory, matching: find.text("說明首頁")),
      findsOneWidget,
    );
  });

  testWidgets(
    "desktop drawer divides all 18 destinations into named sections",
    (tester) async {
      await _pumpApp(
        tester,
        const Size(1280, 1000),
        settings: const AppearanceSettings(
          navigationStyle: NavigationStyle.railButtonDrawer,
        ),
      );
      await tester.tap(find.byIcon(Icons.menu_open));
      await tester.pumpAndSettle();

      final moduleList = find.descendant(
        of: find.byKey(const PageStorageKey("desktop-module-list")),
        matching: find.byType(Scrollable),
      );
      for (final (group, title, labels) in [
        (ModuleGroup.body, "身體", ["臉型", "眼睛", "嘴型"]),
        (ModuleGroup.hair, "頭髮", ["髮型（套組）", "前髮", "後髮", "側髮（馬尾等）", "呆毛"]),
        (ModuleGroup.clothing, "衣物", ["套裝", "上衣", "衣褲", "襪子", "鞋子"]),
        (ModuleGroup.accessories, "裝飾", ["頭飾", "眼鏡", "項鍊", "手環", "其他"]),
      ]) {
        final section = find.byKey(ValueKey(group));
        final heading = find.descendant(
          of: section,
          matching: find.text(title),
        );
        await tester.scrollUntilVisible(heading, 150, scrollable: moduleList);
        final groupIcon = find.descendant(
          of: section,
          matching: find.byIcon(group.icon),
        );
        expect(
          tester.getCenter(groupIcon).dx,
          lessThan(tester.getCenter(heading).dx),
        );
        expect(
          find.descendant(of: section, matching: find.byType(Divider)),
          findsOneWidget,
        );
        final sectionText = find.descendant(
          of: section,
          matching: find.byType(Text),
        );
        expect(tester.widgetList<Text>(sectionText).map((text) => text.data), [
          title,
          ...labels,
        ]);
        await tester.tap(heading, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceModulePage), findsNothing);
        expect(
          find.descendant(of: section, matching: find.text(labels.first)),
          findsOneWidget,
        );
      }

      final glasses = find.byKey(const ValueKey(AppDestination.glasses));
      await tester.scrollUntilVisible(glasses, 150, scrollable: moduleList);
      await tester.tap(glasses);
      await tester.pumpAndSettle();
      final page = tester.widget<AppearanceModulePage>(
        find.byType(AppearanceModulePage),
      );
      expect(page.title, "眼鏡");
      expect(page.groupLabel, "裝飾");
    },
  );

  testWidgets("desktop selection highlight is clipped at the fixed footer", (
    tester,
  ) async {
    final boundaryKey = GlobalKey();
    await _pumpApp(
      tester,
      const Size(1280, 800),
      settings: const AppearanceSettings(
        navigationStyle: NavigationStyle.railButtonDrawer,
      ),
      boundaryKey: boundaryKey,
    );
    await tester.tap(find.byIcon(Icons.menu_open));
    await tester.pumpAndSettle();

    final list = find.byKey(const PageStorageKey("desktop-module-list"));
    final scrollable = find.descendant(
      of: list,
      matching: find.byType(Scrollable),
    );
    final glasses = find.byKey(const ValueKey(AppDestination.glasses));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(AppDestination.otherAccessories)),
      200,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(glasses);
    await tester.pumpAndSettle();

    final viewport = tester.getRect(list);
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(
      position.pixels + tester.getBottomLeft(glasses).dy - viewport.bottom - 18,
    );
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(glasses).dy, closeTo(viewport.bottom + 18, 1));

    final x = (viewport.right - 30).floor();
    final y = viewport.bottom.floor();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundaryKey),
    );
    final colors = Theme.of(tester.element(list)).colorScheme;
    final pixels = await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final bytes = (await image.toByteData(
          format: ImageByteFormat.rawRgba,
        ))!;
        return [
          bytes.getUint32(((y - 8) * image.width + x) * 4),
          bytes.getUint32(((y + 8) * image.width + x) * 4),
        ];
      } finally {
        image.dispose();
      }
    });
    int rgba(Color color) {
      final argb = color.toARGB32();
      return ((argb & 0xFFFFFF) << 8) | (argb >> 24);
    }

    expect(pixels, [
      rgba(colors.secondaryContainer),
      rgba(colors.surfaceContainerLow),
    ]);
  });

  testWidgets(
    "rail and phone drawer provide direct access to second-level modules",
    (tester) async {
      await _pumpApp(tester, const Size(1280, 800));
      final body = find.byKey(const ValueKey(ModuleGroup.body));
      final bodyIcon = find.descendant(
        of: body,
        matching: find.byIcon(ModuleGroup.body.icon),
      );
      final rules = find.descendant(of: body, matching: find.byType(Divider));
      expect(
        find.descendant(of: body, matching: find.text("身體")),
        findsNothing,
      );
      expect(
        find.descendant(of: body, matching: find.byTooltip("身體")),
        findsOneWidget,
      );
      expect(rules, findsNWidgets(2));
      final iconCenter = tester.getCenter(bodyIcon);
      expect(iconCenter.dx, tester.getCenter(body).dx);
      expect(tester.getCenter(rules.first).dx, lessThan(iconCenter.dx));
      expect(tester.getCenter(rules.last).dx, greaterThan(iconCenter.dx));
      expect(tester.getCenter(rules.first).dy, iconCenter.dy);
      expect(tester.getCenter(rules.last).dy, iconCenter.dy);
      await tester.tap(find.byKey(const ValueKey(AppDestination.eyes)));
      await tester.pumpAndSettle();
      final page = find.byType(AppearanceModulePage);
      expect(tester.widget<AppearanceModulePage>(page).title, "眼睛");

      tester.view.physicalSize = const Size(390, 720);
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        4,
      );
      expect(tester.widget<AppearanceModulePage>(page).title, "眼睛");

      await tester.tap(find.byIcon(Icons.dashboard_customize_outlined));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey(AppDestination.eyes)))
            .selected,
        isTrue,
      );
      final hair = find.byKey(const ValueKey(ModuleGroup.hair));
      expect(
        find.descendant(of: hair, matching: find.text("頭髮")),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hair, matching: find.byType(Divider)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: hair, matching: find.byIcon(ModuleGroup.hair.icon)),
        findsOneWidget,
      );
      final sideHair = find.byKey(const ValueKey(AppDestination.sideHair));
      await tester.scrollUntilVisible(
        sideHair,
        150,
        scrollable: find.descendant(
          of: find.byKey(const PageStorageKey("module-drawer-list")),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(sideHair);
      await tester.pumpAndSettle();
      expect(
        tester.state<ScaffoldState>(find.byType(Scaffold)).isDrawerOpen,
        isFalse,
      );
      expect(tester.widget<AppearanceModulePage>(page).title, "側髮（馬尾等）");
    },
  );

  testWidgets(
    "file ribbon shows both groups and collapses",
    (tester) async {
      await _pumpApp(tester, const Size(1280, 800));
      final ribbon = find.byType(MaterialRibbon);
      final tab = find.widgetWithText(ChoiceChip, "檔案");
      final expandedTabOffset =
          tester.getCenter(tab).dy - tester.getTopLeft(ribbon).dy;
      final tabs = tester.widget<MaterialRibbon>(ribbon).tabs;
      final groups = tabs.single.groups;
      expect(tabs.single.label, "檔案");
      expect(groups.map((group) => group.label), ["專案", "資料交換"]);
      expect(groups[0].commands.map((command) => command.label), [
        "儲存檔案",
        "新建檔案",
        "開啟檔案",
        "另存新檔",
      ]);
      expect(groups[1].commands.map((command) => command.label), ["匯入", "匯出"]);
      for (final command in groups.expand((group) => group.commands)) {
        expect(command.enabledFor(const RibbonContext()), isFalse);
        expect(command.disabledReasonFor(const RibbonContext()), isNotEmpty);
        expect(find.byIcon(command.icon), findsOneWidget);
      }

      expect(
        tester.getTopLeft(find.byIcon(Icons.save_outlined)).dx -
            tester.getTopLeft(ribbon).dx,
        inInclusiveRange(0, 48),
      );
      expect(
        tester.getCenter(find.byIcon(Icons.note_add_outlined)).dy,
        tester.getCenter(find.byIcon(Icons.input)).dy,
      );
      expect(
        tester.getCenter(find.byIcon(Icons.folder_open_outlined)).dy,
        tester.getCenter(find.byIcon(Icons.output)).dy,
      );
      expect(
        tester.getBottomLeft(find.text("專案")).dy,
        tester.getBottomLeft(find.text("資料交換")).dy,
      );

      await tester.tap(find.byTooltip("收合功能區（Ctrl+F1）"));
      await tester.pumpAndSettle();
      final tabBounds = tester.getRect(tab);
      final headerBounds = tester.getRect(ribbon);
      expect(
        tabBounds.top - headerBounds.top,
        closeTo(headerBounds.bottom - tabBounds.bottom, .01),
      );
      expect(
        tabBounds.center.dy - headerBounds.top,
        closeTo(expandedTabOffset, .01),
      );
      expect(find.text("檔案"), findsOneWidget);
      expect(find.byIcon(Icons.note_add_outlined), findsNothing);
      await tester.tap(find.byTooltip("展開功能區（Ctrl+F1）"));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.note_add_outlined), findsOneWidget);

      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(640, 300);
      await tester.pumpAndSettle();
      expect(tester.widget<MaterialRibbon>(ribbon).compact, isTrue);
      expect(find.text("檔案"), findsOneWidget);
      expect(
        tester.getTopLeft(find.byIcon(Icons.note_add_outlined)).dx -
            tester.getTopLeft(ribbon).dx,
        inInclusiveRange(0, 48),
      );
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({TargetPlatform.windows}),
  );

  testWidgets(
    "phone ribbon scrolls in Moderate and switches to Concise and Full",
    (tester) async {
      await _pumpApp(tester, const Size(320, 720));
      final ribbon = find.byType(MaterialRibbon);
      Finder inRibbon(Finder finder) =>
          find.descendant(of: ribbon, matching: finder);
      expect(inRibbon(find.text("檔案")), findsOneWidget);
      expect(inRibbon(find.text("新建檔案")), findsOneWidget);
      expect(inRibbon(find.text("專案")), findsNothing);
      expect(
        tester.getCenter(find.byIcon(Icons.note_add_outlined)).dy,
        tester.getCenter(find.byIcon(Icons.save_outlined)).dy,
      );

      final commands = inRibbon(find.byType(RibbonHorizontalScrollView)).last;
      final scrolling = find.descendant(
        of: commands,
        matching: find.byType(Scrollable),
      );
      expect(
        tester.state<ScrollableState>(scrolling).position.maxScrollExtent,
        greaterThan(0),
      );
      await tester.drag(commands, const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(scrolling).position.pixels,
        greaterThan(0),
      );

      tester.view.physicalSize = const Size(780, 480);
      await tester.pumpAndSettle();
      expect(tester.widget<MaterialRibbon>(ribbon).compact, isTrue);
      tester.view.physicalSize = const Size(320, 720);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      final concise = find.byKey(const ValueKey("settings-mode-concise"));
      await tester.ensureVisible(concise);
      await tester.tap(concise);
      await tester.pumpAndSettle();
      expect(inRibbon(find.text("新建檔案")), findsNothing);
      expect(inRibbon(find.byIcon(Icons.note_add_outlined)), findsOneWidget);
      expect(inRibbon(find.byTooltip("新建檔案\n專案檔案功能尚未接上。")), findsOneWidget);

      final full = find.byKey(const ValueKey("settings-mode-full"));
      await tester.ensureVisible(full);
      await tester.tap(full);
      await tester.pumpAndSettle();
      expect(tester.widget<MaterialRibbon>(ribbon).compact, isFalse);
      expect(tester.getSize(ribbon).height, 210);
      expect(inRibbon(find.text("專案")), findsOneWidget);
      expect(inRibbon(find.text("資料交換")), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets("settings switch between labels, tooltips and a pinned drawer", (
    tester,
  ) async {
    await _pumpApp(tester, const Size(1280, 800));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    final panel = find.byKey(const ValueKey("desktop-navigation-surface"));
    final sidebar = find.byKey(const ValueKey("desktop-sidebar"));
    final homeLabel = find.descendant(of: panel, matching: find.text("首頁"));
    expect(homeLabel, findsOneWidget);
    expect(tester.getSize(panel).width, 81);

    await _chooseNavigation(tester, NavigationStyle.railTooltip);
    expect(tester.getSize(panel).width, 57);
    expect(homeLabel, findsNothing);
    expect(find.byKey(const ValueKey("navigation-toggle")), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.byIcon(Icons.home)));
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();
    expect(find.text("首頁"), findsOneWidget);
    await mouse.removePointer();
    await tester.pumpAndSettle();

    await _chooseNavigation(tester, NavigationStyle.railButtonDrawer);
    final before = tester.getTopLeft(sidebar).dx;
    await tester.tap(find.byIcon(Icons.menu_open));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 256);
    expect(tester.getTopLeft(sidebar).dx, greaterThan(before));
    expect(homeLabel, findsOneWidget);

    await tester.tap(find.byIcon(Icons.help_outline));
    await tester.pumpAndSettle();
    expect(find.text("使用說明準備中。"), findsOneWidget);
    expect(tester.getSize(panel).width, 256);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 57);
    expect(tester.getTopLeft(sidebar).dx, before);
  });

  testWidgets("expanding the drawer preserves icon positions and scroll", (
    tester,
  ) async {
    await _pumpApp(
      tester,
      const Size(1280, 800),
      settings: const AppearanceSettings(
        navigationStyle: NavigationStyle.railButtonDrawer,
      ),
    );
    final list = find.byKey(const PageStorageKey("desktop-module-list"));
    final scrollable = find.descendant(
      of: list,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(380);
    await tester.pumpAndSettle();

    final group = find.byKey(const ValueKey(ModuleGroup.clothing));
    final groupIcon = find.descendant(
      of: group,
      matching: find.byIcon(ModuleGroup.clothing.icon),
    );
    final outfit = find.byKey(const ValueKey(AppDestination.outfit));
    final outfitIcon = find.descendant(
      of: outfit,
      matching: find.byIcon(AppDestination.outfit.icon),
    );
    expect(groupIcon.hitTestable(), findsOneWidget);
    expect(outfitIcon.hitTestable(), findsOneWidget);
    final groupCenter = tester.getCenter(groupIcon);
    final outfitCenter = tester.getCenter(outfitIcon);
    final toggle = find.byKey(const ValueKey("navigation-toggle"));

    for (final expanded in [true, false]) {
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(tester.getCenter(groupIcon), groupCenter);
      expect(tester.getCenter(outfitIcon), outfitCenter);
      expect(position.pixels, 380);
      expect(
        find.descendant(of: outfit, matching: find.text("套裝")),
        expanded ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets("hover previews over content and pinning makes room for it", (
    tester,
  ) async {
    await _pumpApp(
      tester,
      const Size(1920, 800),
      settings: const AppearanceSettings(
        navigationStyle: NavigationStyle.railHoverDrawer,
      ),
    );
    final panel = find.byKey(const ValueKey("desktop-navigation-surface"));
    final sidebar = find.byKey(const ValueKey("desktop-sidebar"));
    final before = tester.getTopLeft(sidebar).dx;
    const outside = Offset(480, 400);
    final inside = tester.getCenter(find.byIcon(Icons.home));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: outside);

    await mouse.moveTo(inside);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 256);
    expect(tester.getTopLeft(sidebar).dx, before);
    expect(tester.getSize(sidebar).width, 465.75);

    await mouse.moveTo(outside);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 57);

    await mouse.moveTo(inside);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.push_pin_outlined));
    await tester.pumpAndSettle();
    await mouse.moveTo(outside);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(tester.getSize(panel).width, 256);
    expect(tester.getTopLeft(sidebar).dx, 256);
    expect(tester.getSize(sidebar).width, 416);
    await mouse.removePointer();
  });

  testWidgets("restored theme swatches and collapsible settings stay in sync", (
    tester,
  ) async {
    await _pumpApp(
      tester,
      const Size(1280, 1000),
      settings: AppearanceSettings(themeColor: Color(Colors.grey.toARGB32())),
    );
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    final swatches = find.byKey(const ValueKey("theme-swatches"));
    expect(tester.widget<Wrap>(swatches).spacing, 8);
    expect(tester.widget<Wrap>(swatches).runSpacing, 8);
    Finder colorCheck(Finder swatch) =>
        find.descendant(of: swatch, matching: find.byIcon(Icons.check));
    expect(colorCheck(find.byTooltip("灰色")), findsOneWidget);

    for (final name in [
      "高對比",
      "Show Your Pride／彩虹旗",
      "Show Your Pride／女同志",
      "Show Your Pride／雙性戀",
      "Show Your Pride／跨性別",
    ]) {
      final swatch = find.byTooltip(name);
      await tester.ensureVisible(swatch);
      await tester.tap(swatch);
      await tester.pumpAndSettle();
      expect(colorCheck(swatch), findsOneWidget);
    }
    expect(find.byType(PrideEdgeGlow), findsOneWidget);

    final header = find.text("外觀與介面");
    await tester.ensureVisible(header);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    await tester.tap(header);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    expect(colorCheck(find.byTooltip("Show Your Pride／跨性別")), findsOneWidget);
    expect(find.text("除了使用這個主題外，你還可以做什麼……"), findsOneWidget);

    final red = find.byTooltip("紅色");
    await tester.ensureVisible(red);
    await tester.tap(red);
    await tester.pumpAndSettle();
    expect(find.byType(PrideEdgeGlow), findsNothing);
    expect(colorCheck(red), findsOneWidget);
    expect(find.text("除了使用這個主題外，你還可以做什麼……"), findsNothing);
  });
}

Future<void> _chooseNavigation(
  WidgetTester tester,
  NavigationStyle style,
) async {
  final preview = find.byKey(ValueKey("settings-mode-${style.name}"));
  await tester.ensureVisible(preview);
  await tester.tap(preview);
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  AppearanceSettings settings = const AppearanceSettings(),
  GlobalKey? boundaryKey,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appearanceSettingsProvider.overrideWith(
          () => AppearanceSettingsController(initial: settings),
        ),
      ],
      child: RepaintBoundary(key: boundaryKey, child: const MonoNuiApp()),
    ),
  );
  await tester.pumpAndSettle();
}
