import '../../../../core/domain/entities/ticket.dart';
import '../../../../core/domain/value_objects/zentao_action.dart';
import '../../../../core/domain/value_objects/zentao_board_status.dart';
import '../../../../core/domain/value_objects/zentao_task_column.dart';
import 'list_zentao_task_actions.dart';

/// What dropping a task's card on a board column does: the action ZenTao
/// allows now that leads to that column, or null when none does, for the
/// column it is already in, or for a ticket that is not a task.
class PickZenTaoTaskDropAction {
  const PickZenTaoTaskDropAction();

  ZenTaoTaskAction? call(Ticket ticket, ZenTaoTaskColumn target) {
    if ((ticket.externalType ?? '').toLowerCase() != 'task') return null;
    if (zentaoTaskColumnFor(ticket) == target) return null;
    final leads = switch (target) {
      // ZenTao has no way back to "not started".
      ZenTaoTaskColumn.notStarted => const <ZenTaoTaskAction>[],
      ZenTaoTaskColumn.inProgress => const [
        ZenTaoTaskAction.start,
        ZenTaoTaskAction.restart,
        ZenTaoTaskAction.activate,
      ],
      ZenTaoTaskColumn.paused => const [ZenTaoTaskAction.pause],
      ZenTaoTaskColumn.doneVerify => const [ZenTaoTaskAction.finish],
      ZenTaoTaskColumn.closed => const [ZenTaoTaskAction.close],
      ZenTaoTaskColumn.canceled => const [ZenTaoTaskAction.cancel],
    };
    final can = const ListZenTaoTaskActions()(ticket).actions;
    return leads.where(can.contains).firstOrNull;
  }
}
