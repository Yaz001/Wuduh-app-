import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/wuduh_app.dart';
import 'data/local/local_store.dart';
import 'data/repositories/transaction_repository.dart';
import 'presentation/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final store = LocalStore(preferences);
  final state = AppState(
    store: store,
    repository: TransactionRepository(store),
  );
  runApp(WuduhApp(state: state));
}
