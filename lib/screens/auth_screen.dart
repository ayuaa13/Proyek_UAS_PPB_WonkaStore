import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../viewmodels/store_view_model.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginKey = GlobalKey<FormState>();
  final _registerKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _loginEmail = TextEditingController(text: 'user@wonka.com');
  final _loginPassword = TextEditingController(text: 'user123');
  bool _registerMode = false;
  bool _hidePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final success = await context.read<StoreViewModel>().login(
      _loginEmail.text,
      _loginPassword.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!success) {
      showAppMessage(
        context,
        context.read<StoreViewModel>().errorMessage ?? 'Login gagal.',
        isError: true,
      );
    }
  }

  Future<void> _register() async {
    if (!_registerKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final success = await context.read<StoreViewModel>().register(
      _name.text,
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!success) {
      showAppMessage(
        context,
        context.read<StoreViewModel>().errorMessage ?? 'Pendaftaran gagal.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFBF7F0), Color(0xFFF0E7D9)],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Padding(
                  padding: EdgeInsets.all(wide ? 34 : 16),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 11, child: _brandPanel()),
                            const SizedBox(width: 28),
                            Expanded(flex: 9, child: _formPanel()),
                          ],
                        )
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              _mobileBrand(),
                              const SizedBox(height: 20),
                              _formPanel(),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _brandPanel() => Container(
    height: 690,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: WonkaTheme.chocolate,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/wonka_bar.png',
          fit: BoxFit.cover,
          opacity: const AlwaysStoppedAnimation(.19),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                WonkaTheme.chocolate.withValues(alpha: .30),
                WonkaTheme.chocolate.withValues(alpha: .94),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(42),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WonkaLogo(light: true),
              const Spacer(),
              const SoftBadge(
                'A LITTLE MAGIC IN EVERY BITE',
                color: Color(0xFF6B4B36),
                textColor: Color(0xFFFFE8BC),
              ),
              const SizedBox(height: 18),
              const Text(
                'Open the door\nto a sweeter world.',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 50,
                  color: Colors.white,
                  height: 1.08,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Temukan delapan kreasi cokelat istimewa dari dunia Wonka. Setiap rasa punya cerita, setiap gigitan punya keajaiban.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: WonkaTheme.gold,
                    size: 18,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'Crafted for curious souls',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .8),
                      letterSpacing: .5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: 100,
          right: 32,
          child: Icon(
            Icons.auto_awesome,
            color: Colors.white.withValues(alpha: .16),
            size: 76,
          ),
        ),
      ],
    ),
  );

  Widget _mobileBrand() => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 8),
    child: Column(
      children: [
        const WonkaLogo(),
        const SizedBox(height: 11),
        Text(
          'A little magic in every bite',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: WonkaTheme.cocoa,
            fontFamily: 'Georgia',
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    ),
  );

  Widget _formPanel() => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 490),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _registerMode ? 'Create your account' : 'Welcome back',
                style: const TextStyle(
                  fontSize: 27,
                  color: WonkaTheme.chocolate,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Georgia',
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _registerMode
                    ? 'Buat akun untuk mulai menjelajahi toko.'
                    : 'Masuk dan temukan cokelat favoritmu.',
                style: const TextStyle(color: WonkaTheme.muted),
              ),
              Consumer<StoreViewModel>(
                builder: (context, vm, _) => vm.errorMessage == null
                    ? const SizedBox.shrink()
                    : Container(
                        margin: const EdgeInsets.only(top: 14),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7E8E5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          vm.errorMessage!,
                          style: const TextStyle(
                            color: Color(0xFF9E4942),
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 23),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EEE6),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _modeButton(
                        'Masuk',
                        !_registerMode,
                        () => setState(() => _registerMode = false),
                      ),
                    ),
                    Expanded(
                      child: _modeButton(
                        'Daftar',
                        _registerMode,
                        () => setState(() => _registerMode = true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              if (_registerMode) _registerForm() else _loginForm(),
              const SizedBox(height: 17),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'AKUN DEMO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: WonkaTheme.gold,
                ),
              ),
              const SizedBox(height: 9),
              _demoAccount(
                'Admin',
                'admin@wonka.com',
                'admin123',
                Icons.admin_panel_settings_outlined,
              ),
              _demoAccount(
                'User',
                'user@wonka.com',
                'user123',
                Icons.person_outline,
              ),
              const SizedBox(height: 12),
              const Text(
                'Proyek akademik • Data disimpan pada perangkat/browser ini.',
                style: TextStyle(fontSize: 10, color: WonkaTheme.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _modeButton(String label, bool selected, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? WonkaTheme.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    const BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 7,
                      offset: Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? WonkaTheme.chocolate : WonkaTheme.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );

  Widget _loginForm() => Form(
    key: _loginKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Email',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: WonkaTheme.chocolate,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _loginEmail,
          style: const TextStyle(
            color: WonkaTheme.chocolate,
            fontWeight: FontWeight.w500,
          ),
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.mail_outline),
            hintText: 'nama@email.com',
          ),
          validator: (value) => value == null || !value.contains('@')
              ? 'Masukkan email yang valid.'
              : null,
        ),
        const SizedBox(height: 15),
        const Text(
          'Kata sandi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: WonkaTheme.chocolate,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _loginPassword,
          style: const TextStyle(
            color: WonkaTheme.chocolate,
            fontWeight: FontWeight.w500,
          ),
          obscureText: _hidePassword,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline),
            hintText: 'Kata sandi',
            suffixIcon: IconButton(
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) =>
              value == null || value.isEmpty ? 'Kata sandi wajib diisi.' : null,
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _busy ? null : _login,
          icon: _busy
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.login),
          label: Text(_busy ? 'Memproses...' : 'Masuk ke Wonka Store'),
        ),
      ],
    ),
  );

  Widget _registerForm() => Form(
    key: _registerKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Nama lengkap',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: WonkaTheme.chocolate,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _name,
          style: const TextStyle(
            color: WonkaTheme.chocolate,
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_outline),
            hintText: 'Nama lengkap',
          ),
          validator: (value) => value == null || value.trim().length < 3
              ? 'Nama minimal 3 karakter.'
              : null,
        ),
        const SizedBox(height: 14),
        const Text(
          'Email',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: WonkaTheme.chocolate,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _email,
          style: const TextStyle(
            color: WonkaTheme.chocolate,
            fontWeight: FontWeight.w500,
          ),
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.mail_outline),
            hintText: 'nama@email.com',
          ),
          validator: (value) => value == null || !value.contains('@')
              ? 'Masukkan email yang valid.'
              : null,
        ),
        const SizedBox(height: 14),
        const Text(
          'Kata sandi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: WonkaTheme.chocolate,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _password,
          style: const TextStyle(
            color: WonkaTheme.chocolate,
            fontWeight: FontWeight.w500,
          ),

          obscureText: _hidePassword,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.lock_outline),
            hintText: 'Minimal 6 karakter',
          ),
          validator: (value) => value == null || value.length < 6
              ? 'Kata sandi minimal 6 karakter.'
              : null,
        ),
        const SizedBox(height: 21),
        FilledButton.icon(
          onPressed: _busy ? null : _register,
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(_busy ? 'Memproses...' : 'Buat akun user'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pendaftaran mandiri hanya membuat role User. Role Admin disediakan oleh aplikasi demo.',
          style: TextStyle(fontSize: 11, color: WonkaTheme.muted, height: 1.4),
        ),
      ],
    ),
  );

  Widget _demoAccount(
    String role,
    String email,
    String password,
    IconData icon,
  ) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => setState(() {
      _loginEmail.text = email;
      _loginPassword.text = password;
      _registerMode = false;
    }),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: WonkaTheme.gold, size: 18),
          const SizedBox(width: 9),
          Text(
            role,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: WonkaTheme.chocolate,
            ),
          ),
          const Spacer(),
          Text(
            '$email  •  $password',
            style: const TextStyle(color: WonkaTheme.muted, fontSize: 10),
          ),
          const SizedBox(width: 5),
          const Icon(Icons.north_west, size: 13, color: WonkaTheme.muted),
        ],
      ),
    ),
  );
}
// updated
