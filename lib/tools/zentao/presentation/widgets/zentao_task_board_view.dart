import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/zentao_board_providers.dart';
import 'zentao_board_lanes.dart';
import 'zentao_bulk_bar.dart';
import 'zentao_task_column_card.dart';

/// The ZenTao task Kanban board. Every column starts open (see
/// [ZenTaoBoardLanes]).
class ZenTaoTaskBoardView extends ConsumerWidget {
  const ZenTaoTaskBoardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(zentaoTaskBoardProvider);
    final columns = {for (final c in board.columns) 'task:${c.column.name}': c};

    return ZenTaoBoardBulkLayer(
      tickets: [for (final col in board.columns) ...col.tickets],
      bugs: false,
      child: ZenTaoBoardLanes(
        lanes: [for (final col in board.columns) 'task:${col.column.name}'],
        lane:
            (context, id, {required width, required folded, required onFold}) =>
                ZenTaoTaskColumnCard(
                  column: columns[id]!,
                  width: width,
                  folded: folded,
                  onFold: onFold,
                ),
      ),
    );
  }
}
