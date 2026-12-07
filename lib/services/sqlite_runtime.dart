import "package:sqlite3/common.dart";
import "sqlite_runtime_stub.dart"
    if (dart.library.io) "sqlite_runtime_native.dart"
    if (dart.library.js_interop) "sqlite_runtime_web.dart"
    as platform;

Future<CommonSqlite3> loadSqliteRuntime() => platform.loadSqliteRuntime();
