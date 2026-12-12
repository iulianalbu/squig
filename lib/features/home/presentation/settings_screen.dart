import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:squig/domain/models/app_state.dart';
import 'package:squig/core/presentation/squig_shell.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    Widget toggle(String label, Setting s) => _buildSettingToggle(
      label,
      appState.setting(s),
      (v) => appState.setSetting(s, v),
    );
    return SquigShell(
      currentIndex: -1, // No nav active
      title: 'SETTINGS',
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          24,
          SquigShell.headerHeight(context) + 20,
          24,
          SquigShell.navHeight(context) + 24,
        ),
        children: [
          _buildSectionHeader('AUDIO'),
          toggle('Sound Effects', Setting.soundEffects),
          toggle('Ambient Music', Setting.ambientMusic),
          const SizedBox(height: 32),
          _buildSectionHeader('HAPTICS'),
          toggle('Tactile Feedback', Setting.tactileFeedback),
          toggle('Success Vibration', Setting.successVibration),
          const SizedBox(height: 32),
          _buildSectionHeader('GAMEPLAY'),
          toggle('Show Hints UI', Setting.showHints),
          toggle('Immersive Mode', Setting.immersiveMode),
          const SizedBox(height: 48),
          _buildOverlayButton(
            'RESET PROGRESS',
            Colors.redAccent,
            () => _confirmReset(context, appState),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D1515),
        title: Text(
          'Reset progress?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'All completed levels and best scores will be erased. This cannot be undone.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('RESET'),
          ),
        ],
      ),
    );
    if (confirmed == true) appState.resetProgress();
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title,
        style: GoogleFonts.jetBrainsMono(
          color: const Color(0xFF00DDDD).withValues(alpha: 0.6),
          fontSize: 12,
          letterSpacing: 4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSettingToggle(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    // Whole row toggles and reads as one named switch.
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(
          label,
          style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        tileColor: const Color(0xFF151D1D).withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white10),
        ),
        activeThumbColor: const Color(0xFF00DDDD),
        activeTrackColor: const Color(0xFF00DDDD).withValues(alpha: 0.2),
        inactiveThumbColor: Colors.white24,
        inactiveTrackColor: Colors.white10,
      ),
    );
  }

  Widget _buildOverlayButton(
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: color,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        style: GoogleFonts.jetBrainsMono(
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
