import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:rfw/rfw.dart';
import 'package:server_driven_ui_client/server_driven_ui_client.dart';

typedef WidgetTreeFetcher = Future<List<int>> Function();

class ServerDrivenWidget extends StatefulWidget {
  final WidgetTreeFetcher? fetcher;

  const ServerDrivenWidget({super.key, this.fetcher});

  @override
  State<ServerDrivenWidget> createState() => _ServerDrivenWidgetState();
}

class _ServerDrivenWidgetState extends State<ServerDrivenWidget> {
  final Runtime _runtime = Runtime();
  final DynamicContent _data = DynamicContent();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Register standard widgets so the server can use them.
    _runtime.update(
      const LibraryName(['core', 'widgets']),
      createCoreWidgets(),
    );
    _runtime.update(
      const LibraryName(['core', 'material']),
      createMaterialWidgets(),
    );
    _fetchWidgetTree();
  }

  Future<void> _fetchWidgetTree() async {
    try {
      final blob = widget.fetcher != null
          ? await widget.fetcher!()
          : await celest.functions.ui.getWidgetTree();

      if (blob.isEmpty) {
        setState(() {
          _error =
              "Received empty widget tree. Make sure Celest is running and the client is generated.";
          _loading = false;
        });
        return;
      }
      _runtime.update(
        const LibraryName(['main']),
        decodeLibraryBlob(Uint8List.fromList(blob)),
      );
      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _handleEvent(String eventName, Map<String, Object?> arguments) {
    if (eventName == 'pressed') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Button pressed! Event handled on client.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error: $_error', textAlign: TextAlign.center),
        ),
      );
    }
    return RemoteWidget(
      runtime: _runtime,
      data: _data,
      widget: const FullyQualifiedWidgetName(LibraryName(['main']), 'root'),
      onEvent: _handleEvent,
    );
  }
}
