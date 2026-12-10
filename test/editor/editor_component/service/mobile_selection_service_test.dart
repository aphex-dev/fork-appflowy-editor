import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/selection/mobile_selection_service.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/selection/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../test_helper.dart';

void main() {
  group('MobileSelectionServiceWidget', () {
    testWidgets('can render', (tester) async {
      final document = Document.blank();
      final editorState = EditorState(document: document);

      await tester.buildAndPump(
        Provider(
          create: (context) => editorState,
          child: const MobileSelectionServiceWidget(
            child: SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MobileSelectionServiceWidget), findsOneWidget);
    });

    // A header taller than the viewport leaves no block on screen, so the
    // visible range has no nodes in it. Every mobile tap, drag and
    // long-press asks for the node under the finger.
    testWidgets('finds no node when no block is visible', (tester) async {
      final editorState = EditorState(
        document: Document.blank(withInitialText: true),
      );
      final scrollController = EditorScrollController(
        editorState: editorState,
      );
      addTearDown(scrollController.dispose);
      scrollController.visibleRangeNotifier.value = (0, -1);

      await tester.buildAndPump(
        MultiProvider(
          providers: [
            Provider.value(value: editorState),
            Provider.value(value: scrollController),
          ],
          child: const MobileSelectionServiceWidget(
            child: SizedBox.expand(),
          ),
        ),
      );

      final service = tester.state(find.byType(MobileSelectionServiceWidget))
          as AppFlowySelectionService;

      expect(service.getNodeInOffset(const Offset(10, 10)), isNull);
    });
  });

  group('EditorStateSelection.getNodeInOffset', () {
    test('returns null for an empty node list', () {
      final editorState = EditorState.blank();

      expect(
        editorState.getNodeInOffset(const [], const Offset(10, 10), 0, -1),
        isNull,
      );
    });
  });
}
