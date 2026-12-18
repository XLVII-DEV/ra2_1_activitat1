import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ra2_1_ac1/main.dart';

void main() {
  // Prova 1: sense dades, el formulari mostra els errors de validació.
  testWidgets('Validació del formulari buit', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byKey(const Key('enviar')));
    await tester.pump();
    expect(find.text('Introdueix el nom'), findsOneWidget);
    expect(find.text('Introdueix el correu'), findsOneWidget);
    expect(find.text('Tria una ciutat'), findsOneWidget);
  });

  // Prova 2: flux complet -> navega a la pantalla 2 i retorna un valor.
  testWidgets('Navegació i retorn de dades', (tester) async {
    await tester.pumpWidget(const MyApp());

    // Omplim nom i correu.
    await tester.enterText(find.byKey(const Key('nom')), 'Pau');
    await tester.enterText(find.byKey(const Key('correu')), 'pau@test.cat');

    // Triem una ciutat al Dropdown.
    await tester.tap(find.byKey(const Key('ciutat')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lleida').last);
    await tester.pumpAndSettle();

    // Marquem el Checkbox i enviem.
    await tester.tap(find.byKey(const Key('termes')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('enviar')));
    await tester.pumpAndSettle();

    // Som a la pantalla 2 amb les dades rebudes.
    expect(find.text('Confirmació'), findsOneWidget);
    expect(find.text('Nom: Pau'), findsOneWidget);

    // Confirmem: tornem a la pantalla 1 amb el valor retornat.
    await tester.tap(find.byKey(const Key('confirmar')));
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMAT: Pau'), findsOneWidget);
  });
}
