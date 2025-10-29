// Ignore for testing purposes

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_manager/app/app.dart';
import 'package:smart_task_manager/home/home_page.dart';

void main() {
  group('App', () {
    testWidgets('renders HomePage', (tester) async {
      await tester.pumpWidget(const App());
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
