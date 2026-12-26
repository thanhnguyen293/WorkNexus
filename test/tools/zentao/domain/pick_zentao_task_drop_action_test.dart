import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/core/domain/entities/provider_entity.dart';
import 'package:work_nexus/core/domain/entities/ticket.dart';
import 'package:work_nexus/core/domain/value_objects/priority.dart';
import 'package:work_nexus/core/domain/value_objects/provider_type.dart';
import 'package:work_nexus/core/domain/value_objects/unified_status.dart';
import 'package:work_nexus/core/domain/value_objects/zentao_action.dart';
import 'package:work_nexus/core/domain/value_objects/zentao_task_column.dart';
import 'package:work_nexus/tools/zentao/domain/usecases/pick_zentao_task_drop_action.dart';

Ticket _ticket(
  String status, {
  String type = 'Task',
  TicketProviderEntity? entity,
}) => Ticket(
  id: 'acc:1',
  accountId: 'acc',
  projectId: 'acc:p',
  providerType: ProviderType.zentao,
  externalKey: '1',
  externalType: type,
  title: 't',
  body: '',
  priority: Priority.medium,
  status: UnifiedStatus.todo,
  providerStatus: status,
  sourceHash: '',
  providerEntity: entity,
);

void main() {
  const pick = PickZenTaoTaskDropAction();

  /// Every column that takes [ticket], and what dropping it there does.
  Map<ZenTaoTaskColumn, ZenTaoTaskAction> drops(Ticket ticket) => {
    for (final column in ZenTaoTaskColumn.values) column: ?pick(ticket, column),
  };

  test('a waiting task starts, finishes or is canceled', () {
    expect(drops(_ticket('wait')), {
      ZenTaoTaskColumn.inProgress: ZenTaoTaskAction.start,
      ZenTaoTaskColumn.doneVerify: ZenTaoTaskAction.finish,
      ZenTaoTaskColumn.canceled: ZenTaoTaskAction.cancel,
    });
  });

  test('a task in progress pauses, finishes or is canceled', () {
    expect(drops(_ticket('doing')), {
      ZenTaoTaskColumn.paused: ZenTaoTaskAction.pause,
      ZenTaoTaskColumn.doneVerify: ZenTaoTaskAction.finish,
      ZenTaoTaskColumn.canceled: ZenTaoTaskAction.cancel,
    });
  });

  test('a paused task continues, finishes or is canceled', () {
    expect(drops(_ticket('pause')), {
      ZenTaoTaskColumn.inProgress: ZenTaoTaskAction.restart,
      ZenTaoTaskColumn.doneVerify: ZenTaoTaskAction.finish,
      ZenTaoTaskColumn.canceled: ZenTaoTaskAction.cancel,
    });
  });

  test('an ended task reopens, and closes unless it is closed', () {
    for (final status in ['done', 'cancel']) {
      expect(drops(_ticket(status)), {
        ZenTaoTaskColumn.inProgress: ZenTaoTaskAction.activate,
        ZenTaoTaskColumn.closed: ZenTaoTaskAction.close,
      });
    }
    expect(drops(_ticket('closed')), {
      ZenTaoTaskColumn.inProgress: ZenTaoTaskAction.activate,
    });
  });

  test("a parent task's status follows its subtasks", () {
    expect(
      drops(_ticket('wait', entity: const ZenTaoTaskEntity(isParent: true))),
      {ZenTaoTaskColumn.canceled: ZenTaoTaskAction.cancel},
    );
  });

  test('a bug goes nowhere on the task board', () {
    expect(drops(_ticket('active', type: 'Bug')), isEmpty);
  });
}
