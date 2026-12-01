import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PinoyWalletApp());
}

const _navy = Color(0xFF142C5C);
const _blue = Color(0xFF2864E8);
const _page = Color(0xFFF4F6FA);

class PinoyWalletApp extends StatefulWidget {
  const PinoyWalletApp({super.key});

  @override
  State<PinoyWalletApp> createState() => _PinoyWalletAppState();
}

class _PinoyWalletAppState extends State<PinoyWalletApp> {
  _WalletAccount? _account;
  var _isLoggedIn = false;
  var _selectedTab = 0;
  var _balance = 12500.0;
  final List<_WalletTransaction> _transactions = [
    _WalletTransaction(
      title: 'Cash in',
      detail: 'Demo transaction',
      amount: 8500,
      date: DateTime(2026, 11, 20),
      incoming: true,
    ),
    _WalletTransaction(
      title: 'Corner store',
      detail: 'Demo transaction',
      amount: 280,
      date: DateTime(2026, 11, 19),
      incoming: false,
    ),
    _WalletTransaction(
      title: 'Internet bill',
      detail: 'Demo transaction',
      amount: 1299,
      date: DateTime(2026, 11, 17),
      incoming: false,
    ),
  ];

  void _register(String name, String contact, String password) {
    setState(() {
      _account = _WalletAccount(
        name: name,
        contact: contact,
        password: password,
      );
      _isLoggedIn = true;
      _selectedTab = 0;
    });
  }

  String? _login(String contact, String password) {
    final account = _account;
    if (account == null) {
      return 'No account on this device yet. Create one to continue.';
    }
    if (contact.trim().toLowerCase() != account.contact.toLowerCase() ||
        password != account.password) {
      return 'The phone/email or password is incorrect.';
    }
    setState(() {
      _isLoggedIn = true;
      _selectedTab = 0;
    });
    return null;
  }

  void _logout() {
    setState(() => _isLoggedIn = false);
  }

  Future<void> _sendMoney(BuildContext context) async {
    final transfer = await showDialog<_TransferRequest>(
      context: context,
      builder: (context) => const _TransferDialog(),
    );
    if (transfer == null || !mounted || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm demo transfer'),
        content: Text(
          'Send ₱${_formatAmount(transfer.amount)} to ${transfer.recipient}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !context.mounted) return;

    if (transfer.amount > _balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough balance for this transfer.')),
      );
      return;
    }

    setState(() {
      _balance -= transfer.amount;
      _transactions.insert(
        0,
        _WalletTransaction(
          title: transfer.recipient,
          detail: 'Sent money',
          amount: transfer.amount,
          date: DateTime.now(),
          incoming: false,
        ),
      );
      _selectedTab = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo transfer recorded successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Suki Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _page,
        colorScheme: ColorScheme.fromSeed(seedColor: _blue),
        fontFamily: 'Roboto',
      ),
      home: !_isLoggedIn
          ? _AuthScreen(
              hasAccount: _account != null,
              onRegister: _register,
              onLogin: _login,
            )
          : _WalletScreen(
              account: _account!,
              balance: _balance,
              transactions: _transactions,
              selectedTab: _selectedTab,
              onTabSelected: (tab) => setState(() => _selectedTab = tab),
              onSendMoney: _sendMoney,
              onLogout: _logout,
            ),
    );
  }
}

class _AuthScreen extends StatefulWidget {
  const _AuthScreen({
    required this.hasAccount,
    required this.onRegister,
    required this.onLogin,
  });

  final bool hasAccount;
  final void Function(String name, String contact, String password) onRegister;
  final String? Function(String contact, String password) onLogin;

