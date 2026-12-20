import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  const SubscriptionPlansScreen({super.key});
  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  bool _yearly = false;

  static const _proFeatures = [
    'Advanced AI Assistant', 'Voice-to-Action', 'Email & Calendar Assistant', 'Advanced Automations',
    'Custom workflows', 'Productivity Analytics', 'Cloud Sync', 'Higher AI Usage Limits',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Subscription'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1B4B), Color(0xFF3B2A6E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha:0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 22),
                        SizedBox(width: 8),
                        Text('NEXA PRO', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ]),
                      const SizedBox(height: 4),
                      const Text('Unlock your full potential',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 5.2,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        children: _proFeatures.map((f) => Row(children: [
                              const Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E), size: 14),
                              const SizedBox(width: 6),
                              Expanded(child: Text(f, style: const TextStyle(fontSize: 10.5))),
                            ])).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _yearly = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: !_yearly ? AppColors.primaryBlue : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Text('Monthly', style: TextStyle(fontSize: 12.5)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _yearly = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _yearly ? AppColors.primaryBlue : Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Text('Yearly', style: TextStyle(fontSize: 12.5)),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B), borderRadius: BorderRadius.circular(6)),
                              child: const Text('Save 40%',
                                  style: TextStyle(fontSize: 9, color: Colors.black, fontWeight: FontWeight.w700)),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                const _PlanCard(
                  name: 'Free',
                  price: 'Rs. 0',
                  period: '/month',
                  features: [
                    ('Basic AI chat', true), ('Limited voice', true), ('Basic tasks', true), ('1K AI requests/month', false),
                  ],
                  ctaLabel: 'Current Plan',
                  filled: false,
                ),
                const SizedBox(height: 12),
                _PlanCard(
                  name: 'Pro',
                  price: _yearly ? 'Rs. 1219' : 'Rs. 1699',
                  period: '/month',
                  highlighted: true,
                  features: const [
                    ('Everything in Free +', false), ('Full features', true), ('10K AI requests/month', true), ('Cloud sync', true),
                  ],
                  ctaLabel: 'Upgrade',
                  filled: true,
                ),
                const SizedBox(height: 12),
                const _PlanCard(
                  name: 'Business',
                  price: 'Custom',
                  period: '',
                  features: [
                    ('Team features', false), ('Admin dashboard', false), ('Priority support', false),
                  ],
                  ctaLabel: 'Contact Sales',
                  filled: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String name;
  final String price;
  final String period;
  final List<(String, bool)> features;
  final String ctaLabel;
  final bool filled;
  final bool highlighted;

  const _PlanCard({
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    required this.ctaLabel,
    required this.filled,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: highlighted ? AppColors.primaryBlue : AppColors.divider, width: highlighted ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(period, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 12),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Icon(f.$2 ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
                      size: 15, color: f.$2 ? const Color(0xFF22C55E) : AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(f.$1, style: const TextStyle(fontSize: 12.5)),
                ]),
              )),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: filled
                ? GradientButton(label: ctaLabel, onPressed: () {}, height: 42)
                : OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(ctaLabel),
                  ),
          ),
        ],
      ),
    );
  }
}
