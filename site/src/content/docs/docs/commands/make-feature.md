---
title: make feature
description: Generate a working feature with list, detail and form screens.
---

```bash
getx_mvp make feature <feature_name> [--model <model_name>] [--dry-run]
```

Run it anywhere inside a project.

## What you get

For `getx_mvp make feature orders`:

```
lib/features/orders/
  data/model/order_model.dart
  data/source/orders_remote_source.dart
  data/repository/orders_repository.dart
  data/repository/api_orders_repository.dart
  data/repository/fake_orders_repository.dart
  presentation/controllers/orders_controller.dart
  presentation/controllers/orders_bindings.dart
  presentation/controllers/order_form_controller.dart
  presentation/controllers/order_form_bindings.dart
  presentation/screens/orders_screen.dart
  presentation/screens/order_detail_screen.dart
  presentation/screens/order_form_screen.dart
  presentation/widgets/order_tile_widget.dart
test/features/orders/
  orders_controller_test.dart
  orders_screen_test.dart
```

It also adds `AppEndpoints.orders` and three routes: `AppRoutes.orders`,
`AppRoutes.orderDetail` and `AppRoutes.orderForm`.

The feature works immediately on its fake repository: a paginated list with
pull to refresh, a detail screen, and a form that creates and edits. Open it
with:

```dart
Get.toNamed(AppRoutes.orders);
```

## Naming

Use a plural snake_case feature name. The model name is its singular:
`orders` gives `OrderModel`, `categories` gives `CategoryModel`. When that is
not what you want, say so:

```bash
getx_mvp make feature inventory --model stock_item
```

## Then make it yours

The model starts with `id`, `title` and `description`. Replace those fields
in the model, the fake repository's seed data, the tile, the detail screen and
the form, then update the two generated tests.

To show the feature as a home tab, add its screen and a
`NavigationDestination` in `home_screen.dart` and call its bindings from
`home_bindings.dart`.

## Safety

- `--dry-run` lists what would be written and changes nothing.
- It stops before writing if the feature folder exists or a route or endpoint
  of that name is already taken.
