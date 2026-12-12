import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../models/member_model.dart';
import '../widgets/rp_icon.dart';
import '../widgets/rp_theme.dart';
import '../widgets/theme_toggle_button.dart';
import 'daftar_menu_view.dart';
import 'riwayat_pesanan_view.dart';
import 'riwayat_voucher_view.dart';
import 'tukar_poin_view.dart';

enum MemberTab {
  tukarPoin,
  riwayatVoucher,
  riwayatPesanan,
  daftarMenu,
}

class DashboardView extends StatefulWidget {
  final MemberModel member;
  final ThemeController themeController;
  final ValueChanged<MemberModel> onUpdateMember;
  final VoidCallback onLogout;
  final void Function(String title, String msg) onShowAlert;

  const DashboardView({
    super.key,
    required this.member,
    required this.themeController,
    required this.onUpdateMember,
    required this.onLogout,
    required this.onShowAlert,
  });

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  MemberTab? _activeTab;
  int _voucherRefreshToken = 0;

  static const _tabs = [
    (tab: MemberTab.tukarPoin, label: 'Tukar Poin', icon: 'GIFT'),
    (tab: MemberTab.riwayatVoucher, label: 'Riwayat Voucher', icon: 'TICKET'),
    (tab: MemberTab.riwayatPesanan, label: 'Riwayat Pesanan', icon: 'RECEIPT'),
    (tab: MemberTab.daftarMenu, label: 'Daftar Menu', icon: 'PIZZA'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = RpColors.of(context);
    final headerGradient = c.isDark
        ? const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF211410), Color(0xFF160D0A)],
          )
        : const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFD9321F), Color(0xFFB52212)],
          );

    final welcomeName = widget.member.nama.trim().isNotEmpty
        ? widget.member.nama.trim()
        : 'Pengguna';

    return Scaffold(
      backgroundColor: c.bg,
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: headerGradient,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFF8EE),
                        border: Border.all(
                          color: const Color(0xFFF7C644),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/logo.png',
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ROCK PIZZA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Member: ${widget.member.nama}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFDE3A7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ThemeToggleButton(
                      themeController: widget.themeController,
                      compact: true,
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: 'Logout',
                      child: Material(
                        color: c.isDark
                            ? const Color(0xFFD9321F)
                            : const Color(0xFF3D160A),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 1,
                          ),
                        ),
                        child: InkWell(
                          onTap: widget.onLogout,
                          customBorder: const CircleBorder(),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: RpIcon(
                                'LOGOUT',
                                size: 16,
                                color: Color(0xFFFFFDF9),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (_activeTab == null) _buildWelcomeScreen(c, welcomeName),
                Offstage(
                  offstage: _activeTab != MemberTab.tukarPoin,
                  child: TukarPoinView(
                    member: widget.member,
                    onMemberUpdated: (updated) {
                      widget.onUpdateMember(updated);
                    },
                    onVoucherCreated: () {
                      setState(() => _voucherRefreshToken++);
                    },
                    onShowAlert: widget.onShowAlert,
                  ),
                ),
                Offstage(
                  offstage: _activeTab != MemberTab.riwayatVoucher,
                  child: RiwayatVoucherView(
                    member: widget.member,
                    refreshToken: _voucherRefreshToken,
                    onShowAlert: widget.onShowAlert,
                  ),
                ),
                Offstage(
                  offstage: _activeTab != MemberTab.riwayatPesanan,
                  child: RiwayatPesananView(
                    member: widget.member,
                    onShowAlert: widget.onShowAlert,
                  ),
                ),
                Offstage(
                  offstage: _activeTab != MemberTab.daftarMenu,
                  child: DaftarMenuView(
                    onShowAlert: widget.onShowAlert,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.card,
              border: Border(top: BorderSide(color: c.border, width: 1)),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(61, 22, 10, 0.05),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: _tabs.map((item) {
                  final isActive = _activeTab == item.tab;
                  final fg = isActive
                      ? (c.isDark
                          ? const Color(0xFFF7C644)
                          : const Color(0xFFD9321F))
                      : c.muted;
                  return Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _activeTab = item.tab),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 54),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RpIcon(item.icon, size: 20, color: fg),
                              const SizedBox(height: 2),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isActive
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen(RpColors c, String welcomeName) {
    final hintBg = c.isDark ? const Color(0xFF2B221D) : const Color(0xFFEFE5D8);
    final hintBorder =
        c.isDark ? const Color(0xFF42332B) : const Color(0xFFDFCEB8);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFF8EE),
                  border: Border.all(
                    color: const Color(0xFFF7C644),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Image.asset(
                    'assets/logo.png',
                    width: 84,
                    height: 84,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: c.orangeBtnBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: c.orangeBtnBorder, width: 1),
                ),
                child: Text(
                  'ROCK PIZZA  •  MEMBER',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: c.orangeBtnText,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Selamat Datang, $welcomeName!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 16),
              Container(width: 200, height: 1, color: c.divider),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  'Selamat datang di layanan loyalitas Rock Pizza. Silakan pilih menu di bawah untuk menukar poin, melihat riwayat voucher, atau mengecek pesanan Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: c.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: hintBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: hintBorder, width: 1),
                ),
                child: Text(
                  'Pilih menu pada navigasi di bawah untuk memulai',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: c.label,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
