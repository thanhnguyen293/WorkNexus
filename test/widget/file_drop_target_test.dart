import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/core/theme/app_palette.dart';
import 'package:work_nexus/core/theme/app_theme.dart';
import 'package:work_nexus/core/util/dropped_files.dart';
import 'package:work_nexus/core/widgets/file_drop_target.dart';

/// Plays what the desktop_drop plugin sends from the OS.
Future<void> _fromOs(WidgetTester tester, String method, Object args) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'desktop_drop',
      const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
      (_) {},
    );

void main() {
  testWidgets('outlines while files hover and hands over what is dropped', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('drop_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}notes.txt')
      ..writeAsStringSync('hello');
    List<DroppedFile>? dropped;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          variant: AppThemeVariant.light,
          surface: SurfaceStyle.outline,
          density: AppDensity.comfortable,
        ),
        home: Scaffold(
          body: FileDropTarget(
            hint: 'Drop files to send',
            onDrop: (files) async => dropped = files,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    double overlay() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;
    expect(overlay(), 0);

    final center = tester.getCenter(find.byType(FileDropTarget));
    await _fromOs(tester, 'entered', [center.dx, center.dy]);
    await tester.pump();
    expect(overlay(), 1);
    expect(find.text('Drop files to send'), findsOneWidget);

    await tester.runAsync(() async {
      await _fromOs(tester, 'performOperation', [file.path]);
      // Reading the file happens off the test clock.
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(overlay(), 0);
    expect(dropped?.single.name, 'notes.txt');
    expect(String.fromCharCodes(dropped!.single.bytes), 'hello');
  });

  testWidgets('a hidden section (tickers off) under the shown one takes no '
      'drop', (tester) async {
    final dir = Directory.systemTemp.createTempSync('drop_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}${Platform.pathSeparator}shot.png')
      ..writeAsBytesSync([1, 2, 3]);
    final shown = <String>[];
    final hidden = <String>[];

    // As the shell's viewport: an IndexedStack keeps the hidden section laid
    // out right under the shown one, with its tickers off.
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          variant: AppThemeVariant.light,
          surface: SurfaceStyle.outline,
          density: AppDensity.comfortable,
        ),
        home: Scaffold(
          body: IndexedStack(
            index: 1,
            children: [
              TickerMode(
                enabled: false,
                child: FileDropTarget(
                  hint: 'chat',
                  onDrop: (f) async => hidden.addAll(f.map((e) => e.name)),
                  child: const SizedBox.expand(),
                ),
              ),
              FileDropTarget(
                hint: 'ticket',
                onDrop: (f) async => shown.addAll(f.map((e) => e.name)),
                child: const SizedBox.expand(),
              ),
            ],
          ),
        ),
      ),
    );

    final center = tester.getCenter(find.byType(IndexedStack));
    await _fromOs(tester, 'entered', [center.dx, center.dy]);
    await tester.runAsync(() async {
      await _fromOs(tester, 'performOperation', [file.path]);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(shown, ['shot.png']);
    expect(hidden, isEmpty);
  });

  testWidgets('in a group, every target shows its hint while files hover '
      'over one; only that one is highlighted', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          variant: AppThemeVariant.light,
          surface: SurfaceStyle.outline,
          density: AppDensity.comfortable,
        ),
        home: Scaffold(
          body: FileDropZones(
            child: Column(
              children: [
                Expanded(
                  child: FileDropTarget(
                    hint: 'send now',
                    onDrop: (_) async {},
                    child: const SizedBox.expand(),
                  ),
                ),
                Expanded(
                  child: FileDropTarget(
                    hint: 'attach',
                    onDrop: (_) async {},
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    List<double> overlays() => [
      for (final o in tester.widgetList<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      ))
        o.opacity,
    ];
    expect(overlays(), [0, 0]);

    final top = tester.getCenter(find.byType(FileDropTarget).first);
    await _fromOs(tester, 'entered', [top.dx, top.dy]);
    await tester.pump();
    expect(overlays(), [1, 1]);
    expect(find.text('send now'), findsOneWidget);
    expect(find.text('attach'), findsOneWidget);

    await _fromOs(tester, 'exited', [top.dx, top.dy]);
    await tester.pump();
    expect(overlays(), [0, 0]);
  });

  group('a target covered by something', () {
    late File file;
    final under = <String>[];
    final over = <String>[];

    setUp(() {
      final dir = Directory.systemTemp.createTempSync('drop_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      file = File('${dir.path}${Platform.pathSeparator}shot.png')
        ..writeAsBytesSync([1, 2, 3]);
      under.clear();
      over.clear();
    });

    FileDropTarget target(String hint, List<String> got) => FileDropTarget(
      hint: hint,
      onDrop: (f) async => got.addAll(f.map((e) => e.name)),
      child: const SizedBox.expand(),
    );

    Future<void> pump(WidgetTester tester, List<Widget> layers) {
      // Windows sends physical pixels, the others logical ones; at a ratio
      // of 1 the points below are the same on all.
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      return tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(
            variant: AppThemeVariant.light,
            surface: SurfaceStyle.outline,
            density: AppDensity.comfortable,
          ),
          home: Scaffold(
            body: Stack(fit: StackFit.expand, children: layers),
          ),
        ),
      );
    }

    double hint(WidgetTester tester, String text) => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text(text, skipOffstage: false),
            matching: find.byType(AnimatedOpacity, skipOffstage: false),
          ),
        )
        .opacity;

    Future<void> drop(WidgetTester tester) async {
      await tester.runAsync(() async {
        await _fromOs(tester, 'performOperation', [file.path]);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
    }

    // As a ticket opened over the chat: a dimmed area, then the panel with
    // its comment box on the right half (400 of 800 wide).
    List<Widget> ticketOverChat() => [
      target('chat', under),
      const Positioned(
        left: 200,
        right: 0,
        top: 0,
        bottom: 0,
        child: ColoredBox(color: Color(0x80000000)),
      ),
      Positioned(
        left: 400,
        right: 0,
        top: 0,
        bottom: 0,
        child: target('comment', over),
      ),
    ];

    testWidgets('leaves the drop to the target in front', (tester) async {
      await pump(tester, ticketOverChat());
      await _fromOs(tester, 'entered', [600.0, 300.0]);
      await tester.pump();
      expect(hint(tester, 'comment'), 1);
      expect(hint(tester, 'chat'), 0);
      await drop(tester);
      expect(over, ['shot.png']);
      expect(under, isEmpty);
    });

    testWidgets('takes nothing dropped on what covers it', (tester) async {
      await pump(tester, ticketOverChat());
      await _fromOs(tester, 'entered', [300.0, 300.0]);
      await drop(tester);
      expect(over, isEmpty);
      expect(under, isEmpty);
    });

    testWidgets('follows files moved between its open and covered parts', (
      tester,
    ) async {
      await pump(tester, ticketOverChat());
      await _fromOs(tester, 'entered', [300.0, 300.0]);
      await tester.pump();
      expect(hint(tester, 'chat'), 0);
      await _fromOs(tester, 'updated', [100.0, 300.0]);
      await tester.pump();
      expect(hint(tester, 'chat'), 1);
      await _fromOs(tester, 'updated', [300.0, 300.0]);
      await tester.pump();
      expect(hint(tester, 'chat'), 0);
      await _fromOs(tester, 'updated', [100.0, 300.0]);
      await drop(tester);
      expect(under, ['shot.png']);
    });

    testWidgets('an offstage one takes nothing', (tester) async {
      // As another place's ticket, kept built while the chat is shown.
      await pump(tester, [
        target('chat', under),
        Offstage(child: target('comment', over)),
      ]);
      await _fromOs(tester, 'entered', [600.0, 300.0]);
      await drop(tester);
      expect(under, ['shot.png']);
      expect(over, isEmpty);
    });
  });
}
