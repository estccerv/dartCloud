library server_driven_ui_client;

// This file is a placeholder for the generated client.
// Run `celest start` to generate the real client.

class Celest {
  const Celest();

  void init() {}

  final functions = const Functions();
}

class Functions {
  const Functions();

  final ui = const UI();
}

class UI {
  const UI();

  Future<List<int>> getWidgetTree() async {
    // This is a placeholder. The real implementation will call the server.
    return [];
  }
}

const celest = Celest();
