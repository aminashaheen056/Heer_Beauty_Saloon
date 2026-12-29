import 'package:flutter/material.dart';

import '../../theme/heer_theme.dart';
import '../appointment/my_appointment_screen.dart';
import '../gallery&offer/gallery_screen.dart';
import '../gallery&offer/offer_screen.dart';
import '../home/home_screen.dart';
import '../profile_setting/my_profile.dart';

/// Tab indices for the customer panel bottom navigation shell.
class CustomerTab {
  CustomerTab._();

  static const int home = 0;
  static const int appointments = 1;
  static const int gallery = 2;
  static const int offers = 3;
  static const int profile = 4;
}

/// Provides access to the enclosing [CustomerNavShell] so child screens can
/// switch top-level tabs without pushing duplicate routes or nav bars.
class CustomerNavScope extends InheritedWidget {
  final int currentIndex;
  final ValueChanged<int> goToTab;

  const CustomerNavScope({
    super.key,
    required this.currentIndex,
    required this.goToTab,
    required super.child,
  });

  static CustomerNavScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CustomerNavScope>();
  }

  @override
  bool updateShouldNotify(CustomerNavScope oldWidget) =>
      oldWidget.currentIndex != currentIndex;
}

/// Reusable bottom navigation bar for the customer panel only.
class CustomerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: HeerColors.white,
        border: Border(
          top: BorderSide(color: HeerColors.softBeige, width: 1),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: HeerColors.white,
        elevation: 0,
        selectedItemColor: HeerColors.darkMocha,
        unselectedItemColor: HeerColors.mutedBrown,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 11.5,
        ),
        currentIndex: currentIndex,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library_outlined),
            activeIcon: Icon(Icons.photo_library),
            label: 'Gallery',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer_outlined),
            activeIcon: Icon(Icons.local_offer),
            label: 'Offers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Parent navigation shell keeping customer navigation persistent across
/// Home, Appointments, Gallery, Offers, and Profile.
/// Admin screens are strictly excluded from this shell.
class CustomerNavShell extends StatefulWidget {
  final int initialIndex;

  const CustomerNavShell({
    super.key,
    this.initialIndex = CustomerTab.home,
  });

  @override
  State<CustomerNavShell> createState() => _CustomerNavShellState();
}

class _CustomerNavShellState extends State<CustomerNavShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
  }

  void _goToTab(int index) {
    final safeIndex = index.clamp(0, 4);
    if (safeIndex == _currentIndex) return;
    setState(() => _currentIndex = safeIndex);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentIndex == CustomerTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != CustomerTab.home) {
          setState(() => _currentIndex = CustomerTab.home);
        }
      },
      child: CustomerNavScope(
        currentIndex: _currentIndex,
        goToTab: _goToTab,
        child: Scaffold(
          backgroundColor: HeerColors.warmCream,
          body: IndexedStack(
            index: _currentIndex,
            children: const [
              HomeScreen(),
              MyAppointmentScreen(),
              GalleryScreen(),
              OfferScreen(),
              MyProfileScreen(),
            ],
          ),
          bottomNavigationBar: CustomerBottomNavBar(
            currentIndex: _currentIndex,
            onTap: _goToTab,
          ),
        ),
      ),
    );
  }
}
