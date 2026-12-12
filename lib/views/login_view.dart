import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../models/member_model.dart';
import '../utils/format.dart';
import '../widgets/member_id_input.dart';
import '../widgets/password_input.dart';
import '../widgets/rp_icon.dart';
import '../widgets/rp_theme.dart';
import '../widgets/theme_toggle_button.dart';

class LoginView extends StatefulWidget {
  final ThemeController themeController;
  final ValueChanged<MemberModel> onLoginSuccess;

  const LoginView({
    super.key,
    required this.themeController,
    required this.onLoginSuccess,
  });

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController _authController = AuthController();

  bool _showForm = false;
  bool _isRegisterMode = false;
  bool _submitting = false;
  int _passwordResetSignal = 0;
  StatusState? _status;

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  final FocusNode _memberIdFocus = FocusNode();
  final FocusNode _namaFocus = FocusNode();

  @override
  void dispose() {
    _idController.dispose();
    _namaController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _memberIdFocus.dispose();
    _namaFocus.dispose();
    super.dispose();
  }

  void _focusField(FocusNode node,
      {bool moveCaretToEnd = false, TextEditingController? ctrl}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      node.requestFocus();
      if (moveCaretToEnd && ctrl != null) {
        ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
      }
    });
  }

  void _clearFields() {
    _idController.text = kMemberPrefix;
    _namaController.clear();
    _passwordController.clear();
    _confirmController.clear();
  }

  void _openLoginForm() {
    setState(() {
      _showForm = true;
      _isRegisterMode = false;
      _status = null;
      _passwordResetSignal++;
      _clearFields();
    });
    _focusField(_memberIdFocus, moveCaretToEnd: true, ctrl: _idController);
  }

  void _handleBack() {
    if (_isRegisterMode) {
      _openLoginForm();
      return;
    }
    setState(() {
      _showForm = false;
      _status = null;
      _passwordResetSignal++;
      _idController.clear();
      _namaController.clear();
      _passwordController.clear();
      _confirmController.clear();
    });
  }

  Future<void> _handleToggleMode() async {
    final nextReg = !_isRegisterMode;
    if (!nextReg) {
      _openLoginForm();
      return;
    }

    setState(() {
      _isRegisterMode = true;
      _status = null;
      _passwordResetSignal++;
      _clearFields();
    });
    _focusField(_namaFocus);

    try {
      final nextId = await _authController.generateMemberId();
      if (mounted && _isRegisterMode) {
        _idController.text = nextId;
      }
    } catch (_) {
      if (mounted && _isRegisterMode) {
        _idController.text = 'MBR-0001';
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (_submitting) return;
    final cleanUser = _idController.text.trim();
    final cleanPass = _passwordController.text.trim();

    if (!isValidMemberId(cleanUser)) {
      setState(() {
        _status = const StatusState(
          kind: StatusKind.error,
          text: 'Masukkan 4 angka ID Member setelah MBR- (contoh: MBR-0001)!',
        );
      });
      _focusField(_memberIdFocus, moveCaretToEnd: true, ctrl: _idController);
      return;
    }

    if (cleanUser.isEmpty || cleanPass.isEmpty) {
      setState(() {
        _status = const StatusState(
          kind: StatusKind.error,
          text: 'ID/Username dan Password wajib diisi!',
        );
      });
      return;
    }

    setState(() {
      _submitting = true;
      _status = null;
    });

    try {
      if (_isRegisterMode) {
        final cleanNama = _namaController.text.trim();
        final cleanConfirm = _confirmController.text.trim();

        if (cleanNama.isEmpty || cleanConfirm.isEmpty) {
          setState(() {
            _status = const StatusState(
              kind: StatusKind.error,
              text: 'Nama Member dan Konfirmasi Password wajib diisi!',
            );
          });
          return;
        }
        if (cleanPass != cleanConfirm) {
          setState(() {
            _status = const StatusState(
              kind: StatusKind.error,
              text: 'Konfirmasi password member tidak cocok!',
            );
          });
          return;
        }

        final finalId = await _authController.registerMember(
          idPelanggan: cleanUser,
          namaMember: cleanNama,
          password: cleanPass,
          confirmPassword: cleanConfirm,
        );

        if (!mounted) return;
        setState(() {
          _isRegisterMode = false;
          _clearFields();
          _idController.text = finalId;
          _passwordResetSignal++;
          _status = StatusState(
            kind: StatusKind.success,
            text:
                'Member berhasil terdaftar dengan ID: $finalId! Silakan Sign In',
          );
        });
        _focusField(_memberIdFocus, moveCaretToEnd: true, ctrl: _idController);
        return;
      }

      final member = await _authController.loginMember(cleanUser, cleanPass);
      if (!mounted) return;
      widget.onLoginSuccess(member);
    } catch (err) {
      if (!mounted) return;
      final msg = err.toString().replaceFirst('Exception: ', '');
      setState(() {
        _status = StatusState(kind: StatusKind.error, text: msg);
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final brandGradient = c.isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9E2113), Color(0xFF63180D), Color(0xFF361008)],
            stops: [0.0, 0.58, 1.0],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9321F), Color(0xFF961E11), Color(0xFF541B0D)],
            stops: [0.0, 0.58, 1.0],
          );

    return Scaffold(
      backgroundColor: c.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: BoxDecoration(gradient: brandGradient),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 24,
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 82,
                              height: 82,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFFF8EE),
                                border: Border.all(
                                  color: const Color(0xFFF7C644),
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/logo.png',
                                  width: 58,
                                  height: 58,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'ROCK PIZZA',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: Color(0xFFFFFDF9),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Point of Sale & Member Loyalty System',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFDE3A7),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: 160,
                              height: 1,
                              color: const Color(0xFFFDE3A7)
                                  .withValues(alpha: 0.35),
                            ),
                            const SizedBox(height: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 290),
                              child: const Text(
                                'Seluruh kebutuhan restoran dalam satu aplikasi. Mudah digunakan, cepat, dan efisien',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: Color(0xFFFCECDD),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: ThemeToggleButton(
                                  themeController: widget.themeController,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _showForm
                                  ? _buildFormCard(c)
                                  : _buildWelcomeCard(c),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard(RpColors c) {
    final btnBg = c.isDark ? const Color(0xFF311B18) : const Color(0xFFFFF3EF);
    final btnBorder =
        c.isDark ? const Color(0xFF6B2C24) : const Color(0xFFF4BFB5);
    final iconBg = c.isDark ? const Color(0xFF4D241E) : const Color(0xFFFDE0D8);
    final iconBorder =
        c.isDark ? const Color(0xFF8C3B30) : const Color(0xFFF4BFB5);
    final iconColor =
        c.isDark ? const Color(0xFFFF9E8F) : const Color(0xFFC92A18);
    final titleColor =
        c.isDark ? const Color(0xFFFF9585) : const Color(0xFFB52616);
    final subColor =
        c.isDark ? const Color(0xFFE0B4AC) : const Color(0xFF7F261A);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: c.isDark
                ? const Color.fromRGBO(0, 0, 0, 0.42)
                : const Color.fromRGBO(61, 22, 10, 0.10),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Selamat Datang',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Silakan masuk menggunakan akun Member Anda',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 20),
          Material(
            color: btnBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: btnBorder, width: 1.5),
            ),
            child: InkWell(
              onTap: _openLoginForm,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 66),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: iconBorder, width: 1),
                        ),
                        child: Center(
                          child: RpIcon('USER', size: 20, color: iconColor),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masuk sebagai Member',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Cek poin aktif, tukar voucher & riwayat pesanan',
                              style: TextStyle(
                                fontSize: 11,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      RpIcon('CHEVRON_RIGHT', size: 20, color: titleColor),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'By Ivan, Billy & Rocky',
            style: TextStyle(fontSize: 11.5, color: c.subtle),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(RpColors c) {
    final formTitle = _isRegisterMode ? 'DAFTAR MEMBER BARU' : 'LOGIN MEMBER';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: c.isDark
                ? const Color.fromRGBO(0, 0, 0, 0.42)
                : const Color.fromRGBO(61, 22, 10, 0.10),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                height: 36,
                child: OutlinedButton.icon(
                  onPressed: _handleBack,
                  icon: RpIcon('ARROW_BACK', size: 14, color: c.secBtnText),
                  label: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.secBtnBg,
                    foregroundColor: c.secBtnText,
                    side: BorderSide(color: c.secBtnBorder, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  formTitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: c.ink,
                  ),
                ),
              ),
              const SizedBox(width: 72),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: 14),
          if (_isRegisterMode) ...[
            Text(
              'Nama Pelanggan:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: c.label,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _namaController,
              focusNode: _namaFocus,
              style: TextStyle(fontSize: 15, color: c.ink),
              decoration: c.inputDecoration(hintText: 'Masukkan nama lengkap'),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            'ID Member:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: c.label,
            ),
          ),
          const SizedBox(height: 6),
          if (!_isRegisterMode)
            MemberIdInput(
              controller: _idController,
              focusNode: _memberIdFocus,
              placeholder: 'MBR-0001',
              onSubmitted: _handleSubmit,
            )
          else
            TextField(
              controller: _idController,
              readOnly: true,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: c.readonlyText,
              ),
              decoration: c.inputDecoration(
                hintText: 'MBR-0001',
                readOnly: true,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Password:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: c.label,
            ),
          ),
          const SizedBox(height: 6),
          PasswordInput(
            controller: _passwordController,
            placeholder: 'Masukkan password',
            resetSignal: _passwordResetSignal,
            onSubmitted: _isRegisterMode ? null : _handleSubmit,
          ),
          if (_isRegisterMode) ...[
            const SizedBox(height: 10),
            Text(
              'Konfirmasi:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: c.label,
              ),
            ),
            const SizedBox(height: 6),
            PasswordInput(
              controller: _confirmController,
              placeholder: 'Ulangi password',
              resetSignal: _passwordResetSignal,
              onSubmitted: _handleSubmit,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: _submitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _submitting
                    ? 'Memproses...'
                    : (_isRegisterMode ? 'Daftar Sekarang' : 'Sign In'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                _isRegisterMode
                    ? 'Sudah terdaftar sebagai member?'
                    : 'Belum terdaftar sebagai member?',
                style: TextStyle(fontSize: 11.5, color: c.subtle),
              ),
              GestureDetector(
                onTap: _handleToggleMode,
                child: Text(
                  _isRegisterMode ? 'Login disini!' : 'Daftar disini!',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: c.isDark
                        ? const Color(0xFFF7C644)
                        : const Color(0xFFD9321F),
                  ),
                ),
              ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 14),
            Center(
              child: StatusMessage(
                status: _status,
                center: true,
                textAlign: TextAlign.center,
                fontSize: 11.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
