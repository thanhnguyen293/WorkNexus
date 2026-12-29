import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/app/shell/place_keeper.dart';
import 'package:work_nexus/core/di/providers.dart';
import 'package:work_nexus/core/domain/entities/account.dart';
import 'package:work_nexus/core/domain/value_objects/provider_type.dart';
import 'package:work_nexus/core/navigation/navigation_providers.dart';
import 'package:work_nexus/core/navigation/rail_account_memory.dart';
import 'package:work_nexus/core/navigation/saved_place.dart';
import 'package:work_nexus/core/settings/app_settings.dart';
import 'package:work_nexus/features/chat/presentation/providers/chat_providers.dart';
import 'package:work_nexus/tools/zentao/presentation/providers/zentao_doc_providers.dart';

const _accounts = [
  Account(
    id: 'zt1',
    workspaceId: 'w1',
    providerType: ProviderType.zentao,
    handle: 'a',
  ),
  Account(
    id: 'zt2',
    workspaceId: 'w1',
    providerType: ProviderType.zentao,
    handle: 'b',
  ),
];

void main() {
  var settings = const AppSettings();
  setUp(() => settings = const AppSettings());

  /// The app started on the [settings] kept so far.
  Future<ProviderContainer> launch() async {
    final c = ProviderContainer(
      overrides: [
        initialAppSettingsProvider.overrideWithValue(settings),
        settingsPersistProvider.overrideWithValue((s) => settings = s),
        accountsProvider.overrideWith((ref) => Stream.value(_accounts)),
        workspacesProvider.overrideWith((ref) => Stream.value(const [])),
      ],
    );
    addTearDown(c.dispose);
    c
      ..listen(placeKeeperProvider, (_, _) {})
      ..listen(railAccountMemoryProvider, (_, _) {});
    await c.read(accountsProvider.future);
    await c.pump();
    return c;
  }

  test('a first launch opens as before', () async {
    final c = await launch();
    expect(c.read(savedPlaceProvider), isNull);
    expect(c.read(appNavProvider), const AppNavState());
  });

  test(
    'an account section comes back with its scope and open ticket',
    () async {
      final before = await launch();
      before.read(appNavProvider.notifier)
        ..selectAccount('zt2')
        ..selectSection(const SectionId('zentao.bugs'))
        ..selectScope('42')
        ..setQuickScope(QuickScope.assignedToMe)
        ..openTicket('t1')
        ..openTicket('t2')
        ..toggleNotifications();
      before.read(activeWorkspaceIdProvider.notifier).state = 'w1';
      await before.pump();
      before.dispose();

      final c = await launch();
      final nav = c.read(appNavProvider);
      expect(nav.rail, const RailTarget.account('zt2'));
      expect(nav.currentLocation?.section, const SectionId('zentao.bugs'));
      expect(nav.currentLocation?.scopeId, '42');
      expect(nav.currentLocation?.quickScope, QuickScope.assignedToMe);
      expect(nav.ticketHistory, ['t1', 't2']);
      expect(nav.notificationsOpen, isFalse);
      expect(c.read(activeWorkspaceIdProvider), 'w1');
      expect(c.read(railAccountMemoryProvider), {ProviderType.zentao: 'zt2'});
    },
  );

  test('the open chat comes back, of the account it is in', () async {
    final before = await launch();
    before.read(appNavProvider.notifier).selectChat();
    before.read(pickedChatAccountProvider.notifier).state = 'zt2';
    before.read(selectedChatGidProvider('zt2').notifier).state = 'g1';
    await before.pump();
    before.dispose();

    final c = await launch();
    expect(c.read(appNavProvider).rail, const RailTarget.chat());
    expect(c.read(selectedChatAccountIdProvider), 'zt2');
    expect(c.read(selectedChatGidProvider('zt2')), 'g1');
    expect(c.read(selectedChatGidProvider('zt1')), isNull);
  });

  test('starting does not write over the chat before accounts load', () async {
    settings = AppSettings(
      viewModes: {
        SavedPlace.settingsKey: const SavedPlace(
          nav: AppNavState(rail: RailTarget.chat()),
          chatAccountId: 'zt2',
          chatGid: 'g1',
        ).encode(),
      },
    );
    await launch();
    final kept = SavedPlace.decode(settings.viewModes[SavedPlace.settingsKey]);
    expect((kept?.chatAccountId, kept?.chatGid), ('zt2', 'g1'));
  });

  test('Settings and a mini app come back', () async {
    final before = await launch();
    before.read(appNavProvider.notifier)
      ..selectSettings(SettingsSection.translation)
      ..showMiniApp('m1');
    await before.pump();
    before.dispose();

    final nav = (await launch()).read(appNavProvider);
    expect(nav.rail, const RailTarget.settings());
    expect(nav.settingsSection, SettingsSection.translation);
    expect(nav.miniAppId, 'm1');
  });

  test('the document open in Docs comes back', () async {
    (await launch())
        .read(zentaoOpenDocProvider.notifier)
        .open('zt1', 'lib', 'doc');
    expect((await launch()).read(zentaoOpenDocProvider), {
      'zt1': (libId: 'lib', docId: 'doc'),
    });
  });

  test('what does not read as a place is left alone', () {
    for (final raw in [null, '', '{', '[]', '{}', '{"rail":"moon"}']) {
      expect(SavedPlace.decode(raw), isNull, reason: raw);
    }
    // Pages this version does not have fall back to the first.
    expect(
      SavedPlace.decode(
        '{"rail":"settings","settingsSection":"gone","locations":{"a":1}}',
      )?.nav,
      const AppNavState(rail: RailTarget.settings()),
    );
  });
}
