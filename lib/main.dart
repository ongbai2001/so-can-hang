import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'state/ledger_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SoCanHangApp());
}

class SoCanHangApp extends StatefulWidget {
  const SoCanHangApp({super.key, this.controller});

  final LedgerController? controller;

  @override
  State<SoCanHangApp> createState() => _SoCanHangAppState();
}

class _SoCanHangAppState extends State<SoCanHangApp> {
  late final LedgerController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? LedgerController();
    if (_ownsController) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sổ Cân Hàng',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: HomeShell(controller: _controller),
    );
  }
}
