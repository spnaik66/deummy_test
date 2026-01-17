import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/countdown_service.dart';

class CountdownTimer extends StatelessWidget {
  const CountdownTimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CountdownService>(
      builder: (context, service, child) {
        return Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Consumer<CountdownService>(
                  builder: (ctx, svc, child) {
                    var target = svc.targetDate;
                    return Text(
                      'Countdown to ${target.year}-${target.month}-${target.day}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    service.formattedTime,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate(
                    onPlay: (controller) => controller.repeat(),
                  ).shimmer(
                    duration: const Duration(seconds: 2),
                    color: Colors.deepPurple.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Time remaining until target date',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn().scale();
      },
    );
  }
} 