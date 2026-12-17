import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yadnegar/simple/data/simple_event_repository.dart';
import 'package:yadnegar/simple/presentation/simple_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final supportDirectory = await getApplicationSupportDirectory();
  final repository = SimpleEventRepository(
    File('${supportDirectory.path}/simple_events.json'),
  );
  runApp(SimpleYadNegarApp(repository: repository));
}
