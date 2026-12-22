import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/help_ticket.dart';
import '../models/squad.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';

class SquadChatScreen extends StatefulWidget {
  const SquadChatScreen({
    super.key,
    required this.messages,
    required this.tickets,
    required this.currentProfile,
    required this.onSendMessage,
  });

  final List<ChatMessage> messages;
  final List<HelpTicket> tickets;
  final VolunteerProfile currentProfile;
  final void Function({
    required ChatChannelId channel,
    required String body,
    String? attachmentLabel,
  }) onSendMessage;

  @override
  State<SquadChatScreen> createState() => _SquadChatScreenState();
}

class _SquadChatScreenState extends State<SquadChatScreen> {
  ChatChannelId _selectedChannel = ChatChannelId.allVolunteers;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<ChatMessage> get _channelMessages =>
      widget.messages.where((m) => m.channel == _selectedChannel).toList();

  void _send({String? bodyOverride, String? attachmentLabel}) {
    final text = (bodyOverride ?? _inputController.text).trim();
    if (text.isEmpty && attachmentLabel == null) return;

    widget.onSendMessage(
      channel: _selectedChannel,
      body: text.isEmpty ? 'Shared update: $attachmentLabel' : text,
      attachmentLabel: attachmentLabel,
    );
    if (bodyOverride == null) {
      _inputController.clear();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Color _squadBadgeColor(String squad) {
    final lower = squad.toLowerCase();
    if (lower.contains('youth')) return AppColors.green;
    if (lower.contains('white')) return AppColors.amberDark;
    if (lower.contains('ideal')) return AppColors.navy;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final channelMessages = _channelMessages;
    final topTicket = widget.tickets.isNotEmpty ? widget.tickets.first : null;

    return Column(
      children: [
        // Channel header + horizontal tabs
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Squad Chat',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${channelMessages.length} msgs',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ChatChannelId.values.map((channel) {
                    final selected = _selectedChannel == channel;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(channel.tag),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppColors.navy,
                        backgroundColor: AppColors.background,
                        side: BorderSide(
                          color: selected ? AppColors.navy : AppColors.border,
                        ),
                        labelStyle: theme.textTheme.labelSmall?.copyWith(
                          color:
                              selected ? Colors.white : AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedChannel = channel),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _selectedChannel.description,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Message list
        Expanded(
          child: channelMessages.isEmpty
              ? Center(
                  child: Text(
                    'No messages in ${_selectedChannel.tag} yet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  itemCount: channelMessages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final msg = channelMessages[index];
                    final squadColor = _squadBadgeColor(msg.senderSquad);
                    return _MessageBubble(
                      message: msg,
                      squadColor: squadColor,
                    );
                  },
                ),
        ),

        // Quick-share chips + Input bar
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (topTicket != null)
                        _QuickShareChip(
                          icon: Icons.confirmation_number_outlined,
                          label: 'Share ${topTicket.id}',
                          onTap: () => _send(
                            bodyOverride:
                                'Sharing ticket ${topTicket.id}: ${topTicket.title}',
                            attachmentLabel:
                                '${topTicket.id} · ${topTicket.location}',
                          ),
                        ),
                      const SizedBox(width: 8),
                      _QuickShareChip(
                        icon: Icons.my_location_rounded,
                        label: 'Share Location',
                        onTap: () => _send(
                          bodyOverride:
                              'Sharing live location near ${widget.currentProfile.baseLocation}.',
                          attachmentLabel:
                              'Location · ${widget.currentProfile.baseLocation}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _QuickShareChip(
                        icon: Icons.local_hospital_outlined,
                        label: 'Medical College',
                        onTap: () => _send(
                          bodyOverride:
                              'En route to Medical College Kozhikode, Casualty Block.',
                          attachmentLabel: 'Medical College Kozhikode',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Message ${_selectedChannel.tag}...',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: FilledButton(
                        onPressed: () => _send(),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(46, 46),
                        ),
                        child: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.squadColor});

  final ChatMessage message;
  final Color squadColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMe = message.isMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: AppCard(
          backgroundColor: isMe ? AppColors.navySoft : AppColors.surface,
          borderColor: isMe ? AppColors.navyBorder : AppColors.border,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      isMe ? 'You (${message.senderName})' : message.senderName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: squadColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      message.senderSquad,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: squadColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    message.timestamp,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                message.body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  height: 1.38,
                ),
              ),
              if (message.attachmentLabel != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? AppColors.surface : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.link_rounded,
                        size: 14,
                        color: AppColors.navy,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          message.attachmentLabel!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickShareChip extends StatelessWidget {
  const _QuickShareChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 15, color: AppColors.navy),
      label: Text(label),
      backgroundColor: AppColors.background,
      side: const BorderSide(color: AppColors.border),
      labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
        fontSize: 11.5,
      ),
      onPressed: onTap,
    );
  }
}
