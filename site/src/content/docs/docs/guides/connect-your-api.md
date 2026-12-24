---
title: Connect your API
description: Move from fake data to a real backend.
---

The app starts on fake repositories. Moving to your backend touches three
places.

## 1. The base URL

```bash
flutter run --dart-define=USE_FAKE_DATA=false \
  --dart-define=API_BASE_URL=https://api.example.com
```

With flavors, set each flavor's `apiBaseUrl` in `lib/flavors.dart` instead.

## 2. The response envelope

Backends wrap responses differently. `lib/core/network/api_envelope.dart` is
the only file that knows how yours does it. By default it understands:

```json
{ "data": { "id": 1 }, "message": "OK" }
```

and for errors, `message`, `error`, or the first entry of a Laravel-style
`errors` object. A body with no `data` key is passed through as it is.
Change `unwrap` and `errorMessage` there and every feature follows.

## 3. Each feature's model and source

- Make `fromJson` and `toJson` in the model match the real field names.
- Check paths, query parameters and bodies in the remote source. Lists send
  `page` and `limit`.

The repository and controller usually need no change.

## Auth

`AuthInterceptor` adds `Authorization: Bearer <token>` to every request and
logs the user out on a 401 or 403. Login and signup expect:

```json
{ "user": { "id": 1, "name": "Sam", "email": "sam@example.com" },
  "access_token": "...", "refresh_token": "..." }
```

Adjust `AuthSessionModel.fromJson` if yours differs. Token refresh is not
implemented; add an interceptor for it if your backend issues short-lived
tokens.

## Keep the fakes

The generated tests run on the fake repositories. Keep them working as the
model changes.
