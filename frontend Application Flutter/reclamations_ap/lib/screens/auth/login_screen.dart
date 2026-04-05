import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../main.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _auth = AuthService();

  // Login
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  bool _loginLoading = false;
  String? _loginError;
  bool _obscurePw = true;

  // Register
  final _rFnCtrl = TextEditingController();
  final _rLnCtrl = TextEditingController();
  final _rUnCtrl = TextEditingController();
  final _rEmCtrl = TextEditingController();
  final _rPhCtrl = TextEditingController();
  final _rPwCtrl = TextEditingController();
  bool _regLoading = false;
  String? _regError;
  bool _obscureRegPw = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    _rFnCtrl.dispose();
    _rLnCtrl.dispose();
    _rUnCtrl.dispose();
    _rEmCtrl.dispose();
    _rPhCtrl.dispose();
    _rPwCtrl.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    if (_emailCtrl.text.trim().isEmpty || _pwCtrl.text.isEmpty) {
      setState(() => _loginError = 'Remplissez tous les champs.');
      return;
    }
    setState(() {
      _loginLoading = true;
      _loginError = null;
    });
    final res = await _auth.login(_emailCtrl.text.trim(), _pwCtrl.text);
    if (!mounted) return;
    setState(() => _loginLoading = false);
    if (res['success'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      setState(() => _loginError = res['message']);
    }
  }

  Future<void> _doRegister() async {
    if (_rFnCtrl.text.trim().isEmpty ||
        _rLnCtrl.text.trim().isEmpty ||
        _rUnCtrl.text.trim().isEmpty ||
        _rEmCtrl.text.trim().isEmpty ||
        _rPwCtrl.text.isEmpty) {
      setState(() => _regError = 'Remplissez tous les champs obligatoires.');
      return;
    }
    setState(() {
      _regLoading = true;
      _regError = null;
    });
    final res = await _auth.register(
      firstName: _rFnCtrl.text.trim(),
      lastName: _rLnCtrl.text.trim(),
      username: _rUnCtrl.text.trim(),
      email: _rEmCtrl.text.trim(),
      password: _rPwCtrl.text,
      telephone: _rPhCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _regLoading = false);
    if (res['success'] == true) {
      _tab.animateTo(0);
      _emailCtrl.text = _rEmCtrl.text;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte créé ! Connectez-vous.'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else {
      setState(() => _regError = res['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ── Panneau gauche (desktop) ──
          if (MediaQuery.of(context).size.width > 800)
            Expanded(
              flex: 5,
              child: Container(
                color: AppColors.dark,
                child: Stack(
                  children: [
                    Positioned(
                      top: -80,
                      right: -80,
                      child: Container(
                        width: 360,
                        height: 360,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(.08),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -40,
                      left: -40,
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(.05),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.shield_outlined,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Réclamations MJL',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Ministère de la Justice',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(.35),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            'Gérez vos\nréclamations\nen toute sérénité.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(.9),
                              fontSize: 34,
                              fontWeight: FontWeight.w300,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Plateforme centralisée de gestion des\ntickets et réclamations.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(.4),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 40),
                          ...[
                            'Suivi en temps réel de vos tickets',
                            'Gestion des rôles et permissions',
                            'Tableaux de bord et statistiques',
                          ].map(
                            (f) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    f,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(.55),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Panneau droit : formulaire ──
          Expanded(
            flex: 6,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bienvenue',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Connectez-vous ou créez votre compte.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textLight,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Tab switcher
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(3),
                          child: Row(
                            children: [
                              _TabBtn(
                                'Connexion',
                                _tab.index == 0,
                                () => _tab.animateTo(0),
                              ),
                              _TabBtn(
                                'Inscription',
                                _tab.index == 1,
                                () => _tab.animateTo(1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Formulaires
                        [_buildLogin(), _buildRegister()][_tab.index],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Formulaire connexion ──────────────────────────
  Widget _buildLogin() {
    return Column(
      children: [
        if (_loginError != null) _ErrorBox(_loginError!),
        _Field(
          'Email',
          _emailCtrl,
          hint: 'votre@email.com',
          type: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        _PasswordField(
          'Mot de passe',
          _pwCtrl,
          obscure: _obscurePw,
          toggle: () => setState(() => _obscurePw = !_obscurePw),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _loginLoading ? null : _doLogin,
            child: _loginLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Se connecter'),
          ),
        ),
      ],
    );
  }

  // ── Formulaire inscription ────────────────────────
  Widget _buildRegister() {
    return Column(
      children: [
        if (_regError != null) _ErrorBox(_regError!),
        Row(
          children: [
            Expanded(child: _Field('Prénom *', _rFnCtrl, hint: 'Jean')),
            const SizedBox(width: 12),
            Expanded(child: _Field('Nom *', _rLnCtrl, hint: 'Dupont')),
          ],
        ),
        const SizedBox(height: 14),
        _Field("Nom d'utilisateur *", _rUnCtrl, hint: 'jeandupont'),
        const SizedBox(height: 14),
        _Field(
          'Email *',
          _rEmCtrl,
          hint: 'votre@email.com',
          type: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        _Field(
          'Téléphone',
          _rPhCtrl,
          hint: '+228 00 00 00 00',
          type: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        _PasswordField(
          'Mot de passe *',
          _rPwCtrl,
          obscure: _obscureRegPw,
          toggle: () => setState(() => _obscureRegPw = !_obscureRegPw),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _regLoading ? null : _doRegister,
            child: _regLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text("Créer mon compte"),
          ),
        ),
      ],
    );
  }
}

// ── Widgets locaux ─────────────────────────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn(this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(.08),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: active ? AppColors.text : AppColors.textLight,
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;
  const _Field(
    this.label,
    this.ctrl, {
    this.hint = '',
    this.type = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool obscure;
  final VoidCallback toggle;
  const _PasswordField(
    this.label,
    this.ctrl, {
    required this.obscure,
    required this.toggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: '••••••••',
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            size: 20,
            color: AppColors.textLight,
          ),
          onPressed: toggle,
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
