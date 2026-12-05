import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class MyRewardsScreen extends StatelessWidget {
  const MyRewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Rewards')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _rewardCard(
              header: 'MY REWARDS SUMMARY',
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: const [
                        Text('Rewards', style: TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('0', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Earnings', style: TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Row(
                          children: const [
                            Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                            SizedBox(width: 6),
                            Text('0', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _rewardCard(
              header: 'MY REWARDS LIST',
              child: Column(
                children: [
                  Container(
                    color: const Color(0xFF333333),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: const [
                        Text('Date', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                        Text('Rewards', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                        Text('Earnings', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No Rewards Yet.', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rewardCard({required String header, required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: AppColors.appBarBg,
            child: Center(
              child: Text(header, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          Container(width: double.infinity, color: Colors.white, child: child),
        ],
      ),
    );
  }
}
