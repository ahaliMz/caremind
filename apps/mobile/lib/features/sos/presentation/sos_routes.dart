import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'modals/sos_sheet.dart';

/// `sos` under the elderly home: the emergency-help confirmation sheet.
GoRoute sosRoute() =>
    appSheetRoute(path: 'sos', builder: (_, _) => const SosSheet());
