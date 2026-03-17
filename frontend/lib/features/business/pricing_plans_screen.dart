import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PricingPlansScreen extends StatefulWidget {
  const PricingPlansScreen({super.key});

  @override
  State<PricingPlansScreen> createState() => _PricingPlansScreenState();
}

class _PricingPlansScreenState extends State<PricingPlansScreen> {
  String _currentPlan = 'basic'; // mock current plan

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: Row(
        children: [
          // Dark Sidebar (reuse pattern)
          Container(
            width: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reserve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Seat.kg', style: TextStyle(color: Color(0xFFE63E6D), fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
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
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                      child: const Row(
                        children: [
                          Icon(Icons.arrow_back_rounded, color: Color(0xFF8899BB), size: 18),
                          SizedBox(width: 10),
                          Text('Назад в дашборд', style: TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text('Тарифные планы', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 8),
                  const Text('Выберите план, который подходит вашему бизнесу. Ваш сайт будет готов мгновенно.', style: TextStyle(color: Color(0xFF8899BB), fontSize: 15, height: 1.5)),
                  const SizedBox(height: 48),

                  // Plans Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Plan 1: Basic
                      Expanded(
                        child: _buildPlanCard(
                          name: 'Базовый',
                          price: '2 500',
                          badge: null,
                          badgeColor: null,
                          description: 'Идеально для небольших заведений — кафе, закусочных, небольших ресторанов.',
                          icon: Icons.store_rounded,
                          color: const Color(0xFF3B82F6),
                          planId: 'basic',
                          features: [
                            _PlanFeature('Публичный мини-сайт заведения', true),
                            _PlanFeature('Меню с фото и ценами', true),
                            _PlanFeature('Интерактивная схема зала', true),
                            _PlanFeature('Онлайн бронирование столиков', true),
                            _PlanFeature('Уникальная ссылка на ваш сайт', true),
                            _PlanFeature('Депозит при бронировании', false),
                            _PlanFeature('Анимации и видео', false),
                            _PlanFeature('Видео-туры по столикам', false),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Plan 2: Pro
                      Expanded(
                        child: _buildPlanCard(
                          name: 'Про',
                          price: '5 000',
                          badge: 'Популярный',
                          badgeColor: const Color(0xFF10B981),
                          description: 'Для серьёзного бизнеса, которому важна полная автоматизация и сбор депозитов.',
                          icon: Icons.rocket_launch_rounded,
                          color: const Color(0xFF10B981),
                          planId: 'pro',
                          features: [
                            _PlanFeature('Публичный мини-сайт заведения', true),
                            _PlanFeature('Меню с фото и ценами', true),
                            _PlanFeature('Интерактивная схема зала', true),
                            _PlanFeature('Онлайн бронирование столиков', true),
                            _PlanFeature('Уникальная ссылка на ваш сайт', true),
                            _PlanFeature('Депозит при бронировании', true),
                            _PlanFeature('Редактор и конструктор меню', true),
                            _PlanFeature('Видео-туры по столикам', false),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Plan 3: Premium
                      Expanded(
                        child: _buildPlanCard(
                          name: 'Премиум',
                          price: '8 000',
                          badge: '🔥 Лучший выбор',
                          badgeColor: const Color(0xFFE63E6D),
                          description: 'Максимальный пакет — анимации, видео-столики, полный контроль над сайтом.',
                          icon: Icons.diamond_rounded,
                          color: const Color(0xFFE63E6D),
                          planId: 'premium',
                          features: [
                            _PlanFeature('Публичный мини-сайт заведения', true),
                            _PlanFeature('Меню с фото и ценами', true),
                            _PlanFeature('Интерактивная схема зала', true),
                            _PlanFeature('Онлайн бронирование столиков', true),
                            _PlanFeature('Уникальная ссылка на ваш сайт', true),
                            _PlanFeature('Депозит при бронировании', true),
                            _PlanFeature('Редактор и конструктор меню', true),
                            _PlanFeature('Анимации + Видео-туры по столикам', true),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // Website Link Card
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: const Color(0xFFE63E6D).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.link_rounded, color: Color(0xFFE63E6D), size: 28),
                        ),
                        const SizedBox(width: 20),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ваша уникальная ссылка', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1A1A2E))),
                              SizedBox(height: 6),
                              Text('Поделитесь этой ссылкой с вашими клиентами. Они смогут посмотреть меню, схему зала и забронировать столик.',
                                  style: TextStyle(color: Color(0xFF8899BB), fontSize: 13, height: 1.5)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F2F5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: const Text('reserveseat.kg/business/moi-restoran',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E), fontSize: 13)),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(const ClipboardData(text: 'http://localhost:60420/business/moi-restoran'));
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Ссылка скопирована!'),
                                  behavior: SnackBarBehavior.floating,
                                ));
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Скопировать'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE63E6D),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // FAQ section
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Часто задаваемые вопросы', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                        const SizedBox(height: 20),
                        _buildFAQ('Могу ли я изменить тариф позже?', 'Да! Вы можете перейти на более высокий тариф в любой момент. Оплата пересчитывается пропорционально.'),
                        _buildFAQ('Как клиенты найдут мой сайт?', 'У каждого заведения есть уникальная ссылка. Вы можете разместить её в Instagram, 2GIS, Google Maps, или просто отправить клиентам.'),
                        _buildFAQ('Что такое депозит при бронировании?', 'Клиент при бронировании платит предоплату (депозит). Это снижает количество отмен. Доступно на тарифе Про и выше.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required String name,
    required String price,
    required String? badge,
    required Color? badgeColor,
    required String description,
    required IconData icon,
    required Color color,
    required String planId,
    required List<_PlanFeature> features,
  }) {
    final isCurrentPlan = _currentPlan == planId;
    final isPremium = planId == 'premium';

    return Container(
      decoration: BoxDecoration(
        color: isPremium ? const Color(0xFF1A1A2E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: isCurrentPlan ? Border.all(color: color, width: 2.5) : null,
        boxShadow: [
          BoxShadow(
            color: isPremium ? color.withOpacity(0.2) : Colors.black.withOpacity(0.06),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge
            if (badge != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeColor!.withOpacity(isPremium ? 0.3 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(badge, style: TextStyle(color: isPremium ? Colors.white : badgeColor, fontWeight: FontWeight.bold, fontSize: 12)),
              )
            else
              const SizedBox(height: 36),

            // Icon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(isPremium ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: isPremium ? Colors.white : color, size: 28),
            ),
            const SizedBox(height: 20),
            Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: isPremium ? Colors.white : const Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 36, color: isPremium ? Colors.white : color)),
                Text(' сом/мес', style: TextStyle(color: isPremium ? Colors.white54 : const Color(0xFF8899BB), fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            Text(description, style: TextStyle(color: isPremium ? Colors.white70 : const Color(0xFF8899BB), fontSize: 13, height: 1.5)),
            const SizedBox(height: 24),
            const Divider(color: Color(0xFFF0F2F5)),
            const SizedBox(height: 20),
            // Features
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: f.included ? color.withOpacity(isPremium ? 0.2 : 0.1) : Colors.grey.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      f.included ? Icons.check_rounded : Icons.close_rounded,
                      color: f.included ? (isPremium ? Colors.white : color) : Colors.grey.shade400,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(f.label, style: TextStyle(
                      color: f.included ? (isPremium ? Colors.white : const Color(0xFF1A1A2E)) : Colors.grey.shade400,
                      fontSize: 13,
                      fontWeight: f.included ? FontWeight.w500 : FontWeight.normal,
                    )),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isCurrentPlan ? null : () => _selectPlan(planId, name, price),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCurrentPlan ? Colors.grey.shade200 : (isPremium ? const Color(0xFFE63E6D) : color),
                  foregroundColor: isCurrentPlan ? Colors.grey : Colors.white,
                  disabledBackgroundColor: isPremium ? Colors.white.withOpacity(0.1) : Colors.grey.shade100,
                  disabledForegroundColor: isPremium ? Colors.white60 : Colors.grey.shade500,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  isCurrentPlan ? '✓ Текущий план' : 'Выбрать план',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQ(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(answer, style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13, height: 1.6)),
        ),
      ],
    );
  }

  void _selectPlan(String planId, String name, String price) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Подключить план «$name»', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Text('Стоимость', style: const TextStyle(color: Color(0xFF8899BB), fontSize: 13)),
                  const SizedBox(height: 8),
                  Text('$price сом / месяц', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Color(0xFF1A1A2E))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Оплата происходит через систему Mbank, ОРкомбанк или другие карты. Вы получите полный доступ к функциям тарифа сразу после оплаты.',
                style: TextStyle(color: Color(0xFF8899BB), fontSize: 13, height: 1.5), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _currentPlan = planId);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('🎉 Тариф «$name» успешно подключён!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE63E6D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Оплатить и подключить', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _PlanFeature {
  final String label;
  final bool included;
  _PlanFeature(this.label, this.included);
}
