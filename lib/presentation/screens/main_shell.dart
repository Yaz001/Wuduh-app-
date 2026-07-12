import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../state/app_state.dart';
import 'add_edit_transaction_screen.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'sms_analyzer_screen.dart';
import 'transactions_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({required this.state, super.key});

  final AppState state;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  var _selectedIndex = 0;
  late final List<bool> _visited = List<bool>.filled(5, false);

  @override
  void initState() {
    super.initState();
    _visited[0] = true;
    widget.state.addListener(_handleStateChange);
    if (widget.state.pendingSms != null) _selectedIndex = 2;
    final action = widget.state.pendingQuickAction;
    if (action != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _applyQuickAction(action);
        widget.state.consumePendingQuickAction();
      });
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_handleStateChange);
    super.dispose();
  }

  void _handleStateChange() {
    if (widget.state.pendingSms != null && _selectedIndex != 2 && mounted) {
      _showTab(2);
    }
    final action = widget.state.pendingQuickAction;
    if (action != null && mounted) {
      _applyQuickAction(action);
      widget.state.consumePendingQuickAction();
    }
    if (mounted) setState(() {});
  }

  void _select(int index) {
    _showTab(index);
  }

  void _showTab(int index) {
    _visited[index] = true;
    setState(() => _selectedIndex = index);
  }

  void _applyQuickAction(String action) {
    switch (action) {
      case 'scan_sms':
        _showTab(2);
      case 'ledger':
        _showTab(1);
      case 'reports':
        _showTab(3);
      case 'add_transaction':
        _showTab(1);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditTransactionScreen(state: widget.state),
            ),
          );
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          for (var index = 0; index < _visited.length; index++)
            _visited[index] ? _buildScreen(index) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 22,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _select,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Ledger',
            ),
            NavigationDestination(
              icon: _ScanNavIcon(),
              selectedIcon: _ScanNavIcon(selected: true),
              label: 'Scan SMS',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_large_outlined),
              selectedIcon: Icon(Icons.donut_large_rounded),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScreen(int index) => switch (index) {
    0 => HomeScreen(state: widget.state, onNavigate: _select),
    1 => TransactionsScreen(state: widget.state),
    2 => SmsAnalyzerScreen(state: widget.state),
    3 => ReportsScreen(state: widget.state),
    4 => SettingsScreen(state: widget.state),
    _ => const SizedBox.shrink(),
  };
}

class _ScanNavIcon extends StatelessWidget {
  const _ScanNavIcon({this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 30,
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : AppColors.mintPale,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.document_scanner_rounded,
        size: 19,
        color: selected ? AppColors.mint : AppColors.mintDark,
      ),
    );
  }
}
