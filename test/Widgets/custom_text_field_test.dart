import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movixapp/Widgets/custom_text_field.dart';
import '../helpers/test_app.dart';

void main() {
  group('CustomTextfield', () {
    testWidgets('renders label, hint text, and handles user input', (
      tester,
    ) async {
      final controller = TextEditingController();
      String changedValue = '';

      await tester.pumpWidget(
        buildTestApp(
          child: CustomTextfield(
            textFieldName: 'Email Address',
            hint: 'Enter your email',
            isPass: false,
            controller: controller,
            keyboard: TextInputType.emailAddress,
            onChanged: (val) => changedValue = val,
            icon: Icons.email,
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

      controller.dispose();
    });

    testWidgets('email field is LTR and left aligned in Arabic locale', (
      tester,
    ) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestApp(
          locale: const Locale('ar'),
          child: CustomTextfield(
            textFieldName: 'البريد الإلكتروني',
            hint: 'example@gmail.com',
            isPass: false,
            keyboard: TextInputType.emailAddress,
            controller: controller,
          ),
        ),
      );

      final editableText = tester.widget<EditableText>(
        find.byType(EditableText),
      );

      expect(editableText.textDirection, TextDirection.ltr);
      expect(editableText.textAlign, TextAlign.left);

      controller.dispose();
    });

    testWidgets('password field is LTR but follows RTL alignment in Arabic', (
      tester,
    ) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestApp(
          locale: const Locale('ar'),
          child: CustomTextfield(
            textFieldName: 'كلمة المرور',
            hint: 'أدخل كلمة المرور',
            isPass: true,
            controller: controller,
          ),
        ),
      );

      final editableText = tester.widget<EditableText>(
        find.byType(EditableText),
      );

      expect(editableText.textDirection, TextDirection.ltr);
      expect(editableText.textAlign, TextAlign.start);
      expect(
        Directionality.of(tester.element(find.byType(TextFormField))),
        TextDirection.rtl,
      );

      controller.dispose();
    });

    testWidgets('toggles password visibility when isPass is true', (
      tester,
    ) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestApp(
          child: CustomTextfield(
            textFieldName: 'Password',
            hint: 'Enter password',
            isPass: true,
            controller: controller,
          ),
        ),
      );

      final iconButton = find.byType(IconButton);
      expect(iconButton, findsOneWidget);

      final editableTextBefore = tester.widget<EditableText>(
        find.byType(EditableText),
      );

      expect(editableTextBefore.obscureText, isTrue);

      await tester.tap(iconButton);
      await tester.pump();

      final editableTextAfter = tester.widget<EditableText>(
        find.byType(EditableText),
      );

      expect(editableTextAfter.obscureText, isFalse);

      controller.dispose();
    });
  });
}
