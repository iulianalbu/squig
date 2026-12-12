import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:squig/core/presentation/squig_shell.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SquigShell(
      currentIndex: -1, // No nav active
      title: 'SETTINGS',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 130, 24, 100),
        children: [
          _buildSectionHeader('AUDIO'),
          _buildSettingToggle('Sound Effects', true),
          _buildSettingToggle('Ambient Music', true),
          const SizedBox(height: 32),
          _buildSectionHeader('HAPTICS'),
          _buildSettingToggle('Tactile Feedback', true),
          _buildSettingToggle('Success Vibration', true),
          const SizedBox(height: 32),
          _buildSectionHeader('GAMEPLAY'),
          _buildSettingToggle('Show Hints UI', true),
          _buildSettingToggle('Immersive Mode', true),
          const SizedBox(height: 48),
          _buildOverlayButton('RESET PROGRESS', Colors.redAccent, () {}),
        ],
      ),
    );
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

  Widget _buildSettingToggle(String label, bool value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151D1D).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
          ),
          Switch(
            value: value,
            onChanged: (v) {},
            activeThumbColor: const Color(0xFF00DDDD),
            activeTrackColor: const Color(0xFF00DDDD).withValues(alpha: 0.2),
            inactiveThumbColor: Colors.white24,
            inactiveTrackColor: Colors.white10,
          ),
        ],
      ),
    );
  }

  Widget _buildOverlayButton(String label, Color color, VoidCallback onPressed) {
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
        style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 2)
      ),
    );
  }
}
