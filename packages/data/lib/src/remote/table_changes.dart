import 'dart:async';

import 'package:gn_data/src/remote/backend.dart';
import 'package:supabase/supabase.dart';

/// Rows of [table] whose [column] has the watched value.
typedef WatchedTable = ({String table, String column});

extension RowsFlowing on RealtimeChannel {
  /// Calls [ready] when the server really passes on table changes. That is a
  /// moment after it says the channel is subscribed, and a change in between
  /// never arrives, so whoever listens reads again now.
  RealtimeChannel onRowsFlowing(void Function() ready) =>
      onSystemEvents((payload) {
        if (payload case {'status': 'ok'}) ready();
      });
}

extension WatchTables on Backend {
  /// Says when rows for [value] in [tables] may have changed: on every
  /// connection, because something may have been missed before it, and after
  /// each change. It says nothing about what changed, so the listener reads
  /// again and can't end up with half an update.
  Stream<void> changesOf(List<WatchedTable> tables, String value) {
    late final StreamController<void> changes;
    late final RealtimeChannel channel;
    void tell() {
      if (!changes.isClosed) changes.add(null);
    }

    changes = StreamController(
      onListen: () {
        channel = client.channel('${tables.first.table}:$value');
        for (final (:table, :column) in tables) {
          channel.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: column,
              value: value,
            ),
            callback: (_) => tell(),
          );
        }
        channel.onRowsFlowing(tell).subscribe((status, _) {
          if (status == RealtimeSubscribeStatus.subscribed) tell();
        });
      },
      onCancel: () async {
        await client.removeChannel(channel);
        unawaited(changes.close());
      },
    );
    return changes.stream;
  }

  /// The same for the signed-in player. Nothing when nobody is signed in.
  Stream<void> myChanges(List<WatchedTable> tables) =>
      switch (client.auth.currentUser?.id) {
        null => const Stream.empty(),
        final id => changesOf(tables, id),
      };
}
