import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rfw/formats.dart';
import 'package:server_driven_ui/server_driven_widget.dart';

void main() {
  testWidgets('ServerDrivenWidget renders UI from mock fetcher', (
    WidgetTester tester,
  ) async {
    // Mock fetcher that returns a simple widget tree
    Future<List<int>> mockFetcher() async {
      const widgetLibrary = '''
        import core.widgets;
        widget root = Center(
          child: Text(text: "Mocked Widget"),
        );
      ''';
      final library = parseLibraryFile(widgetLibrary);
      return encodeLibraryBlob(library);
    }

    await tester.pumpWidget(
      MaterialApp(home: ServerDrivenWidget(fetcher: mockFetcher)),
    );

    // Wait for the async fetch
    await tester.pumpAndSettle();

    // Verify the widget is rendered
    expect(find.text('Mocked Widget'), findsOneWidget);
  });
}
