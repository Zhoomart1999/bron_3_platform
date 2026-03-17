import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/app_config_provider.dart';
import '../../core/api_client.dart';
import '../../core/translations.dart';
import '../auth/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'all';
  List<dynamic> _venues = [];
  bool _loading = true;

  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'icon': Icons.all_inclusive_rounded, 'ru': 'Все', 'en': 'All', 'uz': 'Barchasi', 'kg': 'Баары', 'kz': 'Барлығы', 'ar': 'الكل'},
    {'id': 'Restaurants', 'icon': Icons.restaurant_rounded, 'ru': 'Рестораны', 'en': 'Restaurants', 'uz': 'Restoranlar', 'kg': 'Ресторандар', 'kz': 'Мейрамханалар', 'ar': 'مطاعم'},
    {'id': 'Cafes', 'icon': Icons.coffee_rounded, 'ru': 'Кафе', 'en': 'Cafes', 'uz': 'Kafeler', 'kg': 'Кафелер', 'kz': 'Кафелер', 'ar': 'مقاهي'},
    {'id': 'Hotels', 'icon': Icons.hotel_rounded, 'ru': 'Отели', 'en': 'Hotels', 'uz': 'Mehmonxonalar', 'kg': 'Мейманканалар', 'kz': 'Қонақүйлер', 'ar': 'فنادق'},
    {'id': 'Clubs', 'icon': Icons.nightlife_rounded, 'ru': 'Клубы', 'en': 'Clubs', 'uz': 'Klublar', 'kg': 'Клубдар', 'kz': 'Клубтар', 'ar': 'نوادٍ'},
    {'id': 'Cinemas', 'icon': Icons.movie_rounded, 'ru': 'Кино', 'en': 'Cinemas', 'uz': 'Kinoteatrlar', 'kg': 'Кинотеатрлар', 'kz': 'Кинотеатрлар', 'ar': 'سينما'},
    {'id': 'Bars', 'icon': Icons.local_bar_rounded, 'ru': 'Бары', 'en': 'Bars', 'uz': 'Barlar', 'kg': 'Бардар', 'kz': 'Барлар', 'ar': 'بارات'},
    {'id': 'Events', 'icon': Icons.event_rounded, 'ru': 'Мероприятия', 'en': 'Events', 'uz': 'Tadbirlar', 'kg': 'Иш-чаралар', 'kz': 'Іс-шаралар', 'ar': 'فعاليات'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiClient.instance.get('/business');
      if (mounted) {
        setState(() {
          _venues = res.data is List ? res.data : [];
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _handleLogout() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Выйти?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Вы действительно хотите выйти?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ОТМЕНА', style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE63E6D)),
            child: const Text('ВЫЙТИ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.logout();
      if (context.mounted) {
        context.go('/');
        _loadData();
      }
    }
  }

  String _catLabel(Map<String, dynamic> cat, AppLanguage lang) {
    return cat[lang.name] ?? cat['ru'] as String;
  }

  List<dynamic> get _filteredVenues {
    final q = _searchCtrl.text.toLowerCase();
    return _venues.where((v) {
      final matchCat = _selectedCategory == 'all' || v['category'] == _selectedCategory;
      final matchQ = q.isEmpty || (v['name'] ?? '').toLowerCase().contains(q) || (v['city'] ?? '').toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<AppConfigProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isMobile = MediaQuery.of(context).size.width < 700;
    final isTablet = MediaQuery.of(context).size.width < 1100;
    final isLoggedIn = auth.isAuthenticated;

    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: isMobile ? _buildMobileDrawer(context, config) : null,
      body: CustomScrollView(
        slivers: [
          // ── TOP NAV BAR ────────────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            floating: true,
            pinned: true,
            elevation: 0,
            toolbarHeight: 70,
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                const SizedBox(width: 8),
                _buildLogo(),
                if (!isMobile && !isTablet) ...[
                  const SizedBox(width: 48),
                  _buildDesktopNavItems(context, config),
                ],
              ],
            ),
            actions: [
              if (!isMobile) ...[
                _buildLocaleBtn(context, config),
                const SizedBox(width: 4),
                _buildCurrencyBtn(context, config),
                const SizedBox(width: 12),
                const SizedBox(height: 36, child: VerticalDivider(color: Color(0xFFE5E7EB))),
                const SizedBox(width: 12),
                if (isLoggedIn) ...[
                  _buildAuthAction('dashboard'.tr(context), Icons.dashboard_rounded, () => context.go('/dashboard'), const Color(0xFFE63E6D), true),
                  const SizedBox(width: 8),
                  _buildAuthAction('logout'.tr(context), Icons.logout_rounded, _handleLogout, const Color(0xFF1A1A2E).withOpacity(0.1), false),
                  const SizedBox(width: 16),
                ] else ...[
                  _buildAuthAction('login'.tr(context), Icons.login_rounded, () => context.go('/login'), const Color(0xFF1A1A2E), false),
                  const SizedBox(width: 8),
                  _buildAuthAction('signup'.tr(context), Icons.person_add_rounded, () => context.go('/register'), const Color(0xFFE63E6D), true),
                  const SizedBox(width: 16),
                ],
              ] else ...[
                // Mobile: only hamburger
                Builder(builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu_rounded, color: Color(0xFF1A1A2E), size: 26),
                  onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                )),
                const SizedBox(width: 8),
              ]
            ],
            bottom: PreferredSize(child: Container(height: 1, color: const Color(0xFFE5E7EB)), preferredSize: const Size.fromHeight(1)),
          ),

          // ── HERO ──────────────────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildHero(context, config, isMobile)),

          // ── CATEGORY CHIPS ────────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildCategoryBar(context, config)),

          // ── FEATURED VENUES ───────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildVenueGrid(context, config, isMobile, isTablet)),

          // ── HOW IT WORKS ──────────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildHowItWorks(context, config, isMobile)),

          // ── FOOTER ────────────────────────────────────────────────────────
          SliverToBoxAdapter(child: _buildFooter(context, config, isMobile)),
        ],
      ),
    );
  }

  // ── LOGO ──────────────────────────────────────────────────────────────────
  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFE63E6D),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reserve', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFFE63E6D), letterSpacing: 2)),
            Text('SEAT.KG', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E), letterSpacing: 2)),
          ],
        ),
      ],
    );
  }

  // ── DESKTOP NAV ITEMS ─────────────────────────────────────────────────────
  Widget _buildDesktopNavItems(BuildContext context, AppConfigProvider config) {
    final items = [
      ('home'.tr(context), '/'),
      ('search'.tr(context), '/search'),
      ('my_bookings'.tr(context), '/my-bookings'),
    ];
    return Row(
      children: items.map((item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: GestureDetector(
          onTap: () => context.go(item.$2),
          child: Text(item.$1, style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563), fontWeight: FontWeight.w500)),
        ),
      )).toList(),
    );
  }

  // ── LANGUAGE BUTTON ───────────────────────────────────────────────────────
  Widget _buildLocaleBtn(BuildContext context, AppConfigProvider config) {
    return PopupMenuButton<AppLanguage>(
      tooltip: 'Язык / Language',
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            const Icon(Icons.language_rounded, size: 18, color: Color(0xFF6B7280)),
            const SizedBox(width: 4),
            Text(config.languageName.substring(0, config.languageName.length > 3 ? 3 : config.languageName.length).toUpperCase(),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
            const Icon(Icons.arrow_drop_down, color: Color(0xFF9CA3AF), size: 20),
          ],
        ),
      ),
      itemBuilder: (_) => AppLanguage.values.map((lang) {
        final names = {AppLanguage.ru: '🇷🇺  Русский', AppLanguage.en: '🇺🇸  English', AppLanguage.uz: '🇺🇿  O\'zbek', AppLanguage.kg: '🇰🇬  Кыргызча', AppLanguage.kz: '🇰🇿  Қазақша', AppLanguage.ar: '🇦🇪  العربية'};
        return PopupMenuItem(
          value: lang,
          child: Row(children: [
            Text(names[lang] ?? lang.name, style: const TextStyle(fontSize: 14)),
            if (config.language == lang) ...[const Spacer(), const Icon(Icons.check_rounded, size: 16, color: Color(0xFFE63E6D))],
          ]),
        );
      }).toList(),
      onSelected: config.setLanguage,
    );
  }

  // ── CURRENCY BUTTON ───────────────────────────────────────────────────────
  Widget _buildCurrencyBtn(BuildContext context, AppConfigProvider config) {
    return PopupMenuButton<AppCurrency>(
      tooltip: 'Валюта / Currency',
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            Text(config.currencySymbol, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const Icon(Icons.arrow_drop_down, color: Color(0xFF9CA3AF), size: 20),
          ],
        ),
      ),
      itemBuilder: (_) => [
        _currencyItem(config, AppCurrency.kgs,  '🇰🇬  Сом (KGS)'),
        _currencyItem(config, AppCurrency.rub,  '🇷🇺  Рубль (RUB)'),
        _currencyItem(config, AppCurrency.usd,  '🇺🇸  Dollar (USD)'),
        _currencyItem(config, AppCurrency.kzt,  '🇰🇿  Тенге (KZT)'),
        _currencyItem(config, AppCurrency.uzs,  '🇺🇿  Сум (UZS)'),
        _currencyItem(config, AppCurrency.aed,  '🇦🇪  Dirham (AED)'),
      ],
      onSelected: config.setCurrency,
    );
  }

  PopupMenuItem<AppCurrency> _currencyItem(AppConfigProvider config, AppCurrency c, String label) {
    return PopupMenuItem(
      value: c,
      child: Row(children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        if (config.currency == c) ...[const Spacer(), const Icon(Icons.check_rounded, size: 16, color: Color(0xFFE63E6D))],
      ]),
    );
  }

  // ── AUTH ACTION BUTTON ────────────────────────────────────────────────────
  Widget _buildAuthAction(String label, IconData icon, VoidCallback onTap, Color color, bool filled) {
    return filled
        ? ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              elevation: 0,
            ),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          )
        : OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color.withOpacity(0.3)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color)),
          );
  }

  // ── MOBILE DRAWER ─────────────────────────────────────────────────────────
  Widget _buildMobileDrawer(BuildContext context, AppConfigProvider config) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final langNames = {AppLanguage.ru: '🇷🇺 Русский', AppLanguage.en: '🇺🇸 English', AppLanguage.uz: '🇺🇿 O\'zbek', AppLanguage.kg: '🇰🇬 Кыргызча', AppLanguage.kz: '🇰🇿 Қазақша', AppLanguage.ar: '🇦🇪 العربية'};
    final currNames = {AppCurrency.kgs: '🇰🇬 Сом', AppCurrency.rub: '🇷🇺 Рубль', AppCurrency.usd: '🇺🇸 Dollar', AppCurrency.kzt: '🇰🇿 Тенге', AppCurrency.uzs: '🇺🇿 Сум', AppCurrency.aed: '🇦🇪 Dirham'};

    return Drawer(
      backgroundColor: const Color(0xFF1A1A2E),
      width: MediaQuery.of(context).size.width * 0.85,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(children: [
                _buildLogo(),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 24),
                ),
              ]),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _drawerSection('ПРОФИЛЬ', [
                      if (auth.isAuthenticated) ...[
                        _drawerTile(Icons.dashboard_rounded, 'dashboard'.tr(context), () {
                          Navigator.pop(context);
                          context.go('/dashboard');
                        }),
                        _drawerTile(Icons.logout_rounded, 'Выйти', () async {
                          await auth.logout();
                          if (context.mounted) {
                            Navigator.pop(context);
                            context.go('/');
                            _loadData(); // Refresh login state
                          }
                        }, color: const Color(0xFFE63E6D)),
                      ] else ...[
                        _drawerTile(Icons.login_rounded, 'login'.tr(context), () {
                          Navigator.pop(context);
                          context.go('/login');
                        }),
                        _drawerTile(Icons.person_add_rounded, 'signup'.tr(context), () {
                          Navigator.pop(context);
                          context.go('/register');
                        }),
                      ],
                    ]),

                    // Navigation Section
                    _drawerSection('НАВИГАЦИЯ', [
                      _drawerTile(Icons.home_rounded, 'home'.tr(context), () { Navigator.pop(context); context.go('/'); }),
                      _drawerTile(Icons.search_rounded, 'search'.tr(context), () { Navigator.pop(context); context.go('/search'); }),
                      _drawerTile(Icons.book_online_rounded, 'my_bookings'.tr(context), () { Navigator.pop(context); context.go('/my-bookings'); }),
                    ]),

                    // Settings Section (Collapsible)
                    _drawerSection('НАСТРОЙКИ', [
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: const Icon(Icons.language_rounded, color: Colors.white70, size: 18),
                          title: Text('language'.tr(context), style: const TextStyle(color: Colors.white, fontSize: 14)),
                          iconColor: Colors.white54,
                          collapsedIconColor: Colors.white54,
                          children: AppLanguage.values.map((lang) => _drawerRadioTile(
                            langNames[lang] ?? lang.name,
                            config.language == lang,
                            () { config.setLanguage(lang); Navigator.pop(context); },
                          )).toList(),
                        ),
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: const Icon(Icons.payments_rounded, color: Colors.white70, size: 18),
                          title: Text('currency'.tr(context), style: const TextStyle(color: Colors.white, fontSize: 14)),
                          iconColor: Colors.white54,
                          collapsedIconColor: Colors.white54,
                          children: AppCurrency.values.map((curr) => _drawerRadioTile(
                            currNames[curr] ?? curr.name,
                            config.currency == curr,
                            () { config.setCurrency(curr); Navigator.pop(context); },
                          )).toList(),
                        ),
                      ),
                    ]),

                    // Support Section
                    _drawerSection('ПОДДЕРЖКА', [
                      _drawerTile(Icons.phone_rounded, '+996 (501) 50-05-00', null),
                      _drawerTile(Icons.email_rounded, 'info@reserveseat.kg', null),
                    ]),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
          child: Text(title, style: const TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _drawerTile(IconData icon, String label, VoidCallback? onTap, {Color? color}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? Colors.white70, size: 18),
      title: Text(label, style: TextStyle(color: color ?? Colors.white, fontSize: 14, fontWeight: color != null ? FontWeight.w600 : FontWeight.normal)),
      trailing: onTap != null ? const Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 18) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _drawerRadioTile(String label, bool selected, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 0),
      dense: true,
      visualDensity: VisualDensity.compact,
      title: Text(label, style: TextStyle(
        color: selected ? const Color(0xFFE63E6D) : Colors.white60, 
        fontSize: 13, 
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal
      )),
      trailing: selected ? const Icon(Icons.check_rounded, color: Color(0xFFE63E6D), size: 16) : null,
    );
  }

  // ── HERO ──────────────────────────────────────────────────────────────────
  Widget _buildHero(BuildContext context, AppConfigProvider config, bool isMobile) {
    return Container(
      color: const Color(0xFF111111),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: isMobile ? 60 : 100),
      child: isMobile
          ? _buildHeroContent(context, config, isMobile)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: _buildHeroContent(context, config, isMobile)),
                const SizedBox(width: 60),
                Expanded(flex: 5, child: _buildHeroImage()),
              ],
            ),
    );
  }

  Widget _buildHeroContent(BuildContext context, AppConfigProvider config, bool isMobile) {
    final badgeText = config.language == AppLanguage.ar ? '№1 في آسيا الوسطى' : '№1 в Центральной Азии';
    final heroTitle = {
      AppLanguage.ru: 'Сервис бронирования столов и\u00A0бесплатная книга резервов',
      AppLanguage.en: 'Table booking service and\u00A0free reservations book',
      AppLanguage.uz: 'Stol band qilish xizmati va\u00A0bepul zaxiralar kitobi',
      AppLanguage.kg: 'Стол ээлеп коюу кызматы жана\u00A0акысыз резервдер китеби',
      AppLanguage.kz: 'Үстел брондау қызметі және\u00A0тегін резервтер кітабі',
      AppLanguage.ar: 'خدمة حجز الطاولات وكتاب الحجوزات المجاني',
    };
    final heroSub = {
      AppLanguage.ru: 'Увеличивайте выручку заведения, принимая онлайн-бронирования круглосуточно.',
      AppLanguage.en: 'Increase your venue\'s revenue by accepting online bookings 24/7.',
      AppLanguage.uz: 'Onlayn band qilishlarni qabul qilib, muassasangiz daromadini oshiring.',
      AppLanguage.kg: 'Онлайн брондоолорду кабыл алып заведениеңиздин кирешесин көбөйтүңүз.',
      AppLanguage.kz: 'Онлайн брондауларды қабылдап, мекемеңіздің кірісін арттырыңыз.',
      AppLanguage.ar: 'زد إيرادات مؤسستك من خلال قبول الحجوزات الإلكترونية على مدار الساعة.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(20)),
          child: Text(badgeText, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 24),
        Text(
          heroTitle[config.language] ?? heroTitle[AppLanguage.ru]!,
          style: TextStyle(color: Colors.white, fontSize: isMobile ? 30 : 46, fontWeight: FontWeight.w900, height: 1.15),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 20),
        Text(
          heroSub[config.language] ?? heroSub[AppLanguage.ru]!,
          style: TextStyle(color: Colors.white60, fontSize: isMobile ? 15 : 17, height: 1.6),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 36),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => context.go('/search'),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: Text('search'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63E6D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ).animate().fadeIn(delay: 400.ms),
            OutlinedButton.icon(
              onPressed: () => context.go('/search'),
              icon: const Icon(Icons.calendar_month_rounded, size: 18, color: Colors.white),
              label: const Text('Смотреть афишу', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white30),
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ).animate().fadeIn(delay: 450.ms),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return Container(
      height: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF1E1E2E),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800'),
          fit: BoxFit.cover,
          opacity: 0.6,
        ),
      ),
      child: Stack(
        children: [
          // Stats overlay
          Positioned(bottom: 20, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statChip('3 500+', 'Заведений'),
                  _statChip('120K+', 'Бронирований'),
                  _statChip('6', 'Языков'),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _statChip(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  // ── CATEGORY BAR ──────────────────────────────────────────────────────────
  Widget _buildCategoryBar(BuildContext context, AppConfigProvider config) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _categories.map((cat) {
                final selected = _selectedCategory == cat['id'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat['id']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFE63E6D) : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: selected ? const Color(0xFFE63E6D) : Colors.transparent),
                    ),
                    child: Row(
                      children: [
                        Icon(cat['icon'] as IconData, size: 15, color: selected ? Colors.white : const Color(0xFF6B7280)),
                        const SizedBox(width: 6),
                        Text(
                          _catLabel(cat, config.language),
                          style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500, fontSize: 13, color: selected ? Colors.white : const Color(0xFF374151)),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'search'.tr(context) + '...',
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF9CA3AF)),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── VENUE GRID ────────────────────────────────────────────────────────────
  Widget _buildVenueGrid(BuildContext context, AppConfigProvider config, bool isMobile, bool isTablet) {
    final filtered = _filteredVenues;
    return Container(
      color: const Color(0xFFF9FAFB),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 48, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Популярные заведения', style: TextStyle(fontSize: isMobile ? 18 : 24, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
              const Spacer(),
              TextButton(
                onPressed: () => context.go('/search'),
                child: const Text('Смотреть все →', style: TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_loading)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: Color(0xFFE63E6D))))
          else if (filtered.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(children: [
                  const Icon(Icons.search_off_rounded, color: Color(0xFFD1D5DB), size: 48),
                  const SizedBox(height: 12),
                  Text('Ничего не найдено', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                ]),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 3),
                childAspectRatio: isMobile ? 1.6 : (isTablet ? 1.3 : 1.2),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: filtered.length > 6 ? 6 : filtered.length,
              itemBuilder: (ctx, i) => _buildVenueCard(ctx, filtered[i], config),
            ),
        ],
      ),
    );
  }

  Widget _buildVenueCard(BuildContext context, dynamic venue, AppConfigProvider config) {
    final name = venue['name'] ?? '';
    final city = venue['city'] ?? '';
    final category = venue['category'] ?? '';
    final slug = venue['slug'] ?? '';
    final image = venue['image'] ?? 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=600';
    final rating = (venue['rating'] ?? 0.0).toDouble();

    return GestureDetector(
      onTap: () => context.go('/business/$slug'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFF3F4F6), child: const Icon(Icons.restaurant_rounded, color: Color(0xFFD1D5DB), size: 40))),
                  // Rating badge
                  Positioned(top: 12, right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 12), const SizedBox(width: 3), Text(rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))],
                      ),
                    ),
                  ),
                  // Category badge
                  Positioned(top: 12, left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFE63E6D), borderRadius: BorderRadius.circular(20)),
                      child: Text(category, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1A1A2E)), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 3),
                    Text(city, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                    const Spacer(),
                    Text('Бронировать', style: const TextStyle(fontSize: 12, color: Color(0xFFE63E6D), fontWeight: FontWeight.w600)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: Duration(milliseconds: 100)),
    );
  }

  // ── HOW IT WORKS ──────────────────────────────────────────────────────────
  Widget _buildHowItWorks(BuildContext context, AppConfigProvider config, bool isMobile) {
    final titleMap = {AppLanguage.ru: 'Как это работает?', AppLanguage.en: 'How it works?', AppLanguage.uz: 'Qanday ishlaydi?', AppLanguage.kg: 'Кантип иштейт?', AppLanguage.kz: 'Қалай жұмыс істейді?', AppLanguage.ar: 'كيف يعمل؟'};
    final steps = [
      (Icons.search_rounded, 'Ищите', 'Найдите ресторан, кафе или отель в вашем городе'),
      (Icons.calendar_month_rounded, 'Бронируйте', 'Выберите дату, время и количество гостей онлайн'),
      (Icons.check_circle_rounded, 'Наслаждайтесь', 'Приходите и наслаждайтесь вашим столиком!'),
    ];
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: 64),
      child: Column(
        children: [
          Text(titleMap[config.language] ?? titleMap[AppLanguage.ru]!,
              style: TextStyle(fontSize: isMobile ? 22 : 30, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A2E))),
          const SizedBox(height: 40),
          isMobile
            ? Column(children: steps.map((s) => _stepCard(s.$1, s.$2, s.$3, isMobile)).toList())
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: steps.map((s) => Expanded(child: _stepCard(s.$1, s.$2, s.$3, isMobile))).toList(),
              ),
        ],
      ),
    );
  }

  Widget _stepCard(IconData icon, String title, String sub, bool isMobile) {
    return Container(
      margin: isMobile ? const EdgeInsets.only(bottom: 16) : const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: const Color(0xFFE63E6D), size: 28),
        ),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 8),
        Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, height: 1.5)),
      ]),
    ).animate().fadeIn(delay: 200.ms);
  }

  // ── FOOTER ────────────────────────────────────────────────────────────────
  Widget _buildFooter(BuildContext context, AppConfigProvider config, bool isMobile) {
    return Container(
      color: const Color(0xFF111111),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 80, vertical: 48),
      child: Column(
        children: [
          if (!isMobile)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 16),
                    const Text('Онлайн-бронирование столов для\nресторанов, кафе и отелей ЦА', style: TextStyle(color: Colors.white54, height: 1.6, fontSize: 13)),
                  ],
                )),
                const SizedBox(width: 40),
                _footerLinks('Заведениям', ['Регистрация', 'Тарифы', 'Личный кабинет']),
                const SizedBox(width: 40),
                _footerLinks('Поддержка', ['FAQ', '+996 (501) 50-05-00', 'info@reserveseat.kg']),
              ],
            )
          else
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildLogo(),
              const SizedBox(height: 16),
              const Text('+996 (501) 50-05-00', style: TextStyle(color: Colors.white54, fontSize: 13)),
              const Text('info@reserveseat.kg', style: TextStyle(color: Colors.white54, fontSize: 13)),
            ]),
          const SizedBox(height: 40),
          const Divider(color: Colors.white12),
          const SizedBox(height: 16),
          Row(children: [
            const Text('© 2025 ReserveSeat.kg', style: TextStyle(color: Colors.white38, fontSize: 12)),
            const Spacer(),
            const Text('Made in Bishkek 🇰🇬', style: TextStyle(color: Colors.white38, fontSize: 12)),
          ]),
        ],
      ),
    );
  }

  Widget _footerLinks(String title, List<String> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 12),
        ...links.map((l) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l, style: const TextStyle(color: Colors.white54, fontSize: 13)))),
      ],
    );
  }
}
