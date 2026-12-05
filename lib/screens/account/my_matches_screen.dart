import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class MyMatchesScreen extends StatefulWidget {
  final int initialTab;
  const MyMatchesScreen({super.key, this.initialTab = 1});

  @override
  State<MyMatchesScreen> createState() => _MyMatchesScreenState();
}

class _MyMatchesScreenState extends State<MyMatchesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Matches'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.transparent,
          labelColor: AppColors.accentOrange,
          unselectedLabelColor: Colors.white,
          labelStyle: const TextStyle(fontFamily: 'Rajdhani', fontSize: 16, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'ONGOING'),
            Tab(text: 'UPCOMING'),
            Tab(text: 'RESULTS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          Center(child: Text('No Ongoing Match Found.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
          Center(child: Text('No Upcoming Match Found.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
          Center(child: Text('No Completed Match Found.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
