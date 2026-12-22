import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Full-screen Emergency Visual SOS Beacon / Flashlight Strobe & Morse alert.
/// Works safely on Web, Android, and iOS without requiring camera hardware.
class SosStrobeScreen extends StatefulWidget {
  const SosStrobeScreen({super.key, this.initialTorchMode = false});

  final bool initialTorchMode;

  @override
  State<SosStrobeScreen> createState() => _SosStrobeScreenState();
}

class _SosStrobeScreenState extends State<SosStrobeScreen> {
  // Morse timing units for "... --- ..."
  static const List<bool> _morsePattern = [
    true, false, true, false, true, false, false, // S
    true, true, false, true, true, false, true, true, false, false, // O
    true, false, true, false, true, false, false, false, // S
  ];

  late bool _torchMode = widget.initialTorchMode;
  bool _isFlashing = true;
  bool _lit = true;
  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startPattern();
  }

  void _startPattern() {
    _timer?.cancel();
    if (_torchMode) {
      setState(() => _lit = true);
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 220), (_) {
      if (!mounted || !_isFlashing) return;
      final nextLit = _morsePattern[_step % _morsePattern.length];
      _step++;
      if (nextLit && !_lit) {
        HapticFeedback.mediumImpact();
      }
      setState(() => _lit = nextLit);
    });
  }

  void _toggleMode(bool torch) {
    setState(() {
      _torchMode = torch;
      _isFlashing = true;
    });
    _startPattern();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = _torchMode
        ? Colors.white
        : (_isFlashing && _lit ? AppColors.emergencyRed : Colors.black);
    final fg = _torchMode ? AppColors.navy : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    _torchMode ? 'SCREEN TORCH' : 'SOS MORSE BEACON',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: fg,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton.filled(
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: fg.withValues(alpha: 0.16),
                      foregroundColor: fg,
                    ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const Spacer(),
              Icon(
                _torchMode
                    ? Icons.flashlight_on_rounded
                    : Icons.campaign_rounded,
                size: 88,
                color: fg,
              ),
              const SizedBox(height: 16),
              Text(
                _torchMode ? 'BRIGHT LIGHT ACTIVE' : '• • •  — — —  • • •',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: fg,
                  fontSize: _torchMode ? 24 : 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _torchMode
                    ? 'Raise phone brightness for maximum illumination during power outages.'
                    : 'Hold screen toward rescue teams or rooftops to signal SOS visually.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: fg.withValues(alpha: 0.85),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _toggleMode(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: fg,
                        side: BorderSide(color: fg.withValues(alpha: 0.6)),
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.flare_rounded, size: 18),
                      label: const Text('SOS Strobe'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _toggleMode(true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: fg,
                        side: BorderSide(color: fg.withValues(alpha: 0.6)),
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.flashlight_on_rounded, size: 18),
                      label: const Text('Torch'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: fg,
                    foregroundColor: _torchMode
                        ? Colors.white
                        : AppColors.navy,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text('Exit Emergency Signal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
