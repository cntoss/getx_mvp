import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/features/common/presentation/widgets/no_record_found.dart';
import 'package:getx_mvp_template/features/notes/data/repository/fake_notes_repository.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/screens/notes_screen.dart';

void main() {
  tearDown(Get.reset);

  Future<void> pump(WidgetTester tester, {required int seedCount}) async {
    Get.put<NotesController>(
      NotesController(
        FakeNotesRepository(delay: Duration.zero, seedCount: seedCount),
      ),
    );
    await tester.pumpWidget(const GetMaterialApp(home: NotesScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('lists the records once loaded', (tester) async {
    await pump(tester, seedCount: 3);

    expect(find.text('Note 1'), findsOneWidget);
    expect(find.text('Note 3'), findsOneWidget);
  });

  testWidgets('shows the empty state when there is no data', (tester) async {
    await pump(tester, seedCount: 0);

    expect(find.byType(NoRecordFound), findsOneWidget);
  });
}
