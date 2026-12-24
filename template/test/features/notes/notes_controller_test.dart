import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:getx_mvp_template/core/enum/the_states.dart';
import 'package:getx_mvp_template/features/notes/data/model/note_model.dart';
import 'package:getx_mvp_template/features/notes/data/repository/fake_notes_repository.dart';
import 'package:getx_mvp_template/features/notes/data/repository/notes_repository.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/note_form_controller.dart';
import 'package:getx_mvp_template/features/notes/presentation/controllers/notes_controller.dart';

void main() {
  late FakeNotesRepository repository;
  late NotesController controller;

  setUp(() {
    Get.testMode = true;
    repository = FakeNotesRepository(delay: Duration.zero, seedCount: 45);
    controller = NotesController(repository);
  });

  tearDown(Get.reset);

  test('loads the first page', () async {
    await controller.fetchNotes();

    expect(controller.state.value, TheStates.success);
    expect(controller.records.length, NotesRepository.pageSize);
    expect(controller.hasMore, isTrue);
  });

  test('loads more until the data runs out', () async {
    await controller.fetchNotes();
    await controller.loadMore();
    await controller.loadMore();

    expect(controller.records.length, 45);
    expect(controller.hasMore, isFalse);

    await controller.loadMore();
    expect(controller.records.length, 45);
  });

  test('delete removes the record from the list', () async {
    await controller.fetchNotes();
    final first = controller.records.first;

    expect(await controller.deleteNote(first), isTrue);
    expect(controller.records.any((item) => item.id == first.id), isFalse);
  });

  test('a saved record is added, and an edit replaces it', () async {
    Get.put<NotesController>(controller);
    await controller.fetchNotes();

    final create = NoteFormController(repository);
    expect(await create.save(title: 'Created'), isTrue);
    expect(controller.records.first.title, 'Created');

    final created = controller.records.first;
    final edit = NoteFormController(repository, editing: created);
    expect(await edit.save(title: 'Renamed'), isTrue);
    expect(controller.records.first, isA<NoteModel>());
    expect(controller.records.first.id, created.id);
    expect(controller.records.first.title, 'Renamed');
  });
}
