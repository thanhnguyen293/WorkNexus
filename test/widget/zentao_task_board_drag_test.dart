import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:work_nexus/core/di/providers.dart';
import 'package:work_nexus/core/domain/adapters/provider_adapter.dart';
import 'package:work_nexus/core/domain/adapters/zentao_workflow_service.dart';
import 'package:work_nexus/core/domain/entities/ticket.dart';
import 'package:work_nexus/core/domain/value_objects/priority.dart';
import 'package:work_nexus/core/domain/value_objects/provider_type.dart';
import 'package:work_nexus/core/domain/value_objects/translation_state.dart';
import 'package:work_nexus/core/domain/value_objects/unified_status.dart';
import 'package:work_nexus/core/domain/value_objects/zentao_action.dart';
import 'package:work_nexus/core/domain/value_objects/zentao_task_action_input.dart';
import 'package:work_nexus/core/domain/value_objects/zentao_task_column.dart';
import 'package:work_nexus/core/error/result.dart';
import 'package:work_nexus/core/navigation/navigation_providers.dart';
import 'package:work_nexus/core/settings/app_settings.dart';
import 'package:work_nexus/core/theme/app_palette.dart';
import 'package:work_nexus/core/theme/app_theme.dart';
import 'package:work_nexus/core/widgets/app_button.dart';
import 'package:work_nexus/features/translation/presentation/translation_providers.dart';
import 'package:work_nexus/l10n/app_localizations.dart';
import 'package:work_nexus/shared/board/domain/entities/paged_view_state.dart';
import 'package:work_nexus/shared/detail/presentation/widgets/action_dialog_scaffold.dart';
import 'package:work_nexus/tools/zentao/domain/usecases/build_zentao_task_board.dart';
import 'package:work_nexus/tools/zentao/presentation/detail/zentao_task_action_dialog.dart';
import 'package:work_nexus/tools/zentao/presentation/providers/zentao_task_streams.dart';
import 'package:work_nexus/tools/zentao/presentation/widgets/zentao_task_column_card.dart';

class _MockWorkflow extends Mock implements ZenTaoWorkflowService {}

const _task = Ticket(
  id: 'acc1:task:1',
  accountId: 'acc1',
  projectId: 'p1',
  providerType: ProviderType.zentao,
  externalKey: '1',
  externalType: 'Task',
  title: 'Scan QR',
  body: '',
  priority: Priority.low,
  status: UnifiedStatus.inprogress,
  providerStatus: 'doing',
  sourceHash: 'h',
);

/// Dragging a task's card between columns asks what ZenTao's form for that
/// step does; a column no action leads to takes nothing.
void main() {
  late _MockWorkflow workflow;

  setUpAll(() {
    registerFallbackValue(_task);
    registerFallbackValue(ZenTaoTaskAction.start);
    registerFallbackValue(const ZenTaoTaskActionInput());
  });

  setUp(() {
    workflow = _MockWorkflow();
    when(
      () => workflow.runTaskAction(any(), any(), any()),
    ).thenAnswer((_) async => const Ok(null));
  });

  Future<void> pump(
    WidgetTester tester,
    ZenTaoTaskColumn target, {
    bool folded = false,
  }) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialAppSettingsProvider.overrideWithValue(const AppSettings()),
          ticketsProvider.overrideWith((ref) => Stream.value(const [_task])),
          lookupsProvider.overrideWithValue((
            accounts: const {},
            workspaces: const {},
            projects: const {},
          )),
          translationStatusProvider(
            _task.id,
          ).overrideWithValue((state: TranslationState.none, record: null)),
          zenTaoWorkflowServiceProvider.overrideWithValue(workflow),
          providerUsersProvider.overrideWith(
            (ref, id) async => const <ProviderUser>[],
          ),
          for (final column in ZenTaoTaskColumn.values)
            zentaoTaskColumnStreamProvider(
              column,
            ).overrideWithValue(const PagedViewState(page: 1, hasMore: false)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: buildAppTheme(
            variant: AppThemeVariant.light,
            surface: SurfaceStyle.outline,
            density: AppDensity.comfortable,
          ),
          localizationsDelegates: const [
            ...AppL10n.localizationsDelegates,
            FlutterQuillLocalizations.delegate,
          ],
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZenTaoTaskColumnCard(
                  column: const ZenTaoTaskBoardColumn(
                    column: ZenTaoTaskColumn.inProgress,
                    tickets: [_task],
                  ),
                  width: 280,
                  folded: false,
                  onFold: () {},
                ),
                ZenTaoTaskColumnCard(
                  key: const Key('target'),
                  column: ZenTaoTaskBoardColumn(
                    column: target,
                    tickets: const [],
                  ),
                  width: 280,
                  folded: folded,
                  onFold: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dragToTarget(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Scan QR')),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveTo(tester.getCenter(find.byKey(const Key('target'))));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  ZenTaoTaskActionDialog dialog(WidgetTester tester) =>
      tester.widget(find.byType(ZenTaoTaskActionDialog));

  testWidgets('dropped on Paused, it asks, then pauses the task', (
    tester,
  ) async {
    await pump(tester, ZenTaoTaskColumn.paused);
    await dragToTarget(tester);

    expect(dialog(tester).action, ZenTaoTaskAction.pause);
    // Nothing is sent until the form is.
    verifyNever(() => workflow.runTaskAction(any(), any(), any()));

    await tester.tap(find.widgetWithText(AppButton, 'Pause'));
    await tester.pumpAndSettle();
    verify(
      () => workflow.runTaskAction(_task, ZenTaoTaskAction.pause, any()),
    ).called(1);
    expect(find.byType(ZenTaoTaskActionDialog), findsNothing);
  });

  testWidgets('a folded column takes the drop too', (tester) async {
    await pump(tester, ZenTaoTaskColumn.doneVerify, folded: true);
    await dragToTarget(tester);
    expect(dialog(tester).action, ZenTaoTaskAction.finish);
  });

  testWidgets('a column no action leads to takes nothing', (tester) async {
    await pump(tester, ZenTaoTaskColumn.closed);
    await dragToTarget(tester);
    expect(find.byType(ZenTaoTaskActionDialog), findsNothing);
    verifyNever(() => workflow.runTaskAction(any(), any(), any()));
  });

  testWidgets('a plain click still opens the task', (tester) async {
    await pump(tester, ZenTaoTaskColumn.paused);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('target'))),
    );
    await tester.tap(find.text('Scan QR'));
    await tester.pumpAndSettle();
    expect(container.read(openTicketIdProvider), _task.id);
  });
}
