import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('Lumo Performance Test', () {
    late FlutterDriver driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      await driver.close();
    });

    test('Scroll performance on HUB', () async {
      final summary = await driver.traceAction(() async {
        // Find a widget and scroll
      });

      final summaryResult = TimelineSummary.summarize(summary);
      await summaryResult.writeTimelineToFile(
        'scrolling_performance',
        pretty: true,
      );
    });
  });
}
