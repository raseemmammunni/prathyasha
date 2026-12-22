import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/radio_channel.dart';
import '../models/squad.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

class WalkieTalkieScreen extends StatefulWidget {
  const WalkieTalkieScreen({
    super.key,
    required this.transmissions,
    required this.currentProfile,
    required this.onAddTransmission,
  });

  final List<RadioTransmission> transmissions;
  final VolunteerProfile currentProfile;
  final ValueChanged<RadioTransmission> onAddTransmission;

  @override
  State<WalkieTalkieScreen> createState() => _WalkieTalkieScreenState();
}

class _WalkieTalkieScreenState extends State<WalkieTalkieScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  RadioChannel _selectedChannel = MockData.radioChannels.first;
  bool _isOnlineRelay = true;
  bool _isTransmitting = false;
  int _txSeconds = 0;
  Timer? _txTimer;
  String? _playingClipId;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void dispose() {
    _txTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTalking() {
    if (_isTransmitting) return;
    setState(() {
      _isTransmitting = true;
      _txSeconds = 1;
    });
    _pulseController.repeat(reverse: true);
    _txTimer?.cancel();
    _txTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _txSeconds += 1);
    });
  }

  void _stopTalking() {
    if (!_isTransmitting) return;
    _txTimer?.cancel();
    _pulseController.stop();
    _pulseController.reset();

    final duration = _txSeconds.clamp(1, 59);
    setState(() {
      _isTransmitting = false;
      _txSeconds = 0;
    });

    final now = TimeOfDay.now();
    final formatted =
        '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    widget.onAddTransmission(
      RadioTransmission(
        id: 'TX-${DateTime.now().millisecondsSinceEpoch % 10000}',
        channelId: _selectedChannel.id,
        senderName: widget.currentProfile.name,
        senderSquad: widget.currentProfile.squadName,
        timestamp: formatted,
        durationSeconds: duration,
        transcriptPreview:
            'Voice clip broadcast on ${_selectedChannel.displayTitle} (${_isOnlineRelay ? 'Online Relay' : 'BLE Mesh'}).',
        isMe: true,
      ),
    );
  }

  void _sendSosBeacon() {
    final now = TimeOfDay.now();
    final formatted =
        '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

    widget.onAddTransmission(
      RadioTransmission(
        id: 'SOS-${DateTime.now().millisecondsSinceEpoch % 10000}',
        channelId: _selectedChannel.id,
        senderName: widget.currentProfile.name,
        senderSquad: widget.currentProfile.squadName,
        timestamp: formatted,
        durationSeconds: 3,
        transcriptPreview:
            'SOS BEACON triggered from ${widget.currentProfile.baseLocation} on ${_selectedChannel.code}.',
        isSosBeacon: true,
        isMe: true,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'SOS Beacon broadcast on ${_selectedChannel.displayTitle}.',
          ),
          backgroundColor: AppColors.emergencyRed,
        ),
      );
  }

  void _togglePlayClip(String id) {
    setState(() {
      _playingClipId = _playingClipId == id ? null : id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final channelLogs = widget.transmissions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Header + Connection mode toggle
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Walkie-Talkie',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tactical Push-to-Talk (PTT) squad radio preview',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => setState(() => _isOnlineRelay = !_isOnlineRelay),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: StatusPill(
                label: _isOnlineRelay
                    ? 'ONLINE RELAY'
                    : 'OFFLINE MESH BLE',
                icon: _isOnlineRelay
                    ? Icons.wifi_tethering_rounded
                    : Icons.bluetooth_searching_rounded,
                foregroundColor:
                    _isOnlineRelay ? AppColors.green : AppColors.amberDark,
                backgroundColor: _isOnlineRelay
                    ? AppColors.greenSoft
                    : AppColors.amberSoft,
                borderColor: _isOnlineRelay
                    ? AppColors.greenBorder
                    : AppColors.amberBorder,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Channel Selector
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Active Channel',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_selectedChannel.activeListeners} listening',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < MockData.radioChannels.length; i++) ...[
                _RadioChannelTile(
                  channel: MockData.radioChannels[i],
                  selected: _selectedChannel.id == MockData.radioChannels[i].id,
                  onTap: () => setState(
                    () => _selectedChannel = MockData.radioChannels[i],
                  ),
                ),
                if (i < MockData.radioChannels.length - 1)
                  const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // PTT Tactical Console
        AppCard(
          backgroundColor: AppColors.navy,
          borderColor: _isTransmitting ? AppColors.emergencyRed : AppColors.navy,
          borderWidth: _isTransmitting ? 2 : 1,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _isTransmitting
                          ? AppColors.emergencyRed
                          : const Color(0xFF66BB6A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _isTransmitting
                          ? 'TRANSMITTING ON ${_selectedChannel.code} · 0:${_txSeconds.toString().padLeft(2, '0')}'
                          : _selectedChannel.displayTitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _isOnlineRelay
                    ? 'Online Relay active · Hold button to speak'
                    : 'Offline Mesh BLE Preview · Local relay hops',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 22),

              // Large Animated Hold-to-Talk Circular PTT Button
              GestureDetector(
                onTapDown: (_) => _startTalking(),
                onTapUp: (_) => _stopTalking(),
                onTapCancel: _stopTalking,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulse = _isTransmitting ? _pulseController.value : 0.0;
                    return Container(
                      width: 176,
                      height: 176,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (_isTransmitting
                                ? AppColors.emergencyRed
                                : Colors.white)
                            .withValues(alpha: 0.08 + pulse * 0.14),
                      ),
                      child: Container(
                        width: 144 + (pulse * 8),
                        height: 144 + (pulse * 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isTransmitting
                              ? AppColors.emergencyRed
                              : const Color(0xFF1E3F73),
                          border: Border.all(
                            color: _isTransmitting
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            width: 3,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isTransmitting
                            ? Icons.graphic_eq_rounded
                            : Icons.mic_rounded,
                        color: Colors.white,
                        size: 46,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isTransmitting ? 'RELEASE' : 'HOLD TO TALK',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // SOS Beacon button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _sendSosBeacon,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emergencyRed,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.campaign_rounded, size: 20),
                  label: const Text('SOS Beacon'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Recent Voice-Clip Log
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Voice-Clip Log',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                ),
              ),
            ),
            Text(
              '${channelLogs.length} clips',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        for (var i = 0; i < channelLogs.length; i++) ...[
          _TransmissionLogCard(
            tx: channelLogs[i],
            isPlaying: _playingClipId == channelLogs[i].id,
            onTogglePlay: () => _togglePlayClip(channelLogs[i].id),
          ),
          if (i < channelLogs.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _RadioChannelTile extends StatelessWidget {
  const _RadioChannelTile({
    required this.channel,
    required this.selected,
    required this.onTap,
  });

  final RadioChannel channel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navySoft : AppColors.background,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.navy : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                channel.code,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? Colors.white : AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    channel.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${channel.frequencyLabel} · ${channel.zone}',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.navy : AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransmissionLogCard extends StatelessWidget {
  const _TransmissionLogCard({
    required this.tx,
    required this.isPlaying,
    required this.onTogglePlay,
  });

  final RadioTransmission tx;
  final bool isPlaying;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = tx.isSosBeacon ? AppColors.emergencyRed : AppColors.navy;

    return AppCard(
      borderColor:
          tx.isSosBeacon ? AppColors.emergencyRedBorder : AppColors.border,
      backgroundColor:
          tx.isSosBeacon ? AppColors.emergencyRedSoft : AppColors.surface,
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton.filled(
            onPressed: onTogglePlay,
            style: IconButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
            ),
            icon: Icon(
              isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      tx.isMe ? 'You (${tx.senderName})' : tx.senderName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    StatusPill(
                      label: tx.channelId,
                      foregroundColor: accent,
                      backgroundColor: AppColors.surface,
                      borderColor: accent.withValues(alpha: 0.28),
                      dense: true,
                    ),
                    if (tx.isSosBeacon) StatusPill.urgent('SOS BEACON'),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  tx.transcriptPreview,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${tx.senderSquad} · ${tx.timestamp} · ${tx.durationLabel}${isPlaying ? ' · Playing...' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
