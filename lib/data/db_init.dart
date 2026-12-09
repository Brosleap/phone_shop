// Database setup per platform (chosen at compile time).
//  - Android / iOS / macOS: native sqflite (nothing to configure)
//  - Windows / Linux:       sqflite_common_ffi (db_init_ffi.dart)
// This project targets mobile; there is no web support.
export 'db_init_stub.dart'
    if (dart.library.ffi) 'db_init_ffi.dart';
