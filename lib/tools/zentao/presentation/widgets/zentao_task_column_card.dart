import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/provider_entity.dart';
import '../../../../core/domain/entities/ticket.dart';
import '../../../../core/domain/value_objects/zentao_task_column.dart';
import '../../../../core/navigation/ticket_sequence.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/board/presentation/widgets/board_column_frame.dart';
import '../../../../shared/board/presentation/widgets/board_folded_column.dart';
import '../../../../shared/board/presentation/widgets/paged_column_footer.dart';
import '../../../../shared/board/presentation/widgets/ticket_card_drag_feedback.dart';
import '../../domain/usecases/build_zentao_task_board.dart';
import '../../domain/usecases/pick_zentao_task_drop_action.dart';
import '../detail/zentao_action_items.dart';
import '../detail/zentao_task_action_dialog.dart';
import '../providers/zentao_task_streams.dart';
import 'zentao_board_card.dart';
import 'zentao_task_column_parts.dart';

/// One draggable status column on the ZenTao task board; its end loads the
/// next page of the column's status view while the view has more.
///
/// Dropping a card here opens ZenTao's form for the action that leads to this
/// column (start, pause, finish…), so the card moves only once that is sent.
class ZenTaoTaskColumnCard extends ConsumerStatefulWidget {
  const ZenTaoTaskColumnCard({
    super.key,
    required this.column,
    required this.width,
    required this.folded,
    required this.onFold,
  });

  final ZenTaoTaskBoardColumn column;
  final double width;

  /// Shown as a strip, which still takes a dropped card.
  final bool folded;
  final VoidCallback onFold;

  @override
  ConsumerState<ZenTaoTaskColumnCard> createState() =>
      _ZenTaoTaskColumnCardState();
}

class _ZenTaoTaskColumnCardState extends ConsumerState<ZenTaoTaskColumnCard> {
  static const _dropAction = PickZenTaoTaskDropAction();

  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final col = widget.column;
    // "+" only for what the server said; the footer also while the view can
    // still load (its first page, by itself) or shows a failure to retry.
    final (:more, :footer) = ref.watch(
      zentaoTaskColumnStreamProvider(col.column).select(
        (s) => (more: s.showsMore, footer: s.hasMore || s.failure != null),
      ),
    );
    final (label, color) = taskColumnVisual(context, col.column);
    final badge = PagedColumnCount(col.count, more: more, plain: true);
    final dot = BoardColumnDot(color, size: context.sizes.boardColumnDot);
    // A parent's hours are its subtasks', which are on the board too.
    final left = col.tickets.fold<double>(
      0,
      (sum, t) => switch (t.providerEntity) {
        ZenTaoTaskEntity(:final left?, isParent: false) => sum + left,
        _ => sum,
      },
    );
    return DragTarget<Ticket>(
      onWillAcceptWithDetails: (details) {
        final accepted = _dropAction(details.data, col.column) != null;
        if (accepted) setState(() => _over = true);
        return accepted;
      },
      onLeave: (_) => setState(() => _over = false),
      onAcceptWithDetails: (details) {
        setState(() => _over = false);
        _handleDrop(details.data);
      },
      builder: (context, _, _) => widget.folded
          ? BoardFoldedColumn(
              flat: true,
              highlighted: _over,
              dot: dot,
              label: label,
              badge: badge,
              onOpen: widget.onFold,
            )
          : TicketSequence(
              ids: [for (final t in col.tickets) t.id],
              child: BoardColumnFrame(
                flat: true,
                width: widget.width,
                onFold: widget.onFold,
                highlighted: _over,
                dot: dot,
                label: label,
                badge: badge,
                side: switch (col.column) {
                  ZenTaoTaskColumn.notStarted ||
                  ZenTaoTaskColumn.inProgress ||
                  ZenTaoTaskColumn.paused when left > 0 => l.taskHoursLeft(
                    '${_hours(left)}${more ? '+' : ''}',
                  ),
                  ZenTaoTaskColumn.doneVerify => l.boardSideToVerify,
                  _ => '',
                },
                itemCount: col.tickets.length + (footer ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == col.tickets.length) {
                    return ZenTaoTaskColumnFooter(
                      column: col.column,
                      visible: col.tickets.length,
                    );
                  }
                  final ticket = col.tickets[i];
                  return Draggable<Ticket>(
                    key: ValueKey(ticket.id),
                    data: ticket,
                    feedback: TicketCardDragFeedback(
                      child: ZenTaoBoardCard(ticket),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.35,
                      child: ZenTaoBoardCard(ticket),
                    ),
                    child: ZenTaoBoardCard(ticket),
                  );
                },
              ),
            ),
    );
  }

  void _handleDrop(Ticket ticket) {
    final action = _dropAction(ticket, widget.column.column);
    if (action == null) return;
    openZenTaoDialog(
      context,
      ZenTaoTaskActionDialog(ticket: ticket, action: action),
    );
  }

  static String _hours(double h) =>
      h == h.roundToDouble() ? '${h.round()}' : '${(h * 10).round() / 10}';
}
