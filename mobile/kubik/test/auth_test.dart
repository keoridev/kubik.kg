import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubik/features/auth/cubit/auth_cubit.dart';
import 'package:kubik/features/auth/presentation/screens/welcome_screen.dart';
import 'package:kubik/features/auth/presentation/screens/workshop_auth_screen.dart';
import 'package:kubik/features/auth/presentation/screens/driver_auth_screen.dart';

void main() {
  testWidgets('WelcomeScreen renders separated roles and demo access', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => AuthCubit(),
          child: const WelcomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JolCargo'), findsOneWidget);
    expect(find.textContaining('Сборные городские'), findsOneWidget);
    expect(find.text('Я Швейный цех / Селлер'), findsOneWidget);
    expect(find.text('Я Водитель Hyundai Porter'), findsOneWidget);
    expect(find.text('Войти как Швейный цех'), findsOneWidget);
    expect(find.text('Войти как Водитель Портера'), findsOneWidget);
    expect(find.textContaining('Цех "Айпери"'), findsOneWidget);
    expect(find.textContaining('Водитель Азамат'), findsOneWidget);
  });

  testWidgets('WorkshopAuthScreen renders login and registration tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => AuthCubit(),
          child: const WorkshopAuthScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Кабинет Швейного цеха'), findsOneWidget);
    expect(find.text('Вход в цех'), findsOneWidget);
    expect(find.text('Регистрация цеха'), findsOneWidget);
    expect(find.text('Зарегистрировать цех и начать экономить'), findsOneWidget);

    // Switch to login tab
    await tester.tap(find.text('Вход в цех'));
    await tester.pumpAndSettle();

    expect(find.text('Войти в кабинет цеха'), findsOneWidget);
  });

  testWidgets('DriverAuthScreen renders login and registration tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => AuthCubit(),
          child: const DriverAuthScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Кабинет Водителя Портера'), findsOneWidget);
    expect(find.text('Вход водителя'), findsOneWidget);
    expect(find.text('Регистрация авто'), findsOneWidget);
    expect(find.text('Зарегистрировать Портер и начать рейсы'), findsOneWidget);

    // Switch to login tab
    await tester.tap(find.text('Вход водителя'));
    await tester.pumpAndSettle();

    expect(find.text('Выйти на линию'), findsOneWidget);
  });
}
