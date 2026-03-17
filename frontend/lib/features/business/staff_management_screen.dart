import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/app_config_provider.dart';

enum _StaffRole { 
  MANAGER, ADMINISTRATOR, HOSTESS, WAITER, CHEF, CONCIERGE, SECURITY, TECH, OBSERVER, MARKETER 
}

extension _StaffRoleExt on _StaffRole {
  String get label => {
    _StaffRole.MANAGER: 'Управляющий',
    _StaffRole.ADMINISTRATOR: 'Администратор',
    _StaffRole.HOSTESS: 'Хостес',
    _StaffRole.WAITER: 'Официант',
    _StaffRole.CHEF: 'Шеф-повар',
    _StaffRole.CONCIERGE: 'Консьерж',
    _StaffRole.SECURITY: 'Охрана',
    _StaffRole.TECH: 'Техник',
    _StaffRole.OBSERVER: 'Наблюдатель',
    _StaffRole.MARKETER: 'Маркетолог',
  }[this]!;

  IconData get icon => {
    _StaffRole.MANAGER: Icons.verified_user_rounded,
    _StaffRole.ADMINISTRATOR: Icons.admin_panel_settings_rounded,
    _StaffRole.HOSTESS: Icons.person_pin_rounded,
    _StaffRole.WAITER: Icons.restaurant_menu_rounded,
    _StaffRole.CHEF: Icons.soup_kitchen_rounded,
    _StaffRole.CONCIERGE: Icons.room_service_rounded,
    _StaffRole.SECURITY: Icons.security_rounded,
    _StaffRole.TECH: Icons.construction_rounded,
    _StaffRole.OBSERVER: Icons.visibility_rounded,
    _StaffRole.MARKETER: Icons.bar_chart_rounded,
  }[this]!;

  Color get color => {
    _StaffRole.MANAGER: const Color(0xFFE63E6D),
    _StaffRole.ADMINISTRATOR: const Color(0xFF3B82F6),
    _StaffRole.HOSTESS: const Color(0xFF10B981),
    _StaffRole.WAITER: Colors.orange,
    _StaffRole.CHEF: Colors.brown,
    _StaffRole.CONCIERGE: Colors.teal,
    _StaffRole.SECURITY: Colors.blueGrey,
    _StaffRole.TECH: Colors.indigo,
    _StaffRole.OBSERVER: Colors.grey,
    _StaffRole.MARKETER: Colors.purple,
  }[this]!;
}

class _StaffMember {
  final String id;
  final String name;
  final String email;
  final _StaffRole role;
  final DateTime createdAt;

  _StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  factory _StaffMember.fromJson(Map<String, dynamic> json) {
    return _StaffMember(
      id: json['id'],
      name: json['user']['name'] ?? 'Без имени',
      email: json['user']['email'],
      role: _StaffRole.values.firstWhere((e) => e.toString().split('.').last == json['role']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  List<_StaffMember> _staff = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Future<void> _fetchStaff() async {
    try {
      final res = await ApiClient.instance.get('/staff/my-staff');
      if (res.data != null) {
        setState(() {
          _staff = (res.data as List).map((e) => _StaffMember.fromJson(e)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Fetch staff error: $e');
      setState(() => _isLoading = false);
    }
  }

  List<_StaffMember> get _filteredStaff {
    if (_searchQuery.isEmpty) return _staff;
    return _staff.where((s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                               s.email.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF121217),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            _buildPremiumAppBar(),
          ],
          body: TabBarView(
            children: [
              _buildStaffListTab(),
              _buildShiftsTab(),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddStaffDialog(context),
          backgroundColor: const Color(0xFFE63E6D),
          elevation: 8,
          icon: const Icon(Icons.person_add_rounded, color: Colors.white),
          label: const Text('ДОБАВИТЬ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        ).animate().scale(delay: 500.ms),
      ),
    );
  }

  Widget _buildStaffListTab() {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFFE63E6D)));
    if (_staff.isEmpty) return _buildEmptyState();
    return CustomScrollView(
      slivers: [
        _buildSearchHeader(),
        _buildStaffGrid(),
      ],
    );
  }

  Widget _buildPremiumAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: const Color(0xFF121217),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A1A22), Color(0xFF121217)],
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(children: [
            Positioned(right: -40, top: -40, child: Icon(Icons.people_alt_rounded, size: 280, color: Colors.white.withOpacity(0.03))),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                const Text('Команда', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const Text('Управление ролями и сменами', style: TextStyle(color: Colors.white60, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      ),
      bottom: const TabBar(
        indicatorColor: Color(0xFFE63E6D),
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        tabs: [
          Tab(text: 'СОТРУДНИКИ'),
          Tab(text: 'СМЕНЫ'),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Container(
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.1))),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: Colors.white30),
              hintText: 'Поиск...',
              hintStyle: TextStyle(color: Colors.white30),
              border: InputBorder.none,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.people_outline_rounded, size: 100, color: Colors.white.withOpacity(0.05)),
        const SizedBox(height: 16),
        const Text('Список пуст', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white70)),
      ]),
    ).animate().fadeIn();
  }

