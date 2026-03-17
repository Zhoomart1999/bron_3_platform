import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/app_config_provider.dart';
import '../../core/translations.dart';

// ─── Plan model ───
enum _Plan { basic, pro, premium }

extension _PlanExt on _Plan {
  String get label => ['Базовый', 'Про', 'Премиум'][index];
  Color get color => [const Color(0xFF3B82F6), const Color(0xFF10B981), const Color(0xFFE63E6D)][index];
  bool canAccess(_Plan required) => index >= required.index;
}

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});
  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  // Mock current plan — in real app this comes from backend
  _Plan _currentPlan = _Plan.pro;

  final _nameCtrl = TextEditingController(text: 'Мой Ресторан');
  final _descCtrl = TextEditingController(text: 'Уютное место в центре города. Авторская кухня и тёплая атмосфера.');
  final _addressCtrl = TextEditingController(text: 'г. Бишкек, ул. Манаса, 10');
  final _phoneCtrl = TextEditingController(text: '+996 700 000 000');
  final _instagramCtrl = TextEditingController(text: '@myrestaurant');
  final _deposit500Ctrl = TextEditingController(text: '500');
  final _minGuestsCtrl = TextEditingController(text: '1');
  final _maxGuestsCtrl = TextEditingController(text: '20');

  bool _isSaving = false;
  bool _depositEnabled = true;
  bool _autoConfirm = false;
  bool _showReviews = true;
  bool _showMenu = true;
  bool _showHallMap = true;
  bool _showRepertoire = true;
  bool _showAmenities = true;
  Color _brandColor = const Color(0xFFE63E6D);
  String? _selectedTheme = 'Светлая';
  String _selectedType = 'Ресторан';
  String? _businessId;
  String? _slug;

  final List<String> _businessTypes = ['Ресторан', 'Кафе', 'Бар', 'Ночной клуб', 'Отель', 'Бизнес-центр', 'Кинотеатр', 'Спортивный зал'];
  final List<String> _themes = ['Светлая', 'Тёмная', 'Автоматически'];
  
  String? _bannerUrl;
  String? _avatarUrl;
  bool _isUploadingBanner = false;
  bool _isUploadingAvatar = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCurrentBusiness();
  }

  Future<void> _loadCurrentBusiness() async {
    try {
      final res = await ApiClient.instance.get('/business/my');
      final data = res.data as Map<String, dynamic>?;
      if (data != null && mounted) {
        _businessId = data['id'] as String?;
        _slug = data['slug'] as String?;
        setState(() {
          _nameCtrl.text = data['name'] ?? '';
          _descCtrl.text = data['description'] ?? '';
          _addressCtrl.text = data['address'] ?? '';
          _selectedType = data['category'] ?? 'Ресторан';
          _avatarUrl = data['image'];
          _bannerUrl = data['gallery'];
        });
      }
    } catch (e) { debugPrint('Load business error: $e'); }
  }

  Future<void> _saveSettings() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final id = _businessId ?? await ApiClient.getBusinessId();
      if (id != null && id.isNotEmpty) {
        await ApiClient.instance.patch('/business/$id', data: {
          'name': _nameCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'address': _addressCtrl.text.trim(),
          'category': _selectedType,
          'image': _avatarUrl,
          'gallery': _bannerUrl,
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Настройки сохранены!')]),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      } else {
        // No business ID — show local save success
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Сохранено локально (войдите как бизнес для синхронизации)'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [const Icon(Icons.error_rounded, color: Colors.white), const SizedBox(width: 8), Text('Ошибка: $e')]),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _instagramCtrl.dispose();
    _deposit500Ctrl.dispose();
    _minGuestsCtrl.dispose();
    _maxGuestsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Row(
        children: [
          // Dark Sidebar
          Container(
            width: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Reserve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Seat.kg', style: TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 16)),
                      ]),
                    ],
                  ),
                ),
                // Current plan badge
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _currentPlan.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _currentPlan.color.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.diamond_rounded, color: _currentPlan.color, size: 16),
                        const SizedBox(width: 8),
                        Text('Тариф: ${_currentPlan.label}', style: TextStyle(color: _currentPlan.color, fontWeight: FontWeight.bold, fontSize: 13)),
                      ]),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => context.go('/dashboard/plans'),
                        child: Text('Улучшить тариф →', style: TextStyle(color: _currentPlan.color.withOpacity(0.8), fontSize: 11, decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                      child: const Row(children: [
                        Icon(Icons.arrow_back_rounded, color: Color(0xFF8899BB), size: 18),
                        SizedBox(width: 10),
                        Text('Назад', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                  color: Colors.white,
                  child: Row(
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Настройки Мини-сайта', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                          SizedBox(height: 4),
                          Text('Настройте внешний вид и функции вашего публичного сайта', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                        ],
                      ),
                      const Spacer(),
                      // Preview button
                      OutlinedButton.icon(
                        onPressed: () {
                          if (_slug != null) {
                            context.push('/business/$_slug');
                          } else {
                            context.go('/business/my-restaurant');
                          }
                        },
                        icon: const Icon(Icons.open_in_new_rounded, size: 16, color: Color(0xFFE63E6D)),
                        label: const Text('Предпросмотр', style: TextStyle(color: Color(0xFFE63E6D))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE63E6D)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _save,
                        icon: _isSaving
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.save_rounded, size: 16),
                        label: const Text('Сохранить', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE63E6D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),

                // Settings Body
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 800;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isWide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildMainSettings()),
                                  const SizedBox(width: 24),
                                  SizedBox(width: 320, child: _buildSideSettings()),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  _buildMainSettings(),
                                  const SizedBox(height: 24),
                                  _buildSideSettings(),
                                ],
                              ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      );
                    }
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section: Фото и брендинг ──
        _buildSection(
          icon: Icons.photo_camera_rounded,
          title: 'Фото и Брендинг',
          plan: _Plan.basic,
          children: [
            // Cover photo (banner)
            GestureDetector(
              onTap: () async {
                final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  setState(() => _isUploadingBanner = true);
                  final url = await ApiClient.instance.uploadFile(image.path);
                  setState(() {
                    if (url != null) _bannerUrl = url;
                    _isUploadingBanner = false;
                  });
                }
              },
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(14),
                  image: _bannerUrl != null 
                      ? DecorationImage(image: NetworkImage(ApiClient.dio.options.baseUrl + _bannerUrl!), fit: BoxFit.cover) 
                      : null,
                  border: Border.all(color: Colors.grey.shade200, width: 1.5),
                ),
                child: Stack(
                  children: [
                    if (_bannerUrl == null)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _isUploadingBanner 
                                ? const CircularProgressIndicator(color: Color(0xFFE63E6D))
                                : Icon(Icons.panorama_rounded, size: 28, color: const Color(0xFFE63E6D).withOpacity(0.6)),
                            const SizedBox(height: 8),
                            Text(_isUploadingBanner ? 'Загрузка...' : 'Обложка профиля (1600x900)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A2E))),
                          ],
                        ),
                      ),
                    if (_bannerUrl != null)
                      Positioned(
                        right: 12, top: 12,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              // Avatar (logo)
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setState(() => _isUploadingAvatar = true);
                      final url = await ApiClient.instance.uploadFile(image.path);
                      setState(() {
                        if (url != null) _avatarUrl = url;
                        _isUploadingAvatar = false;
                      });
                    }
                  },
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(14),
                      image: _avatarUrl != null 
                          ? DecorationImage(image: NetworkImage(ApiClient.dio.options.baseUrl + _avatarUrl!), fit: BoxFit.cover) 
                          : null,
                      border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    ),
                    child: Stack(
                      children: [
                        if (_avatarUrl == null)
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _isUploadingAvatar 
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Color(0xFFE63E6D), strokeWidth: 2))
                                    : Icon(Icons.store_rounded, size: 28, color: const Color(0xFFE63E6D).withOpacity(0.6)),
                                const SizedBox(height: 8),
                                Text(_isUploadingAvatar ? 'Загрузка...' : 'Логотип (PNG/JPG)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A2E))),
                              ],
                            ),
                          ),
                        if (_avatarUrl != null)
                          Positioned(
                            right: 8, top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                              child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildUploadArea(Icons.collections_rounded, 'Галерея фото (до 5)', 'JPG, PNG', height: 100)),
            ]),
          ],
        ),

        const SizedBox(height: 24),

        // ── Section: Основная информация ──
        _buildSection(
          icon: Icons.info_rounded,
          title: 'Основная Информация',
          plan: _Plan.basic,
          children: [
            Row(children: [
              Expanded(child: _buildTextField(_nameCtrl, 'Название заведения', Icons.store_rounded)),
              const SizedBox(width: 16),
              Expanded(child: _buildDropdown('Тип заведения', _selectedType, _businessTypes, (v) => setState(() => _selectedType = v!), Icons.category_rounded)),
            ]),
            const SizedBox(height: 16),
            _buildTextField(_descCtrl, 'Описание (О нас)', Icons.description_rounded, maxLines: 4),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _buildTextField(_addressCtrl, 'Адрес', Icons.location_on_rounded)),
              const SizedBox(width: 16),
              Expanded(child: _buildTextField(_phoneCtrl, 'Телефон', Icons.phone_rounded)),
            ]),
            const SizedBox(height: 16),
            _buildTextField(_instagramCtrl, 'Instagram / Ссылка на соцсеть', Icons.alternate_email_rounded),
          ],
        ),

        const SizedBox(height: 24),

        // ── Section: График работы ──
        _buildSection(
          icon: Icons.access_time_rounded,
          title: 'График Работы',
          plan: _Plan.basic,
          children: [
            _buildWorkHoursRow('Пн – Пт', '10:00', '23:00'),
            const SizedBox(height: 10),
            _buildWorkHoursRow('Сб – Вс', '11:00', '00:00'),
          ],
        ),

        const SizedBox(height: 24),

        // ── Section: Язык и Валюта ──
        _buildSection(
          icon: Icons.language_rounded,
              title: 'language'.tr(context) + ' & ' + 'currency'.tr(context),
              plan: _Plan.basic,
              children: [
                Consumer<AppConfigProvider>(
                  builder: (context, config, child) {
                    return Row(children: [
                      Expanded(
                        child: _buildDropdown(
                          'language'.tr(context), 
                          config.language.name, 
                      AppLanguage.values.map((e) => e.name).toList(), 
                      (v) => config.setLanguage(AppLanguage.values.firstWhere((e) => e.name == v)), 
                      Icons.translate_rounded
                    )
                  ),
                  const SizedBox(width: 16),
                      Expanded(
                        child: _buildDropdown(
                          'currency'.tr(context), 
                          config.currency.name, 
                      AppCurrency.values.map((e) => e.name).toList(), 
                      (v) => config.setCurrency(AppCurrency.values.firstWhere((e) => e.name == v)), 
                      Icons.payments_rounded
                    )
                  ),
                ]);
              }
            ),
          ],
        ),

        const SizedBox(height: 24),

        // ── Section: Настройки бронирования ──
        _buildSection(
          icon: Icons.book_online_rounded,
          title: 'Настройки Бронирования',
          plan: _Plan.basic,
          children: [
            Row(children: [
              Expanded(child: _buildTextField(_minGuestsCtrl, 'Мин. гостей', Icons.person_outline_rounded, keyboardType: TextInputType.number)),
              const SizedBox(width: 16),
              Expanded(child: _buildTextField(_maxGuestsCtrl, 'Макс. гостей', Icons.people_rounded, keyboardType: TextInputType.number)),
            ]),
            const SizedBox(height: 16),
            _buildToggle('Автоматически подтверждать брони', _autoConfirm, (v) => setState(() => _autoConfirm = v)),
          ],
        ),

        const SizedBox(height: 24),

        // ── Section: Депозит (Pro+) ──
        _buildSection(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Депозит при Бронировании',
          plan: _Plan.pro,
          children: [
            _buildToggle('Требовать депозит', _depositEnabled, (v) => setState(() => _depositEnabled = v), locked: !_currentPlan.canAccess(_Plan.pro)),
            if (_depositEnabled) ...[
              const SizedBox(height: 16),
              _buildTextField(_deposit500Ctrl, 'Сумма депозита (сом)', Icons.monetization_on_rounded, keyboardType: TextInputType.number, locked: !_currentPlan.canAccess(_Plan.pro)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(0.2))),
                child: const Row(children: [
                  Icon(Icons.info_outline_rounded, color: Colors.green, size: 16),
                  SizedBox(width: 10),
                  Expanded(child: Text('Депозит будет засчитан в итоговый счёт клиента. Повышает ответственность и снижает отмены.', style: TextStyle(fontSize: 12, color: Colors.green))),
                ]),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSideSettings() {
    return Column(
      children: [
        // ── Section: Отображение разделов ──
        _buildSection(
          icon: Icons.tune_rounded,
          title: 'Разделы на Сайте',
          plan: _Plan.basic,
          children: [
            _buildToggle('Показывать Меню', _showMenu, (v) => setState(() => _showMenu = v)),
            const SizedBox(height: 10),
            _buildToggle('Показывать Схему Зала', _showHallMap, (v) => setState(() => _showHallMap = v)),
            const SizedBox(height: 10),
            _buildToggle('Показывать Отзывы', _showReviews, (v) => setState(() => _showReviews = v)),
            if (_selectedType == 'Кинотеатр') ...[
              const SizedBox(height: 10),
              _buildToggle('Показывать Репертуар', _showRepertoire, (v) => setState(() => _showRepertoire = v)),
            ],
            if (_selectedType == 'Отель') ...[
              const SizedBox(height: 10),
              _buildToggle('Показывать Удобства', _showAmenities, (v) => setState(() => _showAmenities = v)),
            ],
          ],
        ),
        const SizedBox(height: 24),

        // ── Section: Брендинг и Цвет (Pro+) ──
        _buildSection(
          icon: Icons.color_lens_rounded,
          title: 'Цвет бренда',
          plan: _Plan.pro,
          children: [
            const Text('Выберите основной цвет вашего сайта', style: TextStyle(color: Color(0xFF8899BB), fontSize: 12)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                const Color(0xFFE63E6D),
                const Color(0xFF3B82F6),
                const Color(0xFF10B981),
                const Color(0xFF8B5CF6),
                const Color(0xFFF59E0B),
                Colors.black,
              ].map((c) => GestureDetector(
                onTap: _currentPlan.canAccess(_Plan.pro) ? () => setState(() => _brandColor = c) : null,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: _brandColor == c ? Colors.white : Colors.transparent, width: 3),
                    boxShadow: [if (_brandColor == c) BoxShadow(color: c.withOpacity(0.4), blurRadius: 10)],
                  ),
                  child: _brandColor == c ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                ),
              )).toList(),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Section: Тема сайта (Pro+) ──
        _buildSection(
          icon: Icons.palette_rounded,
          title: 'Тема Сайта',
          plan: _Plan.pro,
          children: [
            ..._themes.map((t) => GestureDetector(
              onTap: _currentPlan.canAccess(_Plan.pro) ? () => setState(() => _selectedTheme = t) : null,
              child: Opacity(
                opacity: _currentPlan.canAccess(_Plan.pro) ? 1.0 : 0.45,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _selectedTheme == t ? const Color(0xFFE63E6D).withOpacity(0.08) : const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedTheme == t ? const Color(0xFFE63E6D) : Colors.grey.shade200,
                      width: _selectedTheme == t ? 2 : 1,
                    ),
                  ),
                  child: Row(children: [
                    Icon(_selectedTheme == t ? Icons.radio_button_checked : Icons.radio_button_off, color: _selectedTheme == t ? const Color(0xFFE63E6D) : Colors.grey, size: 18),
                    const SizedBox(width: 10),
                    Text(t, style: TextStyle(fontWeight: _selectedTheme == t ? FontWeight.bold : FontWeight.normal, color: _selectedTheme == t ? const Color(0xFFE63E6D) : const Color(0xFF1A1A2E))),
                  ]),
                ),
              ),
            )),
          ],
        ),
        const SizedBox(height: 24),

        // ── Section: Видео туры (Premium) ──
        _buildSection(
          icon: Icons.videocam_rounded,
          title: 'Видео туры по столикам',
          plan: _Plan.premium,
          children: [
            Opacity(
              opacity: _currentPlan.canAccess(_Plan.premium) ? 1.0 : 0.45,
              child: Column(
                children: [
                  _buildUploadArea(Icons.ondemand_video_rounded, 'Добавить видео к столику', 'MP4, до 100МБ • подключите Премиум', height: 90, locked: !_currentPlan.canAccess(_Plan.premium)),
                  if (!_currentPlan.canAccess(_Plan.premium)) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => context.go('/dashboard/plans'),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFE63E6D), Color(0xFFB02B52)]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.diamond_rounded, color: Colors.white, size: 16),
                            SizedBox(width: 8),
                            Text('Подключить Премиум →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Unique link card ──
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.link_rounded, color: Color(0xFFE63E6D), size: 18),
                SizedBox(width: 8),
                Text('Ссылка на ваш сайт', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(10)),
                child: Text('reserveseat.kg/business/\n${_slug ?? "moi-restoran"}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E), height: 1.5)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: 'reserveseat.kg/business/${_slug ?? "moi-restoran"}'));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Ссылка скопирована!'),
                      backgroundColor: Color(0xFF10B981),
                      behavior: SnackBarBehavior.floating,
                    ));
                  },
                  icon: const Icon(Icons.copy_rounded, size: 14),
                  label: const Text('Скопировать ссылку'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE63E6D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection({required IconData icon, required String title, required _Plan plan, required List<Widget> children}) {
    final locked = !_currentPlan.canAccess(plan);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: const Color(0xFFE63E6D), size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1A2E)), overflow: TextOverflow.ellipsis)),
                if (plan != _Plan.basic)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: locked ? Colors.grey.withOpacity(0.1) : plan.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.diamond_rounded, size: 12, color: locked ? Colors.grey : plan.color),
                        const SizedBox(width: 4),
                        Text(plan.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: locked ? Colors.grey : plan.color)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF0F2F5)),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {int maxLines = 1, TextInputType? keyboardType, bool locked = false}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: !locked,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: locked ? Colors.grey : const Color(0xFFE63E6D), size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade100)),
        filled: true,
        fillColor: locked ? const Color(0xFFFAFAFA) : const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> options, ValueChanged<String?> onChanged, IconData icon) {
    return DropdownButtonFormField<String>(
      value: value,
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFE63E6D), size: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        filled: true, fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildToggle(String label, bool value, ValueChanged<bool> onChanged, {bool locked = false}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: locked ? Colors.grey : const Color(0xFF1A1A2E)))),
        if (locked)
          Icon(Icons.lock_rounded, size: 16, color: Colors.grey.shade400)
        else
          Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFFE63E6D)),
      ],
    );
  }

  Widget _buildUploadArea(IconData icon, String label, String sub, {double height = 100, bool locked = false}) {
    return GestureDetector(
      onTap: locked ? null : () {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Открывается галерея... (в разработке)'),
          behavior: SnackBarBehavior.floating,
        ));
      },
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFFAFAFA) : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: locked ? Colors.grey.shade200 : const Color(0xFFE63E6D).withOpacity(0.2), width: 1.5, style: BorderStyle.solid),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(locked ? Icons.lock_rounded : icon, size: 28, color: locked ? Colors.grey.shade400 : const Color(0xFFE63E6D).withOpacity(0.6)),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: locked ? Colors.grey.shade400 : const Color(0xFF1A1A2E))),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(fontSize: 11, color: locked ? Colors.grey.shade300 : const Color(0xFF8899BB))),
        ]),
      ),
    );
  }

  Widget _buildWorkHoursRow(String days, String from, String to) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(days, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A2E)))),
        const SizedBox(width: 16),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
          child: Text(from, style: const TextStyle(fontWeight: FontWeight.bold)),
        )),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('—', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF8899BB)))),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
          child: Text(to, style: const TextStyle(fontWeight: FontWeight.bold)),
        )),
      ],
    );
  }

  Future<void> _save() => _saveSettings();
}
