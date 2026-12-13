import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/primary_button.dart';
import '../state/seller_controller.dart';
import '../widgets/seller_widgets.dart';

/// 1. "How will you use Gofeira?"
class WebRoleScreen extends StatelessWidget {
  const WebRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SellerAuthLayout(
      title: 'How will you use Gofeira?',
      subtitle:
          'Choose how you want to get started. You can change this '
          'later.',
      footer: Center(
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.sellerLogin),
          child: const Text('Already a seller? Sign in'),
        ),
      ),
      child: Column(
        children: [
          ChoiceCard(
            icon: Icons.shopping_basket_outlined,
            title: 'I’m a buyer',
            message: 'Shop fresh food from local markets, delivered to you.',
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.customerSignup),
          ),
          const SizedBox(height: 12),
          ChoiceCard(
            icon: Icons.storefront_outlined,
            title: 'I’m a seller',
            message: 'List your stall, take orders and get paid.',
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.sellerSignup),
          ),
        ],
      ),
    );
  }
}

/// 2. "Create your vendor account"
class SellerSignupScreen extends StatefulWidget {
  const SellerSignupScreen({super.key});

  @override
  State<SellerSignupScreen> createState() => _SellerSignupScreenState();
}

class _SellerSignupScreenState extends State<SellerSignupScreen> {
  final _owner = TextEditingController();
  final _business = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_owner, _business, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _owner.text.trim().isNotEmpty &&
      _business.text.trim().isNotEmpty &&
      _email.text.contains('@') &&
      _phone.text.trim().length >= 10 &&
      _password.text.length >= 8;

  void _next() {
    SellerScope.read(context).register(
      owner: _owner.text.trim(),
      business: _business.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
    );
    Navigator.of(context).pushNamed(AppRoutes.sellerVerify);
  }

  @override
  Widget build(BuildContext context) {
    return SellerAuthLayout(
      step: 1,
      onBack: () => Navigator.of(context).maybePop(),
      title: 'Create your vendor account',
      subtitle: 'Tell us about you and your business.',
      footer: Center(
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.sellerLogin),
          child: const Text('Already have an account? Sign in'),
        ),
      ),
      child: Column(
        children: [
          SellerField(
            label: 'Your full name',
            controller: _owner,
            onChanged: () => setState(() {}),
          ),
          SellerField(
            label: 'Business or stall name',
            controller: _business,
            onChanged: () => setState(() {}),
          ),
          SellerField(
            label: 'Email address',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            onChanged: () => setState(() {}),
          ),
          SellerField(
            label: 'Phone number',
            controller: _phone,
            prefixText: '+234  ',
            keyboardType: TextInputType.phone,
            onChanged: () => setState(() {}),
          ),
          SellerField(
            label: 'Password',
            controller: _password,
            obscure: true,
            hint: 'At least 8 characters',
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 4),
          PrimaryButton(label: 'Continue', onPressed: _valid ? _next : null),
        ],
      ),
    );
  }
}

/// 3. "Verify your email"
class SellerVerifyScreen extends StatefulWidget {
  const SellerVerifyScreen({super.key});

  @override
  State<SellerVerifyScreen> createState() => _SellerVerifyScreenState();
}

class _SellerVerifyScreenState extends State<SellerVerifyScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    return SellerAuthLayout(
      step: 2,
      onBack: () => Navigator.of(context).maybePop(),
      title: 'Verify your email',
      subtitle: 'We sent a 6-digit code to ${seller.email}.',
      footer: Center(
        child: TextButton(
          onPressed: () => AppToast.show(
            context,
            'A new code is on its way',
            type: ToastType.info,
          ),
          child: const Text('Resend code'),
        ),
      ),
      child: Column(
        children: [
          SellerField(
            label: 'Verification code',
            controller: _code,
            hint: '123456',
            keyboardType: TextInputType.number,
            onChanged: () => setState(() {}),
          ),
          PrimaryButton(
            label: 'Verify',
            onPressed: _code.text.trim().length == 6
                ? () => Navigator.of(context).pushNamed(AppRoutes.sellerStore)
                : null,
          ),
        ],
      ),
    );
  }
}

/// 4. "What’s in your stall?"
class SellerStoreScreen extends StatefulWidget {
  const SellerStoreScreen({super.key});

  @override
  State<SellerStoreScreen> createState() => _SellerStoreScreenState();
}

class _SellerStoreScreenState extends State<SellerStoreScreen> {
  static const _markets = [
    'Mile 12 Market',
    'Balogun Market',
    'Oyingbo Market',
    'Ikeja Market',
    'Ketu Market',
  ];
  static const _categories = [
    'Tomatoes',
    'Peppers',
    'Onions',
    'Yams',
    'Rice & grains',
    'Beans',
    'Palm oil',
    'Leafy greens',
    'Poultry & eggs',
    'Spices',
  ];

  String? _market;
  final Set<String> _picked = {};

