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
                itemCount: 12, // For now, 12 levels
                itemBuilder: (context, index) {
                  final levelId = 'level_${index + 1}';
                  final isCompleted = appState.isLevelCompleted(levelId);
                  
                  return InkWell(
                    onTap: () => context.push('/game/$levelId'),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.cyanAccent.withValues(alpha: 0.2) : Colors.white10,
                        border: Border.all(
                          color: isCompleted ? Colors.cyanAccent : Colors.white24,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isCompleted ? Colors.cyanAccent : Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: Colors.white12, height: 48),
            const Text(
              'SETTINGS',
              style: TextStyle(color: Colors.white70, letterSpacing: 2, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.speed, color: Colors.white54, size: 20),
                const SizedBox(width: 16),
                const Text('Speed', style: TextStyle(color: Colors.white, fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: appState.backgroundSpeed,
                    min: 0.5,
                    max: 3.0,
                    onChanged: (v) => appState.backgroundSpeed = v,
                    activeColor: Colors.cyanAccent,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.density_medium, color: Colors.white54, size: 20),
                const SizedBox(width: 16),
                const Text('Density', style: TextStyle(color: Colors.white, fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: appState.lineDensity,
                    min: 0.5,
                    max: 3.0,
                    onChanged: (v) => appState.lineDensity = v,
                    activeColor: Colors.cyanAccent,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.waves, color: Colors.white54, size: 20),
                const SizedBox(width: 16),
                const Text('Distort', style: TextStyle(color: Colors.white, fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: appState.distortion,
                    min: 0.5,
                    max: 3.0,
                    onChanged: (v) => appState.distortion = v,
                    activeColor: Colors.cyanAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
