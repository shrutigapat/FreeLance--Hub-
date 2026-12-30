# FreelanceHub

FreelanceHub is a Flutter Web freelance marketplace prototype. Its local data
layer uses SQLite compiled to WebAssembly and an IndexedDB-backed virtual file
system. No API, Firebase, or remote backend is used.

## Run the app

```powershell
flutter pub get
flutter run -d chrome
```

The SQLite WebAssembly runtime is `web/sqlite3.wasm`; the build serves it beside
the Flutter web application.

## Local database

The browser database is stored in IndexedDB under the database name
`freelancehub_sqlite_files`. The SQLite database file inside that virtual
filesystem is named `freelancehub.db`. Browser storage is isolated by browser
profile and site origin, and is not a `.db` file in this project folder.

Tables created by the app:

- `users`
- `projects`
- `applications`
- `saved_projects`
- `messages`

Existing demo records in `lib/data/mock_data.dart` seed a new database once.
After seeding, screens load and update the database-backed in-memory notifiers.

## Export a standalone SQLite database

In a debug build, open **Settings** and select **Export Database**. The app
flushes the current SQLite database from its IndexedDB-backed virtual file
system and downloads a standard SQLite file named `freelancehub.db`. Exporting
does not replace or clear the database persisted in IndexedDB.

On Windows, the download appears in the browser's configured Downloads folder
(usually `%USERPROFILE%\\Downloads`), unless Chrome or Edge prompts you to
choose another location.

To open the downloaded database in VS Code:

1. Select **File** → **Open File...** and choose `freelancehub.db` from Downloads.
2. If prompted, open the file with the SQLite Viewer extension. Alternatively,
   use the extension's **Open Database** command and select the downloaded file.
3. Expand the database's **Tables** section to inspect `users`, `projects`,
   `applications`, `saved_projects`, and `messages`.

## Inspect browser SQLite storage

1. Run the app in Chrome with `flutter run -d chrome`.
2. Open Chrome DevTools with **F12**.
3. Select **Application** → **Storage** → **IndexedDB**.
4. Expand `freelancehub_sqlite_files`.
5. Its `files` and `blocks` object stores are the IndexedDB virtual-filesystem
   representation used by SQLite.

The VS Code SQLite Viewer extension does not automatically discover or open
this browser IndexedDB database. Use **Settings** → **Export Database** to
create the standalone file for the extension. This Web-only project does not
generate an Android database file.
