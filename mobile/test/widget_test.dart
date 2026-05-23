import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:devadda/app/data/models/dev_card.dart';

void main() {
  test('DevCard parses JSON from the discover endpoint', () {
    final dev = DevCard.fromJson({
      'userId': 'u1',
      'displayName': 'Nadia Rahman',
      'headline': 'Frontend engineer',
      'city': 'Dhaka',
      'intents': ['COLLABORATE'],
      'skills': ['Angular', 'TypeScript'],
    });

    expect(dev.displayName, 'Nadia Rahman');
    expect(dev.city, 'Dhaka');
    expect(dev.skills, contains('Angular'));
    expect(dev.intents.first, 'COLLABORATE');
  });

  testWidgets('smoke: a chip renders', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: Center(child: Chip(label: Text('Flutter')))),
    ));
    expect(find.text('Flutter'), findsOneWidget);
  });
}
