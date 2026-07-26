import 'package:flutter_test/flutter_test.dart';
import 'package:qma/app_state.dart';

void main() {
  testWidgets('AppState notifies listeners', (WidgetTester tester) async {
    final state = AppState();
    int notified = 0;
    state.addListener(() => notified++);
    state.triggerRefresh();
    expect(notified, 1);
  });
}
