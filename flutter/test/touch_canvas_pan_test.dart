import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/widgets/gestures.dart';
import 'package:flutter_hbb/common/widgets/remote_input.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('clampCanvasPanAxis', () {
    test('clamps zoomed-in canvas to viewport edges without losing screen', () {
      // viewport 400, zoomed content 1000 => valid range [-600, 0]
      expect(
        clampCanvasPanAxis(
          current: -100,
          delta: 200,
          contentSize: 1000,
          viewportSize: 400,
        ),
        0.0,
      );
      expect(
        clampCanvasPanAxis(
          current: -500,
          delta: -250,
          contentSize: 1000,
          viewportSize: 400,
        ),
        -600.0,
      );
      expect(
        clampCanvasPanAxis(
          current: -200,
          delta: -50,
          contentSize: 1000,
          viewportSize: 400,
        ),
        -250.0,
      );
    });

    test('allows dragging back from out-of-bounds without jumping', () {
      expect(
        clampCanvasPanAxis(
          current: 80,
          delta: -30,
          contentSize: 1000,
          viewportSize: 400,
        ),
        50.0,
      );
      expect(
        clampCanvasPanAxis(
          current: 80,
          delta: 20,
          contentSize: 1000,
          viewportSize: 400,
        ),
        80.0,
      );
    });

    test('keeps smaller content inside viewport bounds', () {
      // viewport 400, content 300 => valid range [0, 100]
      expect(
        clampCanvasPanAxis(
          current: 50,
          delta: -80,
          contentSize: 300,
          viewportSize: 400,
        ),
        0.0,
      );
      expect(
        clampCanvasPanAxis(
          current: 50,
          delta: 80,
          contentSize: 300,
          viewportSize: 400,
        ),
        100.0,
      );
    });
  });

  group('HoldTapMoveGestureRecognizer', () {
    testWidgets(
        'passes touch localPosition on hold-drag start and ignores plain double tap end',
        (tester) async {
      DragStartDetails? startDetails;
      final updates = <Offset>[];
      int endCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: <Type, GestureRecognizerFactory>{
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                () => TapGestureRecognizer(),
                (instance) {
                  instance.onTapUp = (_) {};
                },
              ),
              DoubleTapGestureRecognizer: GestureRecognizerFactoryWithHandlers<
                  DoubleTapGestureRecognizer>(
                () => DoubleTapGestureRecognizer(),
                (instance) {
                  instance.onDoubleTap = () {};
                },
              ),
              HoldTapMoveGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                      HoldTapMoveGestureRecognizer>(
                () => HoldTapMoveGestureRecognizer(),
                (instance) {
                  instance.onHoldDragStart = (d) {
                    startDetails = d;
                  };
                  instance.onHoldDragUpdate = (d) {
                    updates.add(d.localPosition);
                  };
                  instance.onHoldDragEnd = (_) {
                    endCount++;
                  };
                },
              ),
            },
            child: const SizedBox.expand(),
          ),
        ),
      );

      // Plain quick double tap without drag must not fire onHoldDragEnd.
      final p1 = await tester.startGesture(const Offset(120, 140),
          kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 20));
      await p1.up();
      await tester.pump(const Duration(milliseconds: 60));
      final p2 = await tester.startGesture(const Offset(120, 140),
          kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 20));
      await p2.up();
      await tester.pump(const Duration(milliseconds: 350));
      expect(startDetails, isNull);
      expect(endCount, 0);

      // Tap then second tap + drag starts left-drag at touch position.
      final t1 = await tester.startGesture(const Offset(200, 180),
          kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 20));
      await t1.up();
      await tester.pump(const Duration(milliseconds: 60));
      final t2 = await tester.startGesture(const Offset(202, 182),
          kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 20));
      await t2.moveTo(const Offset(260, 210));
      await tester.pump(const Duration(milliseconds: 16));
      await t2.up();
      await tester.pump(const Duration(milliseconds: 350));

      expect(startDetails, isNotNull);
      expect(startDetails!.localPosition, const Offset(202, 182));
      expect(updates, isNotEmpty);
      expect(endCount, 1);
    });
  });

  group('classifyTwoFingerTouchAction', () {
    test('distinguishes pinch zoom from parallel vertical wheel scroll', () {
      expect(
        classifyTwoFingerTouchAction(
          scale: 1.02,
          accumulatedDx: 1,
          accumulatedDy: 5,
        ),
        TwoFingerTouchAction.undecided,
      );
      expect(
        classifyTwoFingerTouchAction(
          scale: 1.12,
          accumulatedDx: 2,
          accumulatedDy: 15,
        ),
        TwoFingerTouchAction.zoom,
      );
      expect(
        classifyTwoFingerTouchAction(
          scale: 0.99,
          accumulatedDx: 2,
          accumulatedDy: 18,
        ),
        TwoFingerTouchAction.scroll,
      );
    });
  });
}
