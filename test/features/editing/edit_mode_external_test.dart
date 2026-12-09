import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/features/editing/presentation/edit_mode_controller.dart';

import '../../support/pump_editing_app.dart';
import '../../support/unlock_edit_mode.dart';

/// Relógio que só anda quando o teste manda.
class _Clock {
  DateTime now = DateTime(2026, 12, 9, 10);

  void advance(Duration time) => now = now.add(time);
}

/// Passa [time] sem ninguém mexer no app e deixa a tela se redesenhar.
Future<void> _idle(WidgetTester tester, Duration time) async {
  await tester.pump(time);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  group('EditModeController.runExternal (ADR-064)', () {
    late _Clock clock;
    late EditModeController editMode;

    setUp(() {
      clock = _Clock();
      editMode = EditModeController(clock: () => clock.now);
      addTearDown(editMode.dispose);
    });

    test('fora da edição só roda a ação, sem suspender nada', () async {
      var suspendedInside = true;

      final result = await editMode.runExternal(() async {
        suspendedInside = editMode.isSuspended;
        return 7;
      });

      expect(result, 7);
      expect(suspendedInside, isFalse);
      expect(editMode.isEditing, isFalse);
    });

    test('enquanto a ação roda, o segundo plano não trava a edição', () async {
      editMode.enter();
      final gate = Completer<void>();

      final running = editMode.runExternal(() => gate.future);
      expect(editMode.isSuspended, isTrue);

      editMode.lockForBackground();
      editMode.lockForInactivity();
      expect(editMode.isEditing, isTrue);

      gate.complete();
      await running;

      expect(editMode.isSuspended, isFalse);
      expect(editMode.isEditing, isTrue);
    });

    test('sem a ação, o segundo plano trava como sempre', () {
      editMode
        ..enter()
        ..lockForBackground();

      expect(editMode.isEditing, isFalse);
      expect(editMode.lastLockWasIdle, isFalse);
    });

    test('o cadeado continua valendo durante a ação', () async {
      editMode.enter();
      final gate = Completer<void>();
      final running = editMode.runExternal(() => gate.future);

      editMode.lock();

      expect(editMode.isEditing, isFalse);
      gate.complete();
      await running;
      expect(editMode.isEditing, isFalse);
    });

    test('voltar em até 2 minutos mantém a edição', () async {
      editMode.enter();
      final gate = Completer<void>();
      final running = editMode.runExternal(() => gate.future);

      clock.advance(const Duration(minutes: 2));
      gate.complete();
      await running;

      expect(editMode.isEditing, isTrue);
    });

    test('voltar depois de mais de 2 minutos trava a edição', () async {
      editMode.enter();
      final gate = Completer<void>();
      final running = editMode.runExternal(() => gate.future);

      clock.advance(const Duration(minutes: 2, seconds: 1));
      gate.complete();
      await running;

      expect(editMode.isEditing, isFalse);
      // Travou por demora, não por falta de toques: sem o aviso de inatividade.
      expect(editMode.lastLockWasIdle, isFalse);
    });

    test('devolve o resultado mesmo quando a edição travou na volta', () async {
      editMode.enter();
      final running = editMode.runExternal(() async {
        clock.advance(const Duration(minutes: 5));
        return 'foto';
      });

      expect(await running, 'foto');
      expect(editMode.isEditing, isFalse);
    });

    test('se a ação falhar, a suspensão termina e o erro chega', () async {
      editMode.enter();

      await expectLater(
        editMode.runExternal<void>(() async => throw StateError('câmera')),
        throwsStateError,
      );

      expect(editMode.isSuspended, isFalse);
      expect(editMode.isEditing, isTrue);
    });

    test('ações em paralelo: só a última a terminar libera', () async {
      editMode.enter();
      final first = Completer<void>();
      final second = Completer<void>();
      final runningFirst = editMode.runExternal(() => first.future);
      final runningSecond = editMode.runExternal(() => second.future);

      first.complete();
      await runningFirst;
      expect(editMode.isSuspended, isTrue);

      second.complete();
      await runningSecond;
      expect(editMode.isSuspended, isFalse);
    });

    test('a volta conta como atividade (a contagem recomeça)', () async {
      editMode.enter();
      var pings = 0;
      editMode.activity.addListener(() => pings++);

      await editMode.runExternal(() async {});

      // Um ao começar (para a contagem) e um ao terminar (recomeça).
      expect(pings, 2);
    });
  });

  group('a contagem de inatividade com a câmera aberta', () {
    testWidgets('fica parada enquanto a ação roda e recomeça na volta', (
      tester,
    ) async {
      final app = await pumpEditingApp(
        tester,
        boards: {'Casa': const []},
        idleMinutes: 2,
      );
      await unlockEditMode(tester);
      final gate = Completer<void>();

      final running = app.editMode.runExternal(() => gate.future);
      await tester.pump();
      await _idle(tester, const Duration(minutes: 30));
      expect(app.editMode.isEditing, isTrue);

      gate.complete();
      await running;
      await tester.pump();

      await _idle(tester, const Duration(minutes: 1, seconds: 59));
      expect(app.editMode.isEditing, isTrue);
      await _idle(tester, const Duration(seconds: 2));
      expect(app.editMode.isEditing, isFalse);
      expect(app.editMode.lastLockWasIdle, isTrue);
    });

    testWidgets('o app ir para segundo plano não trava a edição', (
      tester,
    ) async {
      final app = await pumpEditingApp(tester, boards: {'Casa': const []});
      await unlockEditMode(tester);
      final gate = Completer<void>();
      final running = app.editMode.runExternal(() => gate.future);

      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(app.editMode.isEditing, isTrue);

      for (final state in const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      gate.complete();
      await running;
      await tester.pumpAndSettle();

      expect(app.editMode.isEditing, isTrue);
    });
  });
}
