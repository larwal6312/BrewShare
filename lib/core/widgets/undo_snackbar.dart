import 'package:material_ui/material_ui.dart';

/// How long "Undo" stays available after a delete.
const undoWindow = Duration(seconds: 8);

/// Shows "[message]" with an Undo button for [undoWindow].
///
/// Earlier messages (like "Changes saved") are dropped first, so Undo shows
/// right away instead of waiting its turn in the queue.
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required VoidCallback onUndo,
}) {
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      duration: undoWindow,
      action: SnackBarAction(label: 'Undo', onPressed: onUndo),
    ),
  );
}
