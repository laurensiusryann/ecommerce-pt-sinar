import 'package:flutter/foundation.dart';
// Conditional export
// Jika platform adalah web, gunakan implementasi web
// Jika bukan, gunakan implementasi stub (kosong)
export 'web_url_launcher_stub.dart'
    if (dart.library.html) 'web_url_launcher_web.dart';
