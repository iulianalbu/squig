import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('SQUIG', style: TextStyle(letterSpacing: 4, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Levels Completed: ${appState.completedLevelsCount}',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: 30, // Show 30 levels for now
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isUnlocked = appState.isLevelUnlocked(levelNumber);
                  final isCompleted = appState.isLevelCompleted(levelNumber);
                  
                  return InkWell(
                    onTap: isUnlocked ? () => context.push('/game/$levelNumber') : null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCompleted 
                            ? Colors.cyanAccent.withValues(alpha: 0.15) 
                            : isUnlocked 
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black26,
                        border: Border.all(
                          color: isCompleted 
                              ? Colors.cyanAccent 
                              : isUnlocked 
                                  ? Colors.white38 
                                  : Colors.white10,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$levelNumber',
                            style: TextStyle(
                              color: isUnlocked ? Colors.white : Colors.white24,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!isUnlocked)
                            const Icon(Icons.lock, color: Colors.white12, size: 20),
                          if (isCompleted)
                            const Positioned(
                              top: 4,
                              right: 4,
                              child: Icon(Icons.check_circle, color: Colors.cyanAccent, size: 16),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
