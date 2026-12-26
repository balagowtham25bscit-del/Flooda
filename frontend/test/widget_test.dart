import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flooda/main.dart';
import 'package:flooda/services/checklist_storage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'FLOODA opens dashboard directly with official guidance, emergency kits, evacuation plans, and examples',
    (WidgetTester tester) async {
      await tester.pumpWidget(const FloodaApp());
      await tester.pump(const Duration(milliseconds: 500));

      // Opens directly to dashboard without login
      expect(find.text('FLOODA'), findsOneWidget);
      expect(find.text('Moderate Flood Watch'), findsOneWidget);
      expect(find.text('Preparation Progress'), findsOneWidget);
      expect(find.text('2 of 7 tasks completed'), findsOneWidget);

      // Interactive checklist toggle updates progress live on dashboard
      await tester.tap(find.text('3-Day Non-Perishable Food & Can Opener'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('3 of 7 tasks completed'), findsOneWidget);

      // Interactive Flood Safety Information phase switch
      await tester.scrollUntilVisible(
        find.text('Flood Safety Information'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('During'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text(
          'Turn Around, Don\'t Drown: 6 in of moving water can knock you down.',
        ),
        findsOneWidget,
      );

      // Navigate to Prepare tab and verify auto-save + reset options
      await tester.tap(find.text('Prepare'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Preparedness Readiness'), findsOneWidget);
      expect(find.text('3 of 7 tasks completed'), findsOneWidget);
      expect(find.textContaining('Auto-saved'), findsOneWidget);
      expect(find.textContaining('Offline mode'), findsOneWidget);

      final savedAfterToggle = await ChecklistStorage.loadCompletedIds();
      expect(savedAfterToggle, containsAll(['c1', 'c2', 'c3']));

      // Test Reset -> Clear All Progress
      await tester.tap(find.byIcon(Icons.restart_alt_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear All Progress'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('0 of 7 tasks completed'), findsOneWidget);

      final savedAfterClear = await ChecklistStorage.loadCompletedIds();
      expect(savedAfterClear, isEmpty);

      // Test Reset -> Restore Defaults
      await tester.tap(find.byIcon(Icons.restart_alt_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore Defaults'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('2 of 7 tasks completed'), findsOneWidget);

      await tester.tap(find.text('During Flood'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('During-Flood Safety Instructions'), findsOneWidget);
      expect(find.text('Water Depth Danger Scale (NWS)'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Evacuation'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Evacuation Guidance (Ready.gov)'), findsOneWidget);
      expect(find.text('Family of 4: 72-Hour Water Sizing'), findsOneWidget);

      await tester.tap(find.text('Recovery'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Post-Flood Recovery Information'), findsOneWidget);

      await tester.tap(find.text('Contacts'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Emergency Contacts & Helplines'), findsOneWidget);
      expect(find.text('112'), findsOneWidget);

      // Test Automated Emergency Supply Calculator
      await tester.tap(find.text('Calculator'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Automated Kit Targets'), findsOneWidget);
      expect(find.text('9.0 gal (~34 L)'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).first);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('12.0 gal (~45 L)'), findsOneWidget);

      // Test Flood Safety Quiz
      await tester.tap(find.text('Quiz'));
      await tester.pump(const Duration(milliseconds: 300));
      for (final answer in [
        '6 inches',
        '12 inches (1 ft)',
        '1 gallon (~3.8 L)',
        '24–48 hours',
      ]) {
        await tester.scrollUntilVisible(
          find.text(answer),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(answer));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.scrollUntilVisible(
        find.text('Submit Quiz'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Submit Quiz'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
        find.text('Quiz Score: 4 / 4'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Quiz Score: 4 / 4'), findsOneWidget);

      // Test Family Safety Plan auto-save
      await tester.scrollUntilVisible(
        find.text('Family Plan'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Family Plan'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Family Safety Plan (0/4)'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'High-Ground Meeting Point'),
        'Central High School Gate',
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Family Safety Plan (1/4)'), findsOneWidget);
      expect(find.text('Auto-saved (1/4 ready)'), findsOneWidget);

      // Navigate to Shelters and Alerts
      await tester.tap(find.text('Shelters'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Relief Shelters'), findsOneWidget);

      await tester.tap(find.text('Guides'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Safety Guides'), findsOneWidget);
      expect(find.text('Showing 6 of 6 articles'), findsOneWidget);

      // Search by keyword
      await tester.enterText(find.byType(TextField), 'mold');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Showing 1 of 6 articles'), findsOneWidget);
      expect(
        find.text('Post-Flood Cleanup, Mold Prevention & Claims'),
        findsOneWidget,
      );

      // Clear search and test category + phase filters
      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.widgetWithText(FilterChip, 'During Flood'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Showing 2 of 6 articles'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Showing 6 of 6 articles'), findsOneWidget);

      await tester.tap(find.text('Alerts'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Live Alerts'), findsOneWidget);

      // Test Community Flood Safety Posts
      await tester.tap(find.text('Community Posts'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('East Bridge Underpass Closed — Use North Bypass'),
        findsOneWidget,
      );
      await tester.tap(find.text('Helpful (14)'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Helpful (15)'), findsOneWidget);
    },
  );
}
