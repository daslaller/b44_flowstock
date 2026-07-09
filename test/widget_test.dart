import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:repairx/app.dart';

void main() {
  testWidgets('RepairX app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: RepairXApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('RepairX'), findsWidgets);
  });
}
