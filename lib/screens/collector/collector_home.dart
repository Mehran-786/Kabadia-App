import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../common/wallet_screen.dart';
import 'browse_tab.dart';
import 'earnings_screen.dart';
import 'jobs_tab.dart';
import 'my_bids_tab.dart';

// Home of a collector: BottomNavigationBar (4 tabs) + Drawer for the other pages.
class CollectorHome extends StatefulWidget {
  final AppUser user;
  final VoidCallback onProfileChanged;
  const CollectorHome({super.key, required this.user, required this.onProfileChanged});

  @override
  State<CollectorHome> createState() => _CollectorHomeState();
}

class _CollectorHomeState extends State<CollectorHome> {
  int _index = 0;

  static const List<String> _titles = ['Browse scrap', 'My bids', 'My jobs', 'Wallet'];

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final pages = <Widget>[
      BrowseTab(approved: user.isApproved),
      const MyBidsTab(),
      const JobsTab(),
      const WalletScreen(isSeller: false),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      drawer: AppDrawer(
        user: user,
        extra: [DrawerEntry(Icons.star_outline, 'Pickups and ratings', () => const EarningsScreen())],
      ),
      body: Column(
        children: [
          if (!user.isApproved)
            Container(
              width: double.infinity,
              color: user.verificationStatus == 'rejected' ? AppColors.red100 : AppColors.yellow100,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      user.verificationStatus == 'rejected'
                          ? 'Your collector account was rejected by the admin.'
                          : 'Your account is waiting for admin approval.',
                      style: TextStyle(color: user.verificationStatus == 'rejected' ? AppColors.red : AppColors.yellow700),
                    ),
                  ),
                  TextButton(onPressed: widget.onProfileChanged, child: const Text('Check again')),
                ],
              ),
            ),
          // the tab is rebuilt each time you open it, so it shows fresh data
          Expanded(child: pages[_index]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Browse'),
          BottomNavigationBarItem(icon: Icon(Icons.gavel), label: 'My bids'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping_outlined), label: 'Jobs'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Wallet'),
        ],
      ),
    );
  }
}
