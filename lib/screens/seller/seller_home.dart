import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../widgets/app_drawer.dart';
import '../common/wallet_screen.dart';
import 'history_tab.dart';
import 'my_listings_tab.dart';
import 'new_listing_screen.dart';
import 'schedules_screen.dart';
import 'seller_dashboard_tab.dart';

// Home of a household / business seller: BottomNavigationBar (5 tabs) + Drawer.
class SellerHome extends StatefulWidget {
  final AppUser user;
  final VoidCallback onProfileChanged;
  const SellerHome({super.key, required this.user, required this.onProfileChanged});

  @override
  State<SellerHome> createState() => _SellerHomeState();
}

class _SellerHomeState extends State<SellerHome> {
  int _index = 0;
  // Changing this key rebuilds the "My listings" tab so it loads fresh data.
  int _listingsVersion = 0;

  static const List<String> _titles = ['Dashboard', 'My listings', 'New listing', 'Wallet', 'Sales history'];

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final pages = <Widget>[
      SellerDashboardTab(user: user, goToTab: _goTo, onCheckApproval: widget.onProfileChanged),
      MyListingsTab(key: ValueKey('listings$_listingsVersion')),
      NewListingScreen(
        approved: user.isApproved,
        onCreated: () => setState(() {
          _listingsVersion++;
          _index = 1;
        }),
      ),
      const WalletScreen(isSeller: true),
      const HistoryTab(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      drawer: AppDrawer(
        user: user,
        extra: [
          if (user.role == 'business') DrawerEntry(Icons.event_repeat, 'Weekly pickups', () => const SchedulesScreen()),
        ],
      ),
      // The New listing form stays alive (Offstage) so typed text is not lost;
      // the other tabs are rebuilt each time you open them, so they show fresh data.
      body: Stack(
        children: [
          Offstage(offstage: _index != 2, child: pages[2]),
          if (_index != 2) pages[_index],
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _goTo,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Listings'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'New'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