  @override
  Widget build(BuildContext context) {
    return SellerAuthLayout(
      step: 3,
      onBack: () => Navigator.of(context).maybePop(),
      title: 'What’s in your stall?',
      subtitle: 'Pick your market and what you sell. You can add more later.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your market',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _market,
            hint: const Text('Select a market'),
            items: [
              for (final m in _markets)
                DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (v) => setState(() => _market = v),
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'What you sell',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _categories)
                FilterChip(
                  label: Text(c),
                  selected: _picked.contains(c),
                  onSelected: (on) =>
                      setState(() => on ? _picked.add(c) : _picked.remove(c)),
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _picked.contains(c)
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Continue',
            onPressed: _market != null && _picked.isNotEmpty
                ? () {
                    SellerScope.read(
                      context,
                    ).saveStore(market: _market!, categories: _picked);
                    Navigator.of(context).pushNamed(AppRoutes.sellerPayouts);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

/// 5. "Verify your stall. Set up payouts."
class SellerPayoutsScreen extends StatefulWidget {
  const SellerPayoutsScreen({super.key});

  @override
  State<SellerPayoutsScreen> createState() => _SellerPayoutsScreenState();
}

class _SellerPayoutsScreenState extends State<SellerPayoutsScreen> {
  static const _banks = [
    'Access Bank',
    'GTBank',
    'First Bank',
    'UBA',
    'Zenith Bank',
    'Opay',
    'Moniepoint',
  ];

  String? _bank;
  final _account = TextEditingController();
  bool _idUploaded = false;

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  bool get _ready => _bank != null && _account.text.length == 10 && _idUploaded;

  @override
  Widget build(BuildContext context) {
    return SellerAuthLayout(
      step: 4,
      onBack: () => Navigator.of(context).maybePop(),
      title: 'Verify your stall, set up payouts',
      subtitle: 'We pay your earnings straight to your bank account.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _idUploaded = !_idUploaded),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _idUploaded
                    ? AppColors.primaryLight
                    : const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _idUploaded ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _idUploaded ? Icons.check_circle : Icons.upload_file,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _idUploaded
                          ? 'ID and stall photo added'
                          : 'Upload ID and a photo of your stall',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Bank',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _bank,
            hint: const Text('Select your bank'),
            items: [
              for (final b in _banks)
                DropdownMenuItem(value: b, child: Text(b)),
            ],
            onChanged: (v) => setState(() => _bank = v),
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SellerField(
            label: 'Account number',
            controller: _account,
            hint: '10 digits',
            keyboardType: TextInputType.number,
            onChanged: () => setState(() {}),
          ),
          const SellerNote(
            'Payouts are sent every Friday for completed orders.',
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Submit for review',
            onPressed: _ready
                ? () {
                    SellerScope.read(
                      context,
                    ).submitForReview(bank: _bank!, account: _account.text);
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.sellerReview,
                      (_) => false,
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

/// 6. "Your application is under review"
class SellerReviewScreen extends StatelessWidget {
  const SellerReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final seller = SellerScope.of(context);
    final approved = seller.status == SellerStatus.approved;
    return SellerAuthLayout(
      title: approved
          ? 'You’re approved, ${seller.firstName}'
          : 'Your application is under review',
      subtitle: approved
          ? '${seller.businessName} is ready to start selling.'
          : 'We usually verify new stalls within 24 hours. We’ll email '
                '${seller.email} when you’re cleared.',
      child: Column(
        children: [
          SellerNote(
            amber: !approved,
            title: approved ? 'All set' : 'What we’re checking',
            approved
                ? 'Open your dashboard to add products and take orders.'
                : 'Your ID, your stall at ${seller.market} and your payout '
                      'account.',
          ),
          const SizedBox(height: 20),
          if (approved)
            PrimaryButton(
              label: 'Go to dashboard',
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.sellerDashboard,
                (_) => false,
              ),
            )
          else
            PrimaryButton(label: 'Check status', onPressed: seller.checkStatus),
        ],
      ),
    );
  }
}

/// 7. "Welcome back to your stall"
class SellerLoginScreen extends StatefulWidget {
  const SellerLoginScreen({super.key});

  @override
  State<SellerLoginScreen> createState() => _SellerLoginScreenState();
}

class _SellerLoginScreenState extends State<SellerLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _valid => _email.text.contains('@') && _password.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return SellerAuthLayout(
      onBack: () => Navigator.of(context).maybePop(),
      title: 'Welcome back to your stall',
      subtitle: 'Sign in to manage your orders and products.',
      child: Column(
        children: [
          SellerField(
            label: 'Email address',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            onChanged: () => setState(() {}),
          ),
          SellerField(
            label: 'Password',
            controller: _password,
            obscure: true,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 4),
          PrimaryButton(
            label: 'Sign in',
            onPressed: _valid
                ? () {
                    final seller = SellerScope.read(context)..signIn();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      seller.status == SellerStatus.approved
                          ? AppRoutes.sellerDashboard
                          : AppRoutes.sellerReview,
                      (_) => false,
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