  Widget _buildShiftsTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('График смен', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton.icon(onPressed: () {}, icon: const Icon(Icons.calendar_month, size: 16), label: const Text('Сентябрь')),
          ]),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: _staff.length,
              itemBuilder: (ctx, i) => _buildShiftRow(_staff[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftRow(_StaffMember member) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 80,
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(member.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              Text(member.role.label, style: TextStyle(color: member.role.color, fontSize: 10)),
            ]),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(decoration: BoxDecoration(color: Colors.white.withOpacity(0.02), borderRadius: BorderRadius.circular(8))),
                Positioned(
                  left: 40, right: 80, top: 10, bottom: 10,
                  child: Container(
                    decoration: BoxDecoration(color: member.role.color.withOpacity(0.2), borderRadius: BorderRadius.circular(6), border: Border.all(color: member.role.color.withOpacity(0.4))),
                    child: Center(child: Text('09:00 - 18:00', style: TextStyle(color: member.role.color, fontSize: 10, fontWeight: FontWeight.bold))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffGrid() {
    final filtered = _filteredStaff;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 400,
          mainAxisExtent: 180,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final member = filtered[index];
            return _buildMemberCard(member).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  Widget _buildMemberCard(_StaffMember member) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: member.role.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: member.role.color.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(member.name[0].toUpperCase(), style: TextStyle(color: member.role.color, fontWeight: FontWeight.bold, fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(member.email, style: const TextStyle(color: Colors.white38, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: member.role.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(member.role.icon, size: 12, color: member.role.color),
                            const SizedBox(width: 6),
                            Text(member.role.label.toUpperCase(), style: TextStyle(color: member.role.color, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildCardMenu(member),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardMenu(_StaffMember member) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: Colors.white30),
      color: const Color(0xFF1E1E24),
      onSelected: (val) {
        if (val == 'delete') _deleteStaff(member.id);
      },
      itemBuilder: (ctx) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 18, color: Colors.white70), SizedBox(width: 12), Text('Роль', style: TextStyle(color: Colors.white70))])),
        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_rounded, size: 18, color: Colors.redAccent), SizedBox(width: 12), Text('Удалить', style: TextStyle(color: Colors.redAccent))])),
      ],
    );
  }

  void _deleteStaff(String id) async {
     try {
       await ApiClient.instance.delete('/staff/$id');
       _fetchStaff();
     } catch (e) {
       debugPrint('Delete error: $e');
     }
  }

  void _showAddStaffDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddStaffSheet(),
    ).then((_) => _fetchStaff());
  }
}

class _AddStaffSheet extends StatefulWidget {
  const _AddStaffSheet();
  @override
  State<_AddStaffSheet> createState() => _AddStaffSheetState();
}

