import "package:sqlite3/wasm.dart";

Future<CommonSqlite3> loadSqliteRuntime() => WasmSqlite3.loadFromUrlString(
  Uri.base.resolve("sqlite3.wasm").toString(),
);
