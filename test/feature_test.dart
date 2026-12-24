import 'dart:io';

import 'package:getx_mvp/src/generators/feature.dart';
import 'package:getx_mvp/src/output.dart';
import 'package:getx_mvp/src/project.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory temp;
  late Project project;
  late Captured captured;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('getx_mvp_feature_');
    project = scaffold(temp);
    captured = Captured();
  });

  tearDown(() => temp.deleteSync(recursive: true));

  FeatureResult make(String feature, {String? model, bool dryRun = false}) {
    return generateFeature(
      project: project,
      writer: FileWriter(project, captured.output, dryRun: dryRun),
      out: captured.output,
      feature: feature,
      model: model,
    );
  }

  group('renameSample', () {
    String rename(String text) {
      return renameSample(text,
          feature: 'manage_budgets', model: 'budget_line');
    }

    test('types become PascalCase', () {
      expect(rename('class NotesController'), 'class ManageBudgetsController');
      expect(rename('NoteModel.fromJson'), 'BudgetLineModel.fromJson');
    });

    test('paths become snake_case', () {
      expect(
        rename('features/notes/data/model/note_model.dart'),
        'features/manage_budgets/data/model/budget_line_model.dart',
      );
      expect(rename('fake_notes_repository.dart'),
          'fake_manage_budgets_repository.dart');
    });

    test('identifiers become camelCase', () {
      expect(rename('AppEndpoints.notes;'), 'AppEndpoints.manageBudgets;');
      expect(rename('AppRoutes.noteForm'), 'AppRoutes.budgetLineForm');
      expect(rename('fetchNotes()'), 'fetchManageBudgets()');
    });

    test('UI strings become Title Case', () {
      expect(rename("Text('Notes')"), "Text('Manage Budgets')");
      expect(rename(r"'Note $number'"), r"'Budget Line $number'");
      expect(
        rename("'NotesRepository request failed'"),
        "'ManageBudgetsRepository request failed'",
      );
    });
  });

  test('generates every layer and leaves no trace of the sample', () {
    final result = make('orders');

    expect(result.registered, isTrue);
    expect(result.routeName, 'orders');
    for (final path in [
      'lib/features/orders/data/model/order_model.dart',
      'lib/features/orders/data/source/orders_remote_source.dart',
      'lib/features/orders/data/repository/orders_repository.dart',
      'lib/features/orders/data/repository/api_orders_repository.dart',
      'lib/features/orders/data/repository/fake_orders_repository.dart',
      'lib/features/orders/presentation/controllers/orders_controller.dart',
      'lib/features/orders/presentation/controllers/orders_bindings.dart',
      'lib/features/orders/presentation/controllers/order_form_controller.dart',
      'lib/features/orders/presentation/controllers/order_form_bindings.dart',
      'lib/features/orders/presentation/screens/orders_screen.dart',
      'lib/features/orders/presentation/screens/order_detail_screen.dart',
      'lib/features/orders/presentation/screens/order_form_screen.dart',
      'lib/features/orders/presentation/widgets/order_tile_widget.dart',
      'test/features/orders/orders_controller_test.dart',
      'test/features/orders/orders_screen_test.dart',
    ]) {
      expect(project.exists(path), isTrue, reason: path);
    }
    final generated = [
      ...dartFilesUnder(project, 'lib/features/orders'),
      ...dartFilesUnder(project, 'test/features/orders'),
    ];
    expect(generated, isNotEmpty);
    for (final source in generated) {
      expect(source.toLowerCase(), isNot(contains('note')));
      expect(source, isNot(contains('getx_mvp_template')));
    }
  });

  test('registers the endpoint, route names, pages and imports', () {
    make('manage_budgets', model: 'budget_line');

    final endpoints =
        readFile(project, 'lib/core/constants/app_endpoints.dart');
    expect(endpoints,
        contains("static const String manageBudgets = '/manage-budgets';"));
    expect(endpoints, contains('// getx_mvp:endpoints'));

    final routes = readFile(project, 'lib/core/routes/app_routes.dart');
    expect(routes,
        contains("static const String manageBudgets = '/manage-budgets';"));
    expect(
        routes,
        contains(
            "static const String budgetLineDetail = '/manage-budgets/detail';"));
    expect(
        routes,
        contains(
            "static const String budgetLineForm = '/manage-budgets/form';"));
    expect(routes, contains('page: () => const ManageBudgetsScreen()'));
    expect(routes, contains('binding: BudgetLineFormBindings()'));
    expect(
      routes,
      contains(
        "import 'package:demo_app/features/manage_budgets/presentation/screens/manage_budgets_screen.dart';",
      ),
    );
    expect('// getx_mvp:route-names'.allMatches(routes).length, 1);
    expect('// getx_mvp:route-pages'.allMatches(routes).length, 1);
  });

  test('does not corrupt a package whose name contains the sample name', () {
    temp.deleteSync(recursive: true);
    temp = Directory.systemTemp.createTempSync('getx_mvp_feature_');
    project = scaffold(temp, name: 'notes_app');

    make('orders');

    final controller = readFile(
      project,
      'lib/features/orders/presentation/controllers/orders_controller.dart',
    );
    expect(controller,
        contains("import 'package:notes_app/core/enum/the_states.dart';"));
  });

  test('a dry run reports the files but writes nothing', () {
    make('orders', dryRun: true);

    expect(project.dirExists('lib/features/orders'), isFalse);
    expect(
      readFile(project, 'lib/core/routes/app_routes.dart'),
      isNot(contains('orders')),
    );
    expect(captured.out.toString(), contains('orders_controller.dart'));
  });

  test('refuses names that would clash, and changes nothing', () {
    final before = readFile(project, 'lib/core/routes/app_routes.dart');

    expect(() => make('login'), throwsA(isA<CliException>()));
    expect(() => make('notes'), throwsA(isA<CliException>()));
    expect(() => make('Bad-Name'), throwsA(isA<CliException>()));

    expect(readFile(project, 'lib/core/routes/app_routes.dart'), before);
    expect(project.dirExists('lib/features/login'), isFalse);
  });

  test('warns instead of failing when the markers were removed', () {
    final routes = project.file('lib/core/routes/app_routes.dart');
    routes.writeAsStringSync(
      routes.readAsStringSync().replaceAll('// getx_mvp:route-pages', ''),
    );

    final result = make('orders');

    expect(result.registered, isFalse);
    expect(captured.err.toString(), contains('markers are missing'));
    expect(project.dirExists('lib/features/orders'), isTrue);
  });
}
