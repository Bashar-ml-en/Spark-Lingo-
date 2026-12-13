// Spec 6: one Supabase table per synced entity, with row-level security so a
// learner reads and writes only their own rows. There is no database in the
// test run, so this reads the migration's SQL and checks its guarantees.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spark_lingo/engine/model/interface_languages.dart';

const unionTables = ['review_logs', 'enrolments', 'can_do_results', 'drill_results', 'target_changes'];
const allTables = [...unionTables, 'settings'];

String sql() {
  final files = Directory('supabase/migrations').listSync().whereType<File>().where((f) => f.path.endsWith('.sql'));
  return files.map((f) => f.readAsStringSync()).join('\n');
}

/// The SQL without comments, lower-cased, whitespace collapsed.
String plain() => sql()
    .split('\n')
    .map((l) => l.contains('--') ? l.substring(0, l.indexOf('--')) : l)
    .join(' ')
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), ' ');

void main() {
  final s = plain();

  test('every synced entity of spec 7 has its table', () {
    for (final t in allTables) {
      expect(s, contains('create table public.$t ('), reason: t);
    }
  });

  test('every table has row-level security on', () {
    for (final t in allTables) {
      expect(s, contains('alter table public.$t enable row level security'), reason: t);
    }
  });

  test('every row belongs to a learner and goes with their account', () {
    for (final t in allTables) {
      final body = RegExp('create table public\\.$t \\((.*?)\\);').firstMatch(s)!.group(1)!;
      expect(body, contains('references auth.users (id) on delete cascade'), reason: t);
      expect(body, contains('user_id uuid'), reason: t);
    }
  });

  test('policies match only a real (not anonymous) account\'s own rows (owner, 2026-12-13)', () {
    // Anonymous sign-ins use the authenticated role too, so the JWT flag is checked.
    const own =
        "(select auth.uid()) = user_id and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)";
    final allowed = {
      'select': 'for select to authenticated using ($own)',
      'insert': 'for insert to authenticated with check ($own)',
      'update': 'for update to authenticated using ($own) with check ($own)',
    };
    final policies = RegExp(r'create policy (\w+) on public\.(\w+) (.*?);').allMatches(s).toList();
    expect(policies, hasLength(13), reason: 'select + insert on six tables, update on settings');
    for (final p in policies) {
      final body = p.group(3)!.trim().replaceAll('( ', '(').replaceAll(' )', ')');
      final kind = RegExp(r'^for (\w+)').firstMatch(body)![1];
      expect(body, allowed[kind], reason: p.group(1));
    }
  });

  test('union tables are append-only: read and insert own rows, never update or delete', () {
    for (final t in unionTables) {
      final kinds = RegExp('create policy \\w+ on public\\.$t for (\\w+)').allMatches(s).map((m) => m[1]).toSet();
      expect(kinds, {'select', 'insert'}, reason: t);
    }
    expect(s, contains('revoke update, delete, truncate on public.review_logs, public.enrolments'));
  });

  test('settings: read, insert and update own row, last write wins on the server too', () {
    final kinds = RegExp(r'create policy \w+ on public\.settings for (\w+)').allMatches(s).map((m) => m[1]).toSet();
    expect(kinds, {'select', 'insert', 'update'});
    expect(s, contains('before insert or update on public.settings'));
    expect(s, contains("if tg_op = 'update' and new.updated_at <= old.updated_at then"));
    expect(
      s,
      contains("if new.updated_at > now() + interval '1 day' then"),
      reason: 'a wrong clock must not lock settings',
    );
    expect(
      s,
      contains('revoke execute on function public.settings_last_write_wins() from public, anon, authenticated'),
    );
  });

  test('nothing is open to anonymous users', () {
    expect(s, contains('from anon'));
    expect(s, isNot(contains('to anon')));
    expect(s, isNot(contains('to public')));
  });

  test('the server enforces the same rules as the app: never Easy, targets 3–7, tasks 3–5, limit 5–20', () {
    expect(s, contains("grade in ('again', 'hard', 'good')"));
    expect(s, contains('weekly_target between 3 and 7'));
    expect(s, contains('task_total between 3 and 5'));
    expect(s, contains('daily_new_limit between 5 and 20'));
    expect(s, contains('utc_offset_minutes between -840 and 840'));
    // The same 11 interface languages as the app.
    final codes = RegExp(r"interface_language in \(([^)]*)\)").firstMatch(s)!.group(1)!;
    expect(RegExp(r"'(\w+)'").allMatches(codes).map((m) => m[1]).toList(), interfaceLanguages);
  });

  test('functions pin their search path', () {
    for (final f in RegExp(r'create function (.*?)\$\$').allMatches(s)) {
      expect(f[1], contains("set search_path = ''"));
    }
  });

  test('account deletion removes every learner table (spec 6)', () {
    final fn = File('supabase/functions/delete-account/index.ts').readAsStringSync();
    final list = RegExp(r'const LEARNER_TABLES = \[(.*?)\]', dotAll: true).firstMatch(fn)!.group(1)!;
    final listed = RegExp(r'"(\w+)"').allMatches(list).map((m) => m[1]).toSet();
    final created = RegExp(r'create table public\.(\w+)').allMatches(s).map((m) => m[1]).toSet();
    expect(listed, created);
    expect(fn, contains('.from(table).delete().eq("user_id", user.id)'));
  });

  test('every union table has a server-assigned pull cursor, indexed per learner', () {
    for (final t in unionTables) {
      final body = RegExp('create table public\\.$t \\((.*?)\\);').firstMatch(s)!.group(1)!;
      expect(body, contains('sync_seq bigint generated always as identity'), reason: t);
      expect(s, contains('on public.$t (user_id, sync_seq)'), reason: t);
    }
  });

  test('review logs keep the engine\'s invariants on the server', () {
    expect(s, contains('check (not (first_try_correct and retried))'));
    expect(s, contains("check ((format = 'multiplechoice' or skipped) = (grade is null))"));
    expect(s, contains("check (not skipped or (format = 'speaking'"));
  });
}
