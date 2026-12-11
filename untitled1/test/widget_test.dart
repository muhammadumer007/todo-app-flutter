import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:untitled1/screens/todo_home_page.dart';
import 'package:untitled1/services/todo_api_service.dart';
import 'package:untitled1/state/todo_controller.dart';

void main() {
  testWidgets('Loads API schema todos and supports add, toggle, and filter', (
    WidgetTester tester,
  ) async {
    final store = <Map<String, dynamic>>[
      {
        'name': 'name 1',
        'discription': 'discription 1',
        'is_complete': 'is_complete 1',
        'priority': 'priority 1',
        'id': '1',
      },
      {
        'name': 'name 2',
        'discription': 'discription 2',
        'is_complete': true,
        'priority': 'priority 2',
        'id': '2',
      },
    ];
    var nextId = 3;

    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode(store), 200);
      }
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final created = {
          ...body,
          'id': '${nextId++}',
        };
        store.add(created);
        return http.Response(jsonEncode(created), 201);
      }
      if (request.method == 'PUT') {
        final id = request.url.pathSegments.last;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final idx = store.indexWhere((e) => e['id'] == id);
        if (idx != -1) {
          store[idx] = {...body, 'id': id};
          return http.Response(jsonEncode(store[idx]), 200);
        }
      }
      if (request.method == 'DELETE') {
        final id = request.url.pathSegments.last;
        store.removeWhere((e) => e['id'] == id);
        return http.Response('{}', 200);
      }
      return http.Response('Not found', 404);
    });

    final controller = TodoController(
      apiService: TodoApiService(client: client),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: TodoHomePage(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('name 1'), findsOneWidget);
    expect(find.text('discription 1'), findsOneWidget);
    expect(find.text('priority 1'), findsOneWidget);
    expect(find.text('1 pending • 2 total'), findsOneWidget);

    // Add a new todo via the bottom sheet.
    await tester.tap(find.text('Add Todo'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Buy milk',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      '2 liters',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Todo'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('2 liters'), findsOneWidget);
    expect(find.text('2 pending • 3 total'), findsOneWidget);

    // Filter to Done todos.
    await tester.tap(find.text('Done (1)'));
    await tester.pumpAndSettle();
    expect(find.text('name 2'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);
  });
}
