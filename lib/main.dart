import 'package:flutter/material.dart';
import 'controllers/theme_controller.dart';
import 'models/member_model.dart';
import 'views/dashboard_view.dart';
import 'views/login_view.dart';
import 'widgets/dialog_modal.dart';
import 'widgets/rp_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeController = ThemeController();
  await themeController.load();
  runApp(RockPizzaApp(themeController: themeController));
}

class RockPizzaApp extends StatefulWidget {
  final ThemeController themeController;

  const RockPizzaApp({
    super.key,
    required this.themeController,
  });

  @override
  State<RockPizzaApp> createState() => _RockPizzaAppState();
}

class _RockPizzaAppState extends State<RockPizzaApp> {
  MemberModel? _member;
  DialogConfig? _dialog;

  void _showAlert(String title, String msg) {
    setState(() {
      _dialog = DialogConfig(title: title, badgeText: msg);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Aplikasi Rock Pizza',
          debugShowCheckedModeBanner: false,
          theme: buildRpTheme(false),
          darkTheme: buildRpTheme(true),
          themeMode: widget.themeController.darkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: Stack(
            children: [
              if (_member == null)
                LoginView(
                  themeController: widget.themeController,
                  onLoginSuccess: (m) => setState(() => _member = m),
                )
              else
                DashboardView(
                  member: _member!,
                  themeController: widget.themeController,
                  onUpdateMember: (updated) =>
                      setState(() => _member = updated),
                  onLogout: () => setState(() => _member = null),
                  onShowAlert: _showAlert,
                ),
              DialogModal(
                dialog: _dialog,
                onClose: () => setState(() => _dialog = null),
              ),
            ],
          ),
        );
      },
    );
  }
}
