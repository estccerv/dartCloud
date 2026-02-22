import 'package:celest/celest.dart';
import 'package:rfw/formats.dart';

@cloud
Future<List<int>> getWidgetTree() async {
  // Define the widget tree using RFW text format.
  // This allows you to write UI structure in a Flutter-like syntax.
  const widgetLibrary = '''
    import core.widgets;
    import core.material;

    widget root = Scaffold(
      appBar: AppBar(
        title: Text(text: "Server Driven UI"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: "center",
          children: [
            Text(text: "Hello from Celest!"),
            SizedBox(height: 20.0),
            Text(text: "This UI is defined on the server."),
            SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: event "pressed" { },
              child: Text(text: "Click Me"),
            ),
          ],
        ),
      ),
    );
  ''';

  // Parse the text format into a widget library.
  final library = parseLibraryFile(widgetLibrary);

  // Encode the library into a binary blob for efficient transport.
  return encodeLibraryBlob(library);
}
