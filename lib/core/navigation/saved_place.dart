import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/app_settings.dart';
import 'app_nav_state.dart';

/// Where the user was when the app closed, so the next launch opens there.
/// What only makes sense while the app runs (the bug / task editor, the
/// notifications panel, the list a ticket was opened from) is left out.
@immutable
class SavedPlace {
  const SavedPlace({
    required this.nav,
    this.workspaceId,
    this.chatAccountId,
    this.chatGid,
  });

  /// The key in [AppSettings.viewModes], where other places of the app are
  /// kept too: it lasts across restarts without a settings column of its own.
  static const settingsKey = 'app.place';

  final AppNavState nav;

  /// The workspace the user joined; null for the first one.
  final String? workspaceId;

  /// The account the chat shows, and its open chat.
  final String? chatAccountId;
  final String? chatGid;

  String encode() {
    final (rail, accountId) = switch (nav.rail) {
      WorkspaceTarget() => ('workspace', null),
      ChatTarget() => ('chat', null),
      SettingsTarget() => ('settings', null),
      AccountTarget(:final accountId) => ('account', accountId),
    };
    return jsonEncode({
      'rail': rail,
      'accountId': ?accountId,
      'workspaceSection': nav.workspaceSection.name,
      'settingsSection': nav.settingsSection.name,
      'userSelectedWorkspace': nav.userSelectedWorkspace,
      'miniAppId': ?nav.miniAppId,
      // Of the place on screen only: a ticket set aside elsewhere days ago
      // is no longer where the user was.
      if (nav.ticketHistory.isNotEmpty) 'tickets': nav.ticketHistory,
      'locations': {
        for (final MapEntry(:key, :value) in nav.locations.entries)
          key: {
            'section': value.section.value,
            'scopeId': ?value.scopeId,
            'quickScope': value.quickScope.name,
            'recentScopeIds': value.recentScopeIds,
            'viewModes': {
              for (final e in value.viewModes.entries)
                e.key.value: e.value.value,
            },
          },
      },
      'workspaceId': ?workspaceId,
      'chatAccountId': ?chatAccountId,
      'chatGid': ?chatGid,
    });
  }

  /// Null when nothing was kept, or what was kept no longer reads as a place
  /// (written by another version): the app then opens as on a first launch.
  static SavedPlace? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map<String, dynamic>) return null;
    final rail = switch (json) {
      {'rail': 'workspace'} => const RailTarget.workspace(),
      {'rail': 'chat'} => const RailTarget.chat(),
      {'rail': 'settings'} => const RailTarget.settings(),
      {'rail': 'account', 'accountId': final String id} => RailTarget.account(
        id,
      ),
      _ => null,
    };
    if (rail == null) return null;
    final nav = AppNavState(
      rail: rail,
      workspaceSection: _named(
        WorkspaceSection.values,
        json['workspaceSection'],
        WorkspaceSection.overview,
      ),
      settingsSection: _named(
        SettingsSection.values,
        json['settingsSection'],
        SettingsSection.general,
      ),
      userSelectedWorkspace: json['userSelectedWorkspace'] == true,
      miniAppId: _string(json['miniAppId']),
      locations: {
        if (json['locations'] case final Map<String, dynamic> all)
          for (final MapEntry(:key, :value) in all.entries)
            key: ?_location(value),
      },
    );
    final tickets = _strings(json['tickets']);
    return SavedPlace(
      nav: tickets.isEmpty
          ? nav
          : nav.copyWith(ticketHistories: {nav.detailPlace: tickets}),
      workspaceId: _string(json['workspaceId']),
      chatAccountId: _string(json['chatAccountId']),
      chatGid: _string(json['chatGid']),
    );
  }

  static ToolLocation? _location(Object? json) => switch (json) {
    {'section': final String section} => ToolLocation(
      section: SectionId(section),
      scopeId: _string(json['scopeId']),
      quickScope: _named(QuickScope.values, json['quickScope'], QuickScope.all),
      recentScopeIds: _strings(json['recentScopeIds']),
      viewModes: {
        if (json['viewModes'] case final Map<String, dynamic> modes)
          for (final MapEntry(:key, :value) in modes.entries)
            if (value is String) SectionId(key): ViewModeId(value),
      },
    ),
    _ => null,
  };

  static String? _string(Object? value) => value is String ? value : null;

  static List<String> _strings(Object? value) => [
    if (value is List)
      for (final e in value)
        if (e is String) e,
  ];

  static T _named<T extends Enum>(List<T> values, Object? name, T fallback) =>
      values.where((v) => v.name == name).firstOrNull ?? fallback;
}

/// The place the app was closed on, as it was at launch; null on a first
/// launch. Read once, as what starts from it moves on by itself.
final savedPlaceProvider = Provider<SavedPlace?>(
  (ref) => SavedPlace.decode(
    ref.read(initialAppSettingsProvider).viewModes[SavedPlace.settingsKey],
  ),
);
