import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- added
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <-- added

import 'package:task_manager/ui/screens/new_task_screen.dart';
import 'package:task_manager/ui/screens/progress_task_screen.dart';

import '../widgets/tm_app_bar.dart';
import 'cancelled_task_screen.dart';
import 'completed_task_screen.dart';

class MainNavBarHolderScreen extends StatefulWidget {
  const MainNavBarHolderScreen({super.key});
  static const String name = "/dashboard";

  @override
  State<MainNavBarHolderScreen> createState() => _MainNavBarHolderScreenState();
}

class _MainNavBarHolderScreenState extends State<MainNavBarHolderScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    NewTaskScreen(),
    ProgressTaskScreen(),
    CancelledTaskScreen(),
    CompletedTaskScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Reuse the global provider instance registered in TaskManagerApp
    final globalProvider = context.read<NewTaskListProvider>();

    return ChangeNotifierProvider<NewTaskListProvider>.value(
      value: globalProvider,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: const TMAppBar(),
          body: _screens[_selectedIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.new_label_outlined), label: "New"),
              NavigationDestination(icon: Icon(Icons.refresh), label: "Progress"),
              NavigationDestination(icon: Icon(Icons.close), label: "Cancelled"),
              NavigationDestination(icon: Icon(Icons.done), label: "Completed"),
            ],
          ),
        ),
      ),
    );
  }
}
