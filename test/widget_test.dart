import 'package:wuduh/app/wuduh_app.dart';
import 'package:wuduh/data/local/local_store.dart';
import 'package:wuduh/data/repositories/transaction_repository.dart';
import 'package:wuduh/data/services/sms_import_service.dart';
import 'package:wuduh/presentation/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
  'launches into the populated dashboard',
  skip: true,
  (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
      smsImportService: _FakeSmsImportService(),
    );
    await state.initialize();

    await tester.pumpWidget(WuduhApp(state: state));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Your money at a glance'), findsOneWidget);
    expect(find.text('Net tracked balance'), findsOneWidget);
    expect(find.text('Monthly spending'), findsOneWidget);
    expect(find.text('Wuduh'), findsNothing);
  });

  testWidgets('shows onboarding on a fresh installation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = LocalStore(preferences);
    final state = AppState(
      store: store,
      repository: TransactionRepository(store),
      smsImportService: _FakeSmsImportService(),
    );
    await state.initialize();

    await tester.pumpWidget(WuduhApp(state: state));
    await tester.pump(const Duration(seconds: 1));

    expect(
      find.text('Let your bank texts\ndo the bookkeeping.'),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);
  });
}

class _FakeSmsImportService extends SmsImportService {
  @override
  Future<List<ImportedSms>> importRecentMessages() async => const [];

  @override
  Future<String?> getPendingMessage() async => null;

  @override
  Future<String?> getPendingAction() async => null;

  @override
  void listenForMessages(
    void Function(String) onMessage, {
    void Function(String)? onAction,
  }) {}
}
