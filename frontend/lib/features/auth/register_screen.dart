import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';
import 'auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isBusinessAccount = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  int _currentStep = 0; // 0 = account info, 1 = business survey
  String _selectedBusinessType = 'RESTAURANT';
  String _selectedCity = 'Бишкек';
  String _phonePrefix = '+996';

  final List<Map<String, dynamic>> _businessTypes = [
    {'type': 'RESTAURANT', 'icon': Icons.restaurant_rounded, 'label': 'Ресторан / Кафе', 'desc': 'Бронь столов, меню, схема зала', 'color': const Color(0xFFE63E6D)},
    {'type': 'CINEMA', 'icon': Icons.movie_rounded, 'label': 'Кинотеатр', 'desc': 'Сеансы, залы, билеты, трейлеры', 'color': const Color(0xFF6366F1)},
    {'type': 'HOTEL', 'icon': Icons.hotel_rounded, 'label': 'Отель / Гостиница', 'desc': 'Номера, даты, календарь занятости', 'color': const Color(0xFF0EA5E9)},
    {'type': 'EVENT', 'icon': Icons.celebration_rounded, 'label': 'Концерт / Клуб', 'desc': 'Мероприятия, билеты, гостевые списки', 'color': const Color(0xFFF59E0B)},
  ];

  final List<String> _cities = ['Бишкек', 'Алматы', 'Ташкент', 'Дубай', 'Астана', 'Москва', 'Санкт-Петербург'];
  final List<Map<String, String>> _phonePrefixes = [
    {'+996': '🇰🇬 +996'},
    {'+7': '🇷🇺 +7'},
    {'+998': '🇺🇿 +998'},
    {'+971': '🇦🇪 +971'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 600;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0A1A),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 20 : 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                // Logo
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFE63E6D), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text('BRON', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4)),
                ]),
                const SizedBox(height: 32),

                // Step Indicator
                if (_isBusinessAccount) ...[
                  Row(
                    children: [
                      _buildStepDot(0, 'Аккаунт'),
                      Expanded(child: Container(height: 2, color: _currentStep >= 1 ? const Color(0xFFE63E6D) : Colors.white24)),
                      _buildStepDot(1, 'Бизнес'),
                    ],
                  ),
                  const SizedBox(height: 28),
                ],

                // Card
                Container(
                  padding: EdgeInsets.all(isMobile ? 24 : 32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1230),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                    boxShadow: [BoxShadow(color: const Color(0xFFE63E6D).withOpacity(0.08), blurRadius: 40, offset: const Offset(0, 10))],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
                  ),
                ),

                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Уже есть аккаунт? Войти', style: TextStyle(color: Color(0xFFE63E6D), fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepDot(int step, String label) {
    final active = _currentStep >= step;
    return Column(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? const Color(0xFFE63E6D) : Colors.white12,
            border: Border.all(color: active ? const Color(0xFFE63E6D) : Colors.white24, width: 2),
          ),
          child: Center(child: Text('${step + 1}', style: TextStyle(color: active ? Colors.white : Colors.white38, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: active ? Colors.white70 : Colors.white30, fontSize: 11)),
      ],
    );
  }

  // ── STEP 1: Account Info ──────────────────────────────────────────────────
  Widget _buildStep1() {
    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Создать аккаунт', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 6),
        Text(
          _isBusinessAccount ? 'Зарегистрируйте свой бизнес на платформе' : 'Найти и забронировать лучшие места в городе',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white38, fontSize: 13),
        ),
        const SizedBox(height: 24),

        // Account Type Toggle
        Container(
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              _buildToggle('Я Клиент', Icons.person_rounded, false),
              _buildToggle('Я Бизнес', Icons.store_rounded, true),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Name
        _buildInput(_nameController, _isBusinessAccount ? 'Ваше имя (Владелец)' : 'Ваше имя', Icons.person_outline_rounded),
        const SizedBox(height: 14),

        // Email
        _buildInput(_emailController, 'Email', Icons.email_outlined),
        const SizedBox(height: 14),

        // Phone
        Row(
          children: [
            // Country code
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _phonePrefix,
                  dropdownColor: const Color(0xFF1A1230),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  items: _phonePrefixes.map((m) {
                    final key = m.keys.first;
                    return DropdownMenuItem(value: key, child: Text(m[key]!));
                  }).toList(),
                  onChanged: (v) => setState(() => _phonePrefix = v!),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _buildInput(_phoneController, 'Телефон', Icons.phone_outlined, keyboardType: TextInputType.phone)),
          ],
        ),
        const SizedBox(height: 14),

        // Password
        _buildInput(_passwordController, 'Пароль', Icons.lock_outline_rounded, obscure: _obscurePassword, toggleObscure: () => setState(() => _obscurePassword = !_obscurePassword)),
        const SizedBox(height: 14),

        // Confirm Password
        _buildInput(_confirmPasswordController, 'Повторите пароль', Icons.lock_rounded, obscure: _obscureConfirm, toggleObscure: () => setState(() => _obscureConfirm = !_obscureConfirm)),
        const SizedBox(height: 24),

        // Next / Register button
        Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return ElevatedButton(
              onPressed: () => _isBusinessAccount ? _goToStep2() : _register(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                _isBusinessAccount ? 'ДАЛЕЕ →' : 'ЗАРЕГИСТРИРОВАТЬСЯ',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            );
          },
        ),
      ],
    );
  }

  // ── STEP 2: Business Survey ───────────────────────────────────────────────
  Widget _buildStep2() {
    return Column(
      key: const ValueKey('step2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _currentStep = 0),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white54),
            ),
            const Expanded(
              child: Text('Расскажите о бизнесе', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 6),
        const Text('Мы настроим дашборд под ваш тип деятельности', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 13)),
        const SizedBox(height: 24),

        // Business Type Cards
        ...(_businessTypes.map((bt) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            onTap: () => setState(() => _selectedBusinessType = bt['type']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _selectedBusinessType == bt['type']
                  ? (bt['color'] as Color).withOpacity(0.15)
                  : Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedBusinessType == bt['type']
                    ? (bt['color'] as Color)
                    : Colors.white10,
                  width: _selectedBusinessType == bt['type'] ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (bt['color'] as Color).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(bt['icon'] as IconData, color: bt['color'] as Color, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bt['label'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(bt['desc'] as String, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  )),
                  if (_selectedBusinessType == bt['type'])
                    Icon(Icons.check_circle_rounded, color: bt['color'] as Color, size: 24),
                ],
              ),
            ),
          ),
        ))),

        const SizedBox(height: 16),

        // Business Name
        _buildInput(_businessNameController, 'Название заведения', Icons.store_mall_directory_rounded),
        const SizedBox(height: 14),

        // City Dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCity,
              isExpanded: true,
              dropdownColor: const Color(0xFF1A1230),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white38),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: _cities.map((c) => DropdownMenuItem(value: c, child: Row(
                children: [
                  const Icon(Icons.location_city_rounded, color: Color(0xFFE63E6D), size: 18),
                  const SizedBox(width: 10),
                  Text(c),
                ],
              ))).toList(),
              onChanged: (v) => setState(() => _selectedCity = v!),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Address
        _buildInput(_addressController, 'Адрес', Icons.location_on_outlined),
        const SizedBox(height: 24),

        // Register Button
        Consumer<AuthProvider>(
          builder: (context, auth, _) {
            return ElevatedButton(
              onPressed: () => _register(auth),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('СОЗДАТЬ БИЗНЕС 🚀', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1)),
            );
          },
        ),
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _buildToggle(String label, IconData icon, bool isBusiness) {
    final active = _isBusinessAccount == isBusiness;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _isBusinessAccount = isBusiness;
          if (!isBusiness) _currentStep = 0;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE63E6D) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: active ? Colors.white : Colors.white38),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: active ? Colors.white : Colors.white38, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label, IconData icon, {bool obscure = false, VoidCallback? toggleObscure, TextInputType? keyboardType}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: const Color(0xFFE63E6D), size: 20),
        suffixIcon: toggleObscure != null
          ? IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white24, size: 20), onPressed: toggleObscure)
          : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE63E6D))),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  void _goToStep2() {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('Заполните все поля');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Пароли не совпадают');
      return;
    }
    setState(() => _currentStep = 1);
  }

  Future<void> _register(AuthProvider auth) async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      _showError('Заполните все обязательные поля');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Пароли не совпадают');
      return;
    }

    final success = await auth.register(
      name: name,
      email: email,
      password: pass,
      isBusiness: _isBusinessAccount,
    );

    if (success && mounted) {
      final prefs = await SharedPreferences.getInstance();
      if (_isBusinessAccount) {
        await ApiClient.setRole('BUSINESS');
        await prefs.setString('business_type', _selectedBusinessType);
        await prefs.setString('business_city', _selectedCity);
      } else {
        await ApiClient.setRole('USER');
      }

      if (mounted) {
        if (_isBusinessAccount) {
          switch (_selectedBusinessType) {
            case 'RESTAURANT': context.go('/dashboard/restaurant'); break;
            case 'CINEMA': context.go('/dashboard/cinema'); break;
            case 'HOTEL': context.go('/dashboard/hotel'); break;
            case 'EVENT': context.go('/dashboard/event'); break;
            default: context.go('/dashboard');
          }
        } else {
          context.go('/');
        }
      }
    } else if (mounted) {
      _showError(auth.lastError ?? 'Ошибка регистрации. Проверьте данные.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }
}
