import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phone_monitor/widgets/feedback_form.dart';

void main() {
  testWidgets('feedback form validates name and email', (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: FeedbackForm())),
    );

    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter valid email'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Test');
    await tester.enterText(find.byType(TextFormField).at(1), 'test@example.com');
    expect(form.validate(), isTrue);
  });
}
