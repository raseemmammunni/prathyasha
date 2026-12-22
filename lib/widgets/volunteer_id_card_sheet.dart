import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../models/squad.dart';
import '../services/id_card_pdf_service.dart';
import '../theme/app_theme.dart';

enum _IdCardSide { front, back }

Future<void> showVolunteerIdCardSheet(
  BuildContext context, {
  required VolunteerProfile profile,
  ValueChanged<Uint8List>? onPhotoUpdated,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _VolunteerIdCardSheet(
      initialProfile: profile,
      onPhotoUpdated: onPhotoUpdated,
    ),
  );
}

class _VolunteerIdCardSheet extends StatefulWidget {
  const _VolunteerIdCardSheet({
    required this.initialProfile,
    this.onPhotoUpdated,
  });

  final VolunteerProfile initialProfile;
  final ValueChanged<Uint8List>? onPhotoUpdated;

  @override
  State<_VolunteerIdCardSheet> createState() => _VolunteerIdCardSheetState();
}

class _VolunteerIdCardSheetState extends State<_VolunteerIdCardSheet> {
  late VolunteerProfile _profile = widget.initialProfile;
  _IdCardSide _side = _IdCardSide.front;
  bool _isExportingPdf = false;
  bool _isPickingPhoto = false;
  bool _showFullAadhaar = false;

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 800,
        imageQuality: 88,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _profile = _profile.copyWith(photoBytes: bytes);
      });
      widget.onPhotoUpdated?.call(bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not open photo picker on this device.'),
            backgroundColor: AppColors.navy,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  Future<void> _printOrSavePdf() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);
    try {
      await IdCardPdfService.printOrSavePdf(_profile);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Print / PDF preview is unavailable on this device.'),
            backgroundColor: AppColors.navy,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 520,
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 10, 8),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Digital Volunteer Pass',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Official CR80 wallet size (85.6 × 54 mm) · Print-ready PDF',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close Pass',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<_IdCardSide>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<_IdCardSide>(
                          value: _IdCardSide.front,
                          icon: Icon(Icons.badge_outlined, size: 17),
                          label: Text('Front Side'),
                        ),
                        ButtonSegment<_IdCardSide>(
                          value: _IdCardSide.back,
                          icon: Icon(Icons.flip_to_back_rounded, size: 17),
                          label: Text('Back Side'),
                        ),
                      ],
                      selected: {_side},
                      onSelectionChanged: (s) =>
                          setState(() => _side = s.first),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Exact CR80 (85.6 : 54 ≈ 1.585) landscape wallet card preview
                  AspectRatio(
                    aspectRatio: 85.6 / 54.0,
                    child: _side == _IdCardSide.front
                        ? _IdCardFront(
                            profile: _profile,
                            onTapPhoto: _pickPhoto,
                          )
                        : _IdCardBack(
                            profile: _profile,
                            showFullAadhaar: _showFullAadhaar,
                            onToggleAadhaar: () => setState(
                              () => _showFullAadhaar = !_showFullAadhaar,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Print at 100% scale on A4 card stock, cut along dashed guides, and laminate for lanyard or wallet use.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.2),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPickingPhoto ? null : _pickPhoto,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                        ),
                        icon: _isPickingPhoto
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add_a_photo_outlined, size: 18),
                        label: Text(
                          _profile.photoBytes == null
                              ? 'Add Photo'
                              : 'Change Photo',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isExportingPdf ? null : _printOrSavePdf,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.navy,
                          minimumSize: const Size(0, 46),
                        ),
                        icon: _isExportingPdf
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.print_rounded, size: 18),
                        label: const Text('Print / Save PDF'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close Pass'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdCardFront extends StatelessWidget {
  const _IdCardFront({required this.profile, required this.onTapPhoto});

  final VolunteerProfile profile;
  final VoidCallback onTapPhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.navyBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Official Navy Header Band
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PRATHYASHA · KERALA',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        'VOLUNTEER IDENTITY CARD',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 7.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.9,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: profile.approvalStatus.name == 'approved'
                        ? AppColors.green
                        : profile.approvalStatus.name == 'rejected'
                            ? AppColors.emergencyRed
                            : AppColors.amber,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        profile.approvalStatus.name == 'approved'
                            ? Icons.verified_rounded
                            : profile.approvalStatus.name == 'rejected'
                                ? Icons.cancel_rounded
                                : Icons.schedule_rounded,
                        color: Colors.white,
                        size: 10,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        profile.approvalStatus.pdfLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 7.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Card Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Portrait photo frame + blood group pill
                  Column(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 0.80,
                          child: InkWell(
                            onTap: onTapPhoto,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.navySoft,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.navyBorder,
                                  width: 1.2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: profile.photoBytes != null &&
                                      profile.photoBytes!.isNotEmpty
                                  ? Image.memory(
                                      profile.photoBytes!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          profile.initials,
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(
                                                color: AppColors.navy,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 22,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.navy
                                                .withValues(alpha: 0.08),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            'ADD PHOTO',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color: AppColors.navy,
                                                  fontSize: 6.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emergencyRedSoft,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AppColors.emergencyRedBorder,
                          ),
                        ),
                        child: Text(
                          'BLOOD: ${profile.bloodGroup}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.emergencyRedDark,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),

                  // Details + QR
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            letterSpacing: 0.2,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.greenSoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            profile.squadName.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.green,
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        _MiniField(
                          label: 'DESIGNATION',
                          value: profile.role,
                        ),
                        const SizedBox(height: 4),
                        _MiniField(
                          label: 'BASE / DISTRICT',
                          value: profile.baseLocation,
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _MiniField(
                                    label: 'ID NO.',
                                    value: profile.memberId,
                                    boldValue: true,
                                  ),
                                  const SizedBox(height: 3),
                                  _MiniField(
                                    label: 'VALID THRU',
                                    value: profile.validThru,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: QrImageView(
                                data: IdCardPdfService.qrPayloadFor(profile),
                                version: QrVersions.auto,
                                size: 54,
                                padding: EdgeInsets.zero,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.navy,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dual Official Security Stripe
          const SizedBox(
            height: 7,
            child: Row(
              children: [
                Expanded(flex: 3, child: ColoredBox(color: AppColors.navy)),
                Expanded(flex: 1, child: ColoredBox(color: AppColors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdCardBack extends StatelessWidget {
  const _IdCardBack({
    required this.profile,
    required this.showFullAadhaar,
    required this.onToggleAadhaar,
  });

  final VolunteerProfile profile;
  final bool showFullAadhaar;
  final VoidCallback onToggleAadhaar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.navyBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EMERGENCY VERIFICATION & TERMS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 8.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                Text(
                  profile.memberId,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                    fontSize: 8.2,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: _MiniField(
                                label: 'AADHAAR NO.',
                                value: showFullAadhaar
                                    ? profile.formattedAadhaar
                                    : profile.maskedAadhaar,
                                boldValue: true,
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: onToggleAadhaar,
                              child: Icon(
                                showFullAadhaar
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 13,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      _MiniField(
                        label: 'PHONE',
                        value: profile.phone,
                        boldValue: true,
                      ),
                      const SizedBox(width: 8),
                      _MiniField(
                        label: 'DONOR',
                        value: profile.availableToDonate
                            ? profile.bloodGroup
                            : 'PAUSED',
                        boldValue: true,
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _MiniField(
                    label: 'RESIDENTIAL ADDRESS',
                    value: profile.address.isEmpty
                        ? profile.baseLocation
                        : profile.address,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniField(
                          label: 'SKILLS',
                          value: profile.skills.isEmpty
                              ? 'General Relief Support'
                              : profile.skills.join(' • '),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _MiniField(
                        label: 'VERIFIED BY',
                        value: profile.isIndependent
                            ? 'Self (Individual)'
                            : (profile.verifiedByAuthority ??
                                'Pending Org Consent'),
                        crossAxisAlignment: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navySoft,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '112 ERSS  •  108 Ambulance  •  1070 KSDMA  •  1077 District EOC',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.navy,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SignatureBox(label: 'HOLDER SIGNATURE'),
                      _SignatureBox(label: 'AUTHORIZED SIGNATORY'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 7,
            child: Row(
              children: [
                Expanded(flex: 3, child: ColoredBox(color: AppColors.navy)),
                Expanded(flex: 1, child: ColoredBox(color: AppColors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniField extends StatelessWidget {
  const _MiniField({
    required this.label,
    required this.value,
    this.boldValue = false,
    this.maxLines = 1,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String label;
  final String value;
  final bool boldValue;
  final int maxLines;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            fontSize: 6.3,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.45,
            height: 1.1,
          ),
        ),
        Text(
          value,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textPrimary,
            fontSize: boldValue ? 8.8 : 8.2,
            fontWeight: boldValue ? FontWeight.w800 : FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _SignatureBox extends StatelessWidget {
  const _SignatureBox({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(width: 96, height: 1, color: AppColors.navyBorder),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            fontSize: 6.5,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
