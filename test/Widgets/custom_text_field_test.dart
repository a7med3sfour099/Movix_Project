import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';

void main() {
  group('CustomTextfield', () {
    testWidgets('renders label, hint text, and handles user input', (tester) async {
      final controller = TextEditingController();
      String changedValue = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextfield(
              textFieldName: 'Email Address',
              hint: 'Enter your email',
              isPass: false,
              controller: controller,
              onChanged: (val) => changedValue = val,
              icon: Icons.email,
            ),
          ),
        ),
      );

      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Enter your email'), findsOneWidget);
      expect(find.byIcon(Icons.email), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'test@example.com');
      await tester.pump();

      expect(controller.text, 'test@example.com');
      expect(changedValue, 'test@example.com');
    });

    testWidgets('toggles password visibility when isPass is true', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomTextfield(
              textFieldName: 'Password',
              hint: 'Enter password',
              isPass: true,
              controller: controller,
            ),
          ),
        ),
      );

      final iconButton = find.byType(IconButton);
      expect(iconButton, findsOneWidget);

      final EditableText editableTextBefore = tester.widget(find.byType(EditableText));
      expect(editableTextBefore.obscureText, isTrue);

      await tester.tap(iconButton);
      await tester.pump();

      final EditableText editableTextAfter = tester.widget(find.byType(EditableText));
      expect(editableTextAfter.obscureText, isFalse);
    });
  });
}
