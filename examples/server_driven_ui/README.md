# Server Driven UI with Celest

This example demonstrates how to build a server-driven UI using Celest and the [Remote Flutter Widgets (RFW)](https://pub.dev/packages/rfw) package. This allows you to update your app's UI dynamically from the server without submitting a new version to the App Store.

## How it Works

1.  **Backend (`celest/lib/ui.dart`)**: Defines the widget tree using RFW text format (similar to Flutter code) and exposes it via a Celest Function `getWidgetTree`.
2.  **Frontend (`lib/server_driven_widget.dart`)**: Fetches the widget tree from the backend, decodes it, and renders it using `RemoteWidget`.

## Running the Example

1.  **Start Celest**:
    ```bash
    celest start
    ```
2.  **Run the App**:
    ```bash
    flutter run
    ```

## FlutterFlow Integration

To use this in FlutterFlow, you can create a **Custom Widget**.

1.  **Add Dependencies**: Add `rfw` and your generated Celest client package to your FlutterFlow project dependencies (in `pubspec.yaml` settings).
    *   Note: For Celest client, you might need to use a git dependency or host it privately if using standard FlutterFlow. If you are exporting code, simply follow standard Celest setup.

2.  **Create Custom Widget**:
    Create a new Custom Widget named `ServerDrivenUI`.

    ```dart
    // Imports
    import 'dart:typed_data';
    import 'package:flutter/material.dart';
    import 'package:rfw/rfw.dart';
    // Import your generated Celest client.
    // If using FlutterFlow with custom code, you might need to ensure this package is available.
    import 'package:server_driven_ui_client/server_driven_ui_client.dart';

    class ServerDrivenUI extends StatefulWidget {
      const ServerDrivenUI({Key? key, this.width, this.height}) : super(key: key);

      final double? width;
      final double? height;

      @override
      _ServerDrivenUIState createState() => _ServerDrivenUIState();
    }

    class _ServerDrivenUIState extends State<ServerDrivenUI> {
      final Runtime _runtime = Runtime();
      final DynamicContent _data = DynamicContent();
      bool _loading = true;
      String? _error;

      @override
      void initState() {
        super.initState();
        _runtime.update(const LibraryName(['core', 'widgets']), createCoreWidgets());
        _runtime.update(const LibraryName(['core', 'material']), createMaterialWidgets());
        _fetchWidgetTree();
      }

      Future<void> _fetchWidgetTree() async {
        try {
          // Call your Celest function
          final blob = await celest.functions.ui.getWidgetTree();
          if (blob.isEmpty) {
             setState(() { _loading = false; });
             return;
          }
          _runtime.update(const LibraryName(['main']), decodeLibraryBlob(Uint8List.fromList(blob)));
          setState(() { _loading = false; });
        } catch (e) {
          setState(() { _error = e.toString(); _loading = false; });
        }
      }

      @override
      Widget build(BuildContext context) {
        if (_loading) return const Center(child: CircularProgressIndicator());
        if (_error != null) return Center(child: Text('Error: $_error'));

        return SizedBox(
            width: widget.width,
            height: widget.height,
            child: RemoteWidget(
              runtime: _runtime,
              data: _data,
              widget: const FullyQualifiedWidgetName(LibraryName(['main']), 'root'),
              onEvent: (name, args) {
                 print('Event: $name');
                 // You can trigger FlutterFlow actions here if supported
              },
            ),
        );
      }
    }
    ```

## Editing the UI

To change the UI, simply edit `celest/lib/ui.dart` and modify the `widgetLibrary` string. Celest will hot-reload, and your app will update the UI immediately upon next fetch.
