import 'package:getx_mvp/src/naming.dart';
import 'package:test/test.dart';

void main() {
  test('converts a snake_case name to each case', () {
    expect(pascalCase('manage_budgets'), 'ManageBudgets');
    expect(camelCase('manage_budgets'), 'manageBudgets');
    expect(kebabCase('manage_budgets'), 'manage-budgets');
    expect(titleCase('manage_budgets'), 'Manage Budgets');
    expect(snakeCase('StockItem'), 'stock_item');
  });

  test('singular handles the common plural endings', () {
    expect(singular('orders'), 'order');
    expect(singular('categories'), 'category');
    expect(singular('boxes'), 'box');
    expect(singular('addresses'), 'address');
    expect(singular('profile'), 'profile');
    expect(singular('glass'), 'glass');
  });

  test('rejects names that are not valid Dart identifiers', () {
    expect(invalidNameReason('orders'), isNull);
    expect(invalidNameReason('Orders'), isNotNull);
    expect(invalidNameReason('my-app'), isNotNull);
    expect(invalidNameReason('1st'), isNotNull);
    expect(invalidNameReason('class'), isNotNull);
    expect(invalidNameReason(''), isNotNull);
  });

  test('parses flavor lists and rejects bad ones', () {
    expect(parseFlavors('Dev, staging ,production'), [
      'dev',
      'staging',
      'production',
    ]);
    expect(() => parseFlavors(''), throwsFormatException);
    expect(() => parseFlavors('dev,dev'), throwsFormatException);
    expect(() => parseFlavors('pre-prod'), throwsFormatException);
    expect(() => parseFlavors('default'), throwsFormatException);
  });
}
