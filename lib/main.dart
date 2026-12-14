import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'controllers/auth_controller.dart';
import 'controllers/theme_controller.dart';
import 'models/member_model.dart';
import 'views/dashboard_view.dart';
import 'views/login_view.dart';
import 'widgets/dialog_modal.dart';
import 'widgets/rp_theme.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final themeController = ThemeController();
  final authController = AuthController();

  await themeController.load();
  final savedMember = await authController.loadSavedSession();

  runApp(
    RockPizzaApp(
      themeController: themeController,
      initialMember: savedMember,
    ),
  );
}

class RockPizzaApp extends StatefulWidget {
  final ThemeController themeController;
  final MemberModel? initialMember;

  const RockPizzaApp({
    super.key,
    required this.themeController,
    this.initialMember,
  });

  @override
  State<RockPizzaApp> createState() => _RockPizzaAppState();
}

class _RockPizzaAppState extends State<RockPizzaApp> {
  final AuthController _authController = AuthController();
  MemberModel? _member;
  DialogConfig? _dialog;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _member = widget.initialMember;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
    _initApp();
  }

  Future<void> _initApp() async {
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 700));
    if (_member != null) {
      await Future.wait([
        minDelay,
        _syncSavedMember(_member!.idPelanggan).timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        ),
      ]);
    } else {
      await minDelay;
    }
    if (mounted) {
      setState(() => _showSplash = false);
    }
  }

  Future<void> _syncSavedMember(String idPelanggan) async {
    try {
      final fresh = await _authController.cariMember(idPelanggan);
      if (!mounted || _member?.idPelanggan != idPelanggan) return;

      if (fresh == null) {
        await _authController.clearSession();
        if (mounted) {
          setState(() => _member = null);
        }
      } else {
        await _authController.saveSession(fresh);
        if (mounted) {
          setState(() => _member = fresh);
        }
      }
    } catch (_) {
      // Tetap gunakan sesi lokal jika sedang offline / gagal konek sementara
    }
  }

  void _handleLoginSuccess(MemberModel member) {
    setState(() => _member = member);
    _authController.saveSession(member);
  }

  void _handleUpdateMember(MemberModel updated) {
    setState(() => _member = updated);
    _authController.saveSession(updated);
  }

  void _handleLogout() {
    setState(() => _member = null);
    _authController.clearSession();
  }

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
        final isDark = widget.themeController.darkMode;
        return MaterialApp(
          title: 'Aplikasi Rock Pizza',
          debugShowCheckedModeBanner: false,
          theme: buildRpTheme(false),
          darkTheme: buildRpTheme(true),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _showSplash
                ? _SplashScreen(
                    key: const ValueKey('splash'),
                    isDark: isDark,
                  )
                : Stack(
                    key: const ValueKey('app'),
                    children: [
                      if (_member == null)
                        LoginView(
                          themeController: widget.themeController,
                          onLoginSuccess: _handleLoginSuccess,
                        )
                      else
                        DashboardView(
                          member: _member!,
                          themeController: widget.themeController,
                          onUpdateMember: _handleUpdateMember,
                          onLogout: _handleLogout,
                          onShowAlert: _showAlert,
                        ),
                      DialogModal(
                        dialog: _dialog,
                        onClose: () => setState(() => _dialog = null),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  final bool isDark;

  const _SplashScreen({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? Colors.black : Colors.white,
        body: Center(
          child: Image.asset(
            'assets/logo.png',
            width: 150,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