  @override
  State<_AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<_AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  late bool _isRegistering;
  var _hidePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isRegistering = !widget.hasAccount;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isRegistering) {
      widget.onRegister(
        _nameController.text.trim(),
        _contactController.text.trim(),
        _passwordController.text,
      );
      return;
    }
    final error = widget.onLogin(
      _contactController.text.trim(),
      _passwordController.text,
    );
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 74,
                      width: 74,
                      decoration: BoxDecoration(
                        color: _blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: _blue,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      _isRegistering ? 'Welcome to Suki' : 'Welcome back',
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegistering
                          ? 'Create your wallet and keep your everyday money close.'
                          : 'Log in to check your wallet and activity.',
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (_isRegistering) ...[
                      _InputField(
                        controller: _nameController,
                        label: 'Full name',
                        icon: Icons.person_outline,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    _InputField(
                      controller: _contactController,
                      label: 'Mobile number or email',
                      icon: Icons.phone_iphone,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter your mobile number or email'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _InputField(
                      controller: _passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: _hidePassword,
                      suffix: IconButton(
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter a password';
                        }
                        if (_isRegistering && value.length < 6) {
                          return 'Use at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          _isRegistering ? 'Create account' : 'Log in',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextButton(
                      onPressed: () => setState(() {
                        _isRegistering = !_isRegistering;
                        _error = null;
                      }),
                      child: Text(
                        _isRegistering
                            ? 'Already have an account? Log in'
                            : 'New to Suki? Create an account',
                        style: const TextStyle(
                          color: _blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _DemoNotice(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletScreen extends StatelessWidget {
  const _WalletScreen({
    required this.account,
    required this.balance,
    required this.transactions,
    required this.selectedTab,
    required this.onTabSelected,
    required this.onSendMoney,
    required this.onLogout,
  });

  final _WalletAccount account;
  final double balance;
  final List<_WalletTransaction> transactions;
  final int selectedTab;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<BuildContext> onSendMoney;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: selectedTab == 0
            ? _HomeTab(
                account: account,
                balance: balance,
                transactions: transactions,
                onSendMoney: () => onSendMoney(context),
                onSeeAll: () => onTabSelected(1),
              )
            : selectedTab == 1
            ? _ActivityTab(transactions: transactions)
            : _ProfileTab(account: account, onLogout: onLogout),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: onTabSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.account,
    required this.balance,
    required this.transactions,
    required this.onSendMoney,
    required this.onSeeAll,
  });

  final _WalletAccount account;
  final double balance;
  final List<_WalletTransaction> transactions;
  final VoidCallback onSendMoney;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final firstName = account.name.split(' ').first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MAGANDANG ARAW,',
                    style: TextStyle(
                      color: Colors.blueGrey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    firstName,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: IconButton(
                tooltip: 'Notifications',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('You are all caught up.')),
                ),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: _navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _BalanceCard(balance: balance),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.send_rounded,
                title: 'Send money',
                color: _blue,
                onTap: onSendMoney,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.add_card_rounded,
                title: 'Cash in',
                color: const Color(0xFF159A76),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cash in is a demo feature only.'),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.receipt_long_rounded,
                title: 'Pay bills',
                color: const Color(0xFFFF9B42),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bill payments are not connected.'),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent activity',
              style: TextStyle(
                color: _navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 6),
        ...transactions
            .take(3)
            .map((transaction) => _TransactionTile(transaction: transaction)),
        const SizedBox(height: 12),
        const _DemoNotice(),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [Color(0xFF2864E8), Color(0xFF1743AA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'AVAILABLE BALANCE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.shield_outlined,
                color: Colors.white.withValues(alpha: 0.85),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '₱${_formatAmount(balance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 17,
              ),
              const SizedBox(width: 8),
              const Text(
                'Suki Wallet',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
              const Spacer(),
              const Text(
                'PHP',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
          child: Column(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTab extends StatelessWidget {
  const _ActivityTab({required this.transactions});

  final List<_WalletTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        const Text(
          'Activity',
          style: TextStyle(
            color: _navy,
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Your recent wallet transactions',
          style: TextStyle(color: Colors.blueGrey.shade600),
        ),
        const SizedBox(height: 22),
        if (transactions.isEmpty)
          const Center(child: Text('No activity yet.'))
        else
          ...transactions.map(
            (transaction) => _TransactionTile(transaction: transaction),
          ),
        const SizedBox(height: 20),
        const _DemoNotice(),
      ],
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.account, required this.onLogout});

  final _WalletAccount account;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        const Text(
          'Profile',
          style: TextStyle(
            color: _navy,
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: _blue.withValues(alpha: 0.1),
                child: Text(
                  account.name.isEmpty ? '?' : account.name[0],
                  style: const TextStyle(
                    color: _blue,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      account.contact,
                      style: TextStyle(color: Colors.blueGrey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _ProfileMenuItem(
          icon: Icons.verified_user_outlined,
          title: 'Account status',
          trailing: 'Demo account',
          onTap: () {},
        ),
        const SizedBox(height: 10),
        _ProfileMenuItem(
          icon: Icons.help_outline,
          title: 'Help and support',
          trailing: '',
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Support is not connected in this demo.'),
            ),
          ),
        ),
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFD84343),
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: Color(0xFFF0CACA)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _DemoNotice(),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: _blue),
        title: Text(
          title,
          style: const TextStyle(
            color: _navy,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: trailing.isEmpty
            ? const Icon(Icons.chevron_right, color: Colors.blueGrey)
            : Text(
                trailing,
                style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 12),
              ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final _WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final color = transaction.incoming ? const Color(0xFF159A76) : _navy;
    final date = transaction.date;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                transaction.incoming
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${transaction.detail} · ${date.day}/${date.month}/${date.year}',
                    style: TextStyle(
                      color: Colors.blueGrey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${transaction.incoming ? '+' : '-'}₱${_formatAmount(transaction.amount)}',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransferDialog extends StatefulWidget {
  const _TransferDialog();

  @override
  State<_TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends State<_TransferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _TransferRequest(
        recipient: _recipientController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Send money'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _InputField(
              controller: _recipientController,
              label: 'Recipient mobile number',
              icon: Icons.phone_iphone,
              keyboardType: TextInputType.phone,
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 10 || digits.length > 13) {
                  return 'Enter a valid PH mobile number';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            _InputField(
              controller: _amountController,
              label: 'Amount (PHP)',
              icon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                final amount = double.tryParse(text);
                if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text) ||
                    amount == null ||
                    !amount.isFinite ||
                    amount <= 0) {
                  return 'Enter a valid amount (up to 2 decimal places)';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Review transfer')),
      ],
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.suffix,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF7F8FB),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE9EDF3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _blue, width: 1.4),
        ),
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF4E4B8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF9A6A08), size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Demo wallet only. No real money is held or transferred. '
              'Account data stays in memory and is cleared when the app closes.',
              style: TextStyle(
                color: Colors.brown.shade700,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletAccount {
  const _WalletAccount({
    required this.name,
    required this.contact,
    required this.password,
  });

  final String name;
  final String contact;
  final String password;
}

class _WalletTransaction {
  const _WalletTransaction({
    required this.title,
    required this.detail,
    required this.amount,
    required this.date,
    required this.incoming,
  });

  final String title;
  final String detail;
  final double amount;
  final DateTime date;
  final bool incoming;
}

class _TransferRequest {
  const _TransferRequest({required this.recipient, required this.amount});

  final String recipient;
  final double amount;
}

String _formatAmount(double amount) {
  final parts = amount.toStringAsFixed(2).split('.');
  final integer = parts.first;
  final buffer = StringBuffer();
  for (var index = 0; index < integer.length; index++) {
    if (index > 0 && (integer.length - index) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(integer[index]);
  }
  return '${buffer.toString()}.${parts.last}';
}
