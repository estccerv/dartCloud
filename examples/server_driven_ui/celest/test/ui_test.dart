import 'dart:typed_data';

import 'package:rfw/formats.dart';
import 'package:test/test.dart';

import '../lib/ui.dart';

void main() {
  test('getWidgetTree returns a valid RFW blob', () async {
    final blob = await getWidgetTree();
    expect(blob, isNotEmpty);

    final library = decodeLibraryBlob(Uint8List.fromList(blob));

    // Verify it contains the "root" widget definition
    expect(library.widgets.map((w) => w.name), contains('root'));
  });
}