class _AddStaffSheetState extends State<_AddStaffSheet> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  _StaffRole _selectedRole = _StaffRole.HOSTESS;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Color(0xFF1E1E24), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 32, top: 12, left: 24, right: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Новый сотрудник', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white30)),
              ],
            ),
            const SizedBox(height: 32),
            _buildPremiumField('Имя', _nameCtrl, Icons.person_outline_rounded),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _buildPremiumField('Email', _emailCtrl, Icons.alternate_email_rounded)),
              const SizedBox(width: 20),
              Expanded(child: _buildPremiumField('Пароль', _passwordCtrl, Icons.lock_outline_rounded, isPassword: true)),
            ]),
            const SizedBox(height: 32),
            const Text('РОЛЬ И ДОСТУП', style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 2)),
            const SizedBox(height: 16),
            ..._getRelevantRoles(context).map((r) => _buildRoleOption(r)),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE63E6D),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text('СОЗДАТЬ АККАУНТ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_StaffRole> _getRelevantRoles(BuildContext context) {
    final businessType = Provider.of<AppConfigProvider>(context, listen: false).businessType;
    switch (businessType) {
      case 'RESTAURANT': return [_StaffRole.MANAGER, _StaffRole.ADMINISTRATOR, _StaffRole.HOSTESS, _StaffRole.WAITER, _StaffRole.CHEF, _StaffRole.OBSERVER, _StaffRole.MARKETER];
      case 'HOTEL': return [_StaffRole.MANAGER, _StaffRole.ADMINISTRATOR, _StaffRole.CONCIERGE, _StaffRole.TECH, _StaffRole.OBSERVER, _StaffRole.MARKETER];
      case 'CINEMA': return [_StaffRole.MANAGER, _StaffRole.ADMINISTRATOR, _StaffRole.SECURITY, _StaffRole.TECH, _StaffRole.OBSERVER, _StaffRole.MARKETER];
      case 'EVENT': return [_StaffRole.MANAGER, _StaffRole.ADMINISTRATOR, _StaffRole.SECURITY, _StaffRole.HOSTESS, _StaffRole.OBSERVER, _StaffRole.MARKETER];
      default: return _StaffRole.values;
    }
  }

  Widget _buildPremiumField(String label, TextEditingController ctrl, IconData icon, {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.bold)),
         const SizedBox(height: 10),
         TextField(
           controller: ctrl,
           obscureText: isPassword,
           style: const TextStyle(color: Colors.white),
           decoration: InputDecoration(
             prefixIcon: Icon(icon, color: Colors.white30, size: 20),
             filled: true, fillColor: Colors.white.withOpacity(0.03),
             border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
             enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
             focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE63E6D))),
           ),
         ),
      ],
    );
  }

  Widget _buildRoleOption(_StaffRole role) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = role),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? role.color.withOpacity(0.1) : Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? role.color : Colors.white.withOpacity(0.05), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: role.color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(role.icon, color: role.color, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role.label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.white70, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(_getRoleDesc(role), style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: role.color, size: 28),
          ],
        ),
      ),
    );
  }

  String _getRoleDesc(_StaffRole role) {
    return {
      _StaffRole.MANAGER: 'Полный доступ ко всему управлению.',
      _StaffRole.ADMINISTRATOR: 'Управление бронями и контентом.',
      _StaffRole.HOSTESS: 'Только работа со списком гостей.',
      _StaffRole.WAITER: 'Прием заказов и обслуживание столов.',
      _StaffRole.CHEF: 'Управление кухней и стоп-листом.',
      _StaffRole.CONCIERGE: 'Регистрация и помощь гостям отеля.',
      _StaffRole.SECURITY: 'Контроль доступа и безопасность.',
      _StaffRole.TECH: 'Техническая поддержка и оборудование.',
      _StaffRole.OBSERVER: 'Только просмотр статистики.',
      _StaffRole.MARKETER: 'Аналитика и рекламные инструменты.',
    }[role]!;
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      await ApiClient.instance.post('/staff', data: {
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'password': _passwordCtrl.text.trim(),
        'role': _selectedRole.toString().split('.').last,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Row(children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Сотрудник успешно добавлен')]),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Save staff error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Ошибка при сохранении: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
        setState(() => _isSaving = false);
      }
    }
  }
}
