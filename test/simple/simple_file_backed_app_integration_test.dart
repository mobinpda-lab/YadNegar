import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';
import 'package:yadnegar/simple/presentation/simple_app.dart';

void main() {
  testWidgets(
    'Simple UI writes multiple Entries to JSON and restores them from a new repository',
    (tester) async {
      final directory =
          await Directory.systemTemp.createTemp('yadnegar-simple-ui-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/simple_events.json');

      await tester.pumpWidget(
        SimpleYadNegarApp(repository: SimpleEventRepository(file)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('کار جدید'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'موضوع پایدار');
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add entry'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'پیگیری اول');
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add entry'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'پیگیری دوم');
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();

      expect(await file.exists(), isTrue);
      expect(await file.length(), greaterThan(0));

      // Recreate the repository from the same on-disk file, as a fresh app
      // startup would. This verifies the UI and the real JSON store together.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final reopenedRepository = SimpleEventRepository(file);
      final restoredEvents = await reopenedRepository.listEvents();

      expect(restoredEvents, hasLength(1));
      expect(restoredEvents.single.title, 'موضوع پایدار');
      expect(
        restoredEvents.single.entries.map((entry) => entry.text),
        containsAllInOrder(<String>['پیگیری اول', 'پیگیری دوم']),
      );

      await tester.pumpWidget(
        SimpleYadNegarApp(repository: reopenedRepository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('موضوع پایدار'));
      await tester.pumpAndSettle();

      expect(find.text('پیگیری اول'), findsOneWidget);
      expect(find.text('پیگیری دوم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
