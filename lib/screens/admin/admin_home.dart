import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../widgets/app_drawer.dart';
import 'admin_dashboard_tab.dart';
import 'admin_disputes_tab.dart';
import 'admin_listings_screen.dart';
import 'admin_rates_tab.dart';
import 'admin_users_tab.dart';
import 'analytics_tab.dart';
import 'activity_screen.dart';
import 'transactions_screen.dart';
import 'wallet_requests_screen.dart';

// Admin home: BottomNavigationBar (5 tabs) + Drawer (listings, payments, activity log).
class AdminHome extends StatefulWidget {
  final AppUser user;
  const AdminHome({super.key, required this.user});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _index = 0;

  static const List<String> _titles = ['Admin hub', 'Users', 'Rates', 'Disputes', 'Analytics'];

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      AdminDashboardTab(goToTab: _goTo),
      const AdminUsersTab(),
      const AdminRatesTab(),
      const AdminDisputesTab(),
      const AnalyticsTab(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      drawer: AppDrawer(
        user: widget.user,
        extra: [
          DrawerEntry(Icons.list_alt, 'All listings', () => const AdminListingsScreen()),
          DrawerEntry(Icons.account_balance_wallet_outlined, 'Wallet requests', () => const WalletRequestsScreen()),
          DrawerEntry(Icons.receipt_long, 'Payments', () => const TransactionsScreen()),
          DrawerEntry(Icons.monitor_heart_outlined, 'Activity log', () => const ActivityScreen()),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _goTo,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Hub'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.price_change_outlined), label: 'Rates'),
          BottomNavigationBarItem(icon: Icon(Icons.report_problem_outlined), label: 'Disputes'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Analytics'),
        ],
      ),
    );
  }
}
