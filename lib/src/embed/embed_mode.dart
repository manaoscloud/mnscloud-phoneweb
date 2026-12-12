import 'package:flutter/foundation.dart';

/// Embedded in the MNSCloud App phone dock (`?embed=app`): the App frame already shows the title
/// and window controls, and the App session replaces the access gate.
final bool phoneWebEmbedded =
    kIsWeb && Uri.base.queryParameters['embed'] == 'app';
