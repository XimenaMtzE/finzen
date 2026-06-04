import 'package:flutter/material.dart';

import '../core/constants/app_layout.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/finzen_drawer.dart';
import '../widgets/finzen_header.dart';
import 'add_budget_screen.dart';
import 'add_goal_screen.dart';
import 'add_transaction_screen.dart';
import 'budgets_screen.dart';
import 'goals_screen.dart';
import 'home_screen.dart';
import 'movements_screen.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int currentIndex = 0;

  final List<Widget> screens = [
    const HomeScreen(),
    const MovementsScreen(),
    const BudgetsScreen(),
    const GoalsScreen(showHeader: false),
    const StatisticsScreen(),
    const ProfileScreen(),
  ];

  final List<String> titles = [
    'Inicio',
    'Movimientos',
    'Presupuestos',
    'Metas',
    'Estadísticas',
    'Perfil',
  ];

  void _selectIndex(int index) {
    setState(() {
      currentIndex = index;
    });
    Navigator.of(context).pop();
  }

  Widget? _buildFloatingActionButton() {
        if (currentIndex == 1) {
      return FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
        onPressed: () {
          NavigationHelper.push(context, const AddTransactionScreen());
        },
      );
    }

        if (currentIndex == 2) {
      return FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
        onPressed: () {
          NavigationHelper.push(context, const AddBudgetScreen());
        },
      );
    }

    if (currentIndex == 3) {
      return FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
        onPressed: () {
          NavigationHelper.push(context, const AddGoalScreen());
        },
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: FinzenDrawer(
        currentIndex: currentIndex,
        onSelectIndex: _selectIndex,
          onSelectGoals: () {
          Navigator.of(context).pop();
          NavigationHelper.push(context, const GoalsScreen());
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: AppLayout.pagePadding,
          child: Column(
            children: [
              FinzenHeader(
                title: titles[currentIndex],
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              Expanded(child: screens[currentIndex]),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: 0.55),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Movimientos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'Presupuestos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_rounded),
            label: 'Metas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Estadísticas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
