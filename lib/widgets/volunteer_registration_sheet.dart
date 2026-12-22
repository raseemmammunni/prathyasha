import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/mock_data.dart';
import '../models/help_ticket.dart';
import '../models/organization.dart';
import '../models/squad.dart';
import '../theme/app_theme.dart';

Future<VolunteerProfile?> showVolunteerRegistrationSheet(
  BuildContext context, {
  VolunteerProfile? existingProfile,
  List<String>? organizationOptions,
}) {
  return showModalBottomSheet<VolunteerProfile>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => VolunteerRegistrationSheet(
      existingProfile: existingProfile,
      organizationOptions: organizationOptions,
    ),
  );
}

class VolunteerRegistrationSheet extends StatefulWidget {
  const VolunteerRegistrationSheet({
    super.key,
    this.existingProfile,
    this.organizationOptions,
  });

  final VolunteerProfile? existingProfile;
  final List<String>? organizationOptions;

  @override
  State<VolunteerRegistrationSheet> createState() =>
      _VolunteerRegistrationSheetState();
}

class _VolunteerRegistrationSheetState
    extends State<VolunteerRegistrationSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _areaController;
  late final TextEditingController _aadhaarController;

  late final List<String> _orgOptions;
  late String _selectedSquad;
  late String _selectedBloodGroup;
  late bool _availableToDonate;
  late Set<String> _selectedSkills;
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProfile;
    _orgOptions = widget.organizationOptions ?? MockData.registrationSquadOptions;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
    _areaController = TextEditingController(text: existing?.baseLocation ?? '');
    _aadhaarController = TextEditingController(
      text: existing?.aadhaarNumber.replaceAll(RegExp(r'\D'), '') ?? '',
    );
    _selectedSquad = existing != null && _orgOptions.contains(existing.squadName)
        ? existing.squadName
        : _orgOptions.first;
    _selectedBloodGroup = existing != null &&
            kBloodGroups.contains(existing.bloodGroup)
        ? existing.bloodGroup
        : 'O+';
    _availableToDonate = existing?.availableToDonate ?? true;
    _photoBytes = existing?.photoBytes;
    _selectedSkills = existing != null
        ? existing.skills
            .where((s) => MockData.registrationSkillOptions.contains(s))
            .toSet()
        : {'First Aid', 'Bike'};
    if (_selectedSkills.isEmpty) {
      _selectedSkills = {'First Aid'};
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 800,
        imageQuality: 88,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Photo picker unavailable on this device.'),
            backgroundColor: AppColors.navy,
          ),
        );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _areaController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (_selectedSkills.contains(skill)) {
        if (_selectedSkills.length > 1) {
          _selectedSkills.remove(skill);
        }
      } else {
        _selectedSkills.add(skill);
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.existingProfile;
    final skillsList = _selectedSkills.toList();
    if (_availableToDonate) {
      skillsList.add('Blood Donor ($_selectedBloodGroup)');
    }

    final isIndependent = _selectedSquad == 'Independent Volunteer';
    final keepExistingApproval = existing != null &&
        existing.squadName == _selectedSquad &&
        existing.approvalStatus == VolunteerApprovalStatus.approved;

    final approvalStatus = isIndependent
        ? VolunteerApprovalStatus.independent
        : keepExistingApproval
            ? VolunteerApprovalStatus.approved
            : VolunteerApprovalStatus.pendingOrg;

    final cleanAadhaar =
        _aadhaarController.text.replaceAll(RegExp(r'\D'), '');

    final profile = VolunteerProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      aadhaarNumber: cleanAadhaar,
      role: isIndependent
          ? 'Community Responder'
          : 'Member · ${_areaController.text.trim()}',
      squadName: _selectedSquad,
      baseLocation: _areaController.text.trim(),
      memberId: existing?.memberId ?? 'PRY-KL-5190',
      isVerified: approvalStatus == VolunteerApprovalStatus.approved,
      approvalStatus: approvalStatus,
      verifiedByAuthority: keepExistingApproval
          ? existing.verifiedByAuthority
          : null,
      skills: skillsList,
      requestsFulfilled: existing?.requestsFulfilled ?? 0,
      mealsServed: existing?.mealsServed ?? 0,
      bloodUnits: existing?.bloodUnits ?? 0,
      onDuty: true,
      bloodGroup: _selectedBloodGroup,
      availableToDonate: _availableToDonate,
      validThru: existing?.validThru ?? 'DEC 2027',
      photoBytes: _photoBytes,
    );

    Navigator.of(context).pop(profile);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isIndependent = _selectedSquad == 'Independent Volunteer';

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          maxWidth: 640,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 14),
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.greenSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.greenBorder),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.how_to_reg_rounded,
                          color: AppColors.green,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.existingProfile == null
                                  ? 'Join as a Volunteer'
                                  : 'Volunteer Registration',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Photo, address & Aadhaar appear on your CR80 ID Card',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ID Card Photo Upload Row
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius:
                              BorderRadius.circular(AppRadii.control),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppColors.navySoft,
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: AppColors.navyBorder),
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.center,
                              child: _photoBytes != null &&
                                      _photoBytes!.isNotEmpty
                                  ? Image.memory(
                                      _photoBytes!,
                                      fit: BoxFit.cover,
                                      width: 50,
                                      height: 60,
                                    )
                                  : const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.navy,
                                      size: 28,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Passport-Style Photo',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Displayed on your printable CR80 Volunteer ID',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: _pickPhoto,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.add_a_photo_outlined,
                                size: 16,
                              ),
                              label: Text(
                                _photoBytes == null ? 'Upload' : 'Change',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          hintText: 'e.g. Anandu Krishnan',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Please enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          hintText: '+91 98470 XXXXX',
                          prefixIcon: Icon(Icons.call_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 7)
                            ? 'Please enter a valid phone number'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Residential Address',
                          hintText: 'House Name/No., Street, Post Office, PIN',
                          prefixIcon: Icon(Icons.home_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? 'Please enter your full residential address'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _areaController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'District / Area',
                          hintText: 'e.g. Kondotty, Malappuram',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Please enter your district or area'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _aadhaarController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Aadhaar Number (12 digits)',
                          hintText: 'e.g. 482910387412',
                          helperText: 'Masked on public ID preview; used for authority verification',
                          prefixIcon: Icon(Icons.credit_card_outlined),
                        ),
                        validator: (v) {
                          final digits =
                              (v ?? '').replaceAll(RegExp(r'\D'), '');
                          if (digits.length != 12) {
                            return 'Please enter a valid 12-digit Aadhaar number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Organization / Squad Affiliation',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedSquad,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                        items: _orgOptions
                            .map(
                              (squad) => DropdownMenuItem<String>(
                                value: squad,
                                child: Text(squad),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedSquad = value);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: isIndependent
                              ? AppColors.surfaceMuted
                              : AppColors.amberSoft,
                          borderRadius:
                              BorderRadius.circular(AppRadii.control),
                          border: Border.all(
                            color: isIndependent
                                ? AppColors.border
                                : AppColors.amberBorder,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isIndependent
                                  ? Icons.info_outline_rounded
                                  : Icons.verified_user_outlined,
                              size: 18,
                              color: isIndependent
                                  ? AppColors.textSecondary
                                  : AppColors.amberDark,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isIndependent
                                    ? 'Independent volunteers do not need organization authority approval and are shown as Individual (Self-Registered).'
                                    : 'Requires consent & verification by $_selectedSquad\'s authorized authority in the Organization Portal before receiving a VERIFIED ID badge.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isIndependent
                                      ? AppColors.textSecondary
                                      : AppColors.amberDark,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Blood Group', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kBloodGroups.map((group) {
                          final selected = _selectedBloodGroup == group;
                          return ChoiceChip(
                            label: SizedBox(
                              width: 38,
                              child: Center(child: Text(group)),
                            ),
                            selected: selected,
                            showCheckmark: false,
                            selectedColor: AppColors.emergencyRed,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.emergencyRed
                                  : AppColors.border,
                            ),
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedBloodGroup = group),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: _availableToDonate
                            ? AppColors.greenSoft
                            : AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadii.control),
                          side: BorderSide(
                            color: _availableToDonate
                                ? AppColors.greenBorder
                                : AppColors.border,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          value: _availableToDonate,
                          activeThumbColor: AppColors.green,
                          title: Text(
                            'Available to donate',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            'Receive nearby $_selectedBloodGroup donor alerts',
                            style: theme.textTheme.bodySmall,
                          ),
                          onChanged: (val) =>
                              setState(() => _availableToDonate = val),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Skill Tags', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: MockData.registrationSkillOptions.map((skill) {
                          final selected = _selectedSkills.contains(skill);
                          return FilterChip(
                            label: Text(skill),
                            selected: selected,
                            selectedColor: AppColors.navy,
                            checkmarkColor: Colors.white,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color:
                                  selected ? AppColors.navy : AppColors.border,
                            ),
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) => _toggleSkill(skill),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: isIndependent
                      ? AppColors.navy
                      : AppColors.green,
                  minimumSize: const Size.fromHeight(50),
                ),
                icon: Icon(
                  isIndependent
                      ? Icons.person_add_alt_1_rounded
                      : Icons.verified_user_rounded,
                ),
                label: Text(
                  isIndependent
                      ? 'Register & Enter Volunteer Mode'
                      : 'Submit for Authority Verification',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
