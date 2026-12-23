import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/organization_mock_data.dart';
import '../models/organization.dart';
import '../services/certificate_pdf_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/status_pill.dart';

enum _OrgPortalTab { dashboard, bulkAdd, certificates }

class OrganizationPortalScreen extends StatefulWidget {
  const OrganizationPortalScreen({
    super.key,
    required this.organizations,
    required this.volunteers,
    required this.certificates,
    required this.onCreateOrganization,
    required this.onApproveVolunteer,
    required this.onRejectVolunteer,
    required this.onBulkAddVolunteers,
    required this.onIssueCertificate,
    this.openCreateOrgOnLaunch = false,
    this.initialOrgId,
  });

  final List<OrganizationProfile> organizations;
  final List<OrgVolunteerRecord> volunteers;
  final List<AppreciationCertificate> certificates;
  final ValueChanged<OrganizationProfile> onCreateOrganization;
  final void Function(OrgVolunteerRecord volunteer, String authorityName)
  onApproveVolunteer;
  final ValueChanged<OrgVolunteerRecord> onRejectVolunteer;
  final ValueChanged<List<OrgVolunteerRecord>> onBulkAddVolunteers;
  final ValueChanged<AppreciationCertificate> onIssueCertificate;
  final bool openCreateOrgOnLaunch;
  final String? initialOrgId;

  @override
  State<OrganizationPortalScreen> createState() =>
      _OrganizationPortalScreenState();
}

class _OrganizationPortalScreenState extends State<OrganizationPortalScreen> {
  _OrgPortalTab _tab = _OrgPortalTab.dashboard;
  late String _selectedOrgId =
      widget.initialOrgId ?? widget.organizations.first.id;

  final TextEditingController _bulkController = TextEditingController();
  bool _preVerifyBulk = true;
  String? _bulkError;

  @override
  void initState() {
    super.initState();
    if (widget.openCreateOrgOnLaunch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openCreateOrgSheet();
      });
    }
  }

  @override
  void dispose() {
    _bulkController.dispose();
    super.dispose();
  }

  OrganizationProfile get _selectedOrg {
    return widget.organizations.firstWhere(
      (o) => o.id == _selectedOrgId,
      orElse: () => widget.organizations.first,
    );
  }

  List<OrgVolunteerRecord> get _orgVolunteers {
    final orgName = _selectedOrg.name;
    return widget.volunteers
        .where((v) => v.organizationName == orgName)
        .toList();
  }

  List<AppreciationCertificate> get _orgCertificates {
    final orgName = _selectedOrg.name;
    return widget.certificates
        .where((c) => c.organizationName == orgName)
        .toList();
  }

  void _showSnack(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor ?? AppColors.navy,
        ),
      );
  }

  Future<void> _openCreateOrgSheet() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    var selectedCategory = kOrganizationCategories.first;
    final distCtrl = TextEditingController(text: 'Kozhikode');
    final regNoCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final authNameCtrl = TextEditingController();
    final authTitleCtrl = TextEditingController(text: 'President / Coordinator');
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();

    final created = await showModalBottomSheet<OrganizationProfile>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.92,
            maxWidth: 640,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
                child: Row(
                  children: [
                    const Icon(Icons.apartment_rounded, color: AppColors.navy),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Create Organization Portal',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.emergencyRedSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.emergencyRedBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: AppColors.emergencyRed,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Registration Number & full Address are mandatory for all organizations (including News / Media organizations).',
                                  style: Theme.of(ctx).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.emergencyRed,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Organization Name *',
                            hintText: 'e.g. Malabar Care Trust / Kerala News Desk',
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter organization name'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Organization Type / Category *',
                          ),
                          items: kOrganizationCategories
                              .map(
                                (cat) => DropdownMenuItem<String>(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setSheetState(() => selectedCategory = v);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: regNoCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Registration Number * (Mandatory)',
                            hintText: 'e.g. KL/KKD/2026/104 or RNI/PRGI Reg No.',
                            helperText:
                                'Required: Trust/Society/NGO/Hospital or Press/News RNI registration no.',
                          ),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Mandatory: Enter official Registration Number'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Full Official Address * (Mandatory)',
                            hintText:
                                'Building, Street, Area, District, Kerala, PIN code',
                          ),
                          validator: (v) => (v == null || v.trim().length < 6)
                              ? 'Mandatory: Enter complete organization address'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: distCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Primary District(s) *',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter primary district(s)'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: authNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Authorized Authority Name *',
                            hintText: 'e.g. Dr. Fasil Rahman',
                          ),
                          validator: (v) => (v == null || v.trim().length < 2)
                              ? 'Enter authorized person name'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: authTitleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Authority Designation',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Official Contact Phone *',
                            hintText: '+91 98470 00000',
                          ),
                          validator: (v) => (v == null || v.trim().length < 8)
                              ? 'Enter valid official contact phone'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Official Email (Login ID) *',
                            hintText: 'admin@yourorg.org',
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid official email address'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Portal Login Password *',
                            hintText: 'Minimum 4 characters',
                          ),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Set a login password (min 4 characters)'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.of(ctx).pop(
                        OrganizationProfile(
                          id: 'ORG-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          name: nameCtrl.text.trim(),
                          category: selectedCategory,
                          district: distCtrl.text.trim(),
                          registrationNo: regNoCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                          authorityName: authNameCtrl.text.trim(),
                          authorityTitle: authTitleCtrl.text.trim().isEmpty
                              ? 'Authorized Coordinator'
                              : authTitleCtrl.text.trim(),
                          contactPhone: phoneCtrl.text.trim(),
                          officialEmail: emailCtrl.text.trim(),
                          password: passwordCtrl.text.trim(),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.add_business_rounded),
                    label: const Text('Launch Organization Portal'),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );

    if (created == null || !mounted) return;
    widget.onCreateOrganization(created);
    setState(() {
      _selectedOrgId = created.id;
      _tab = _OrgPortalTab.dashboard;
    });
    _showSnack(
      '${created.name} portal created! You can now add bulk volunteers.',
      backgroundColor: AppColors.green,
    );
  }

  void _importBulkVolunteers() {
    final raw = _bulkController.text.trim();
    if (raw.isEmpty) {
      setState(() => _bulkError = 'Paste at least one volunteer line or tap Load Sample Batch.');
      return;
    }

    final org = _selectedOrg;
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final parsed = <OrgVolunteerRecord>[];
    var seq = 6000 + widget.volunteers.length;

    for (final line in lines) {
      final parts = line.split(',').map((p) => p.trim()).toList();
      if (parts.length < 4) continue;
      final name = parts[0];
      final phone = parts[1];
      final address = parts[2];
      final aadhaar = parts[3].replaceAll(RegExp(r'\D'), '');
      final blood = parts.length > 4 && parts[4].isNotEmpty ? parts[4] : 'O+';
      final district =
          parts.length > 5 && parts[5].isNotEmpty ? parts[5] : org.district;
      final skills = parts.length > 6 && parts[6].isNotEmpty
          ? parts[6]
              .split('|')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList()
          : <String>['First Aid'];

      if (name.isEmpty || phone.isEmpty) continue;

      parsed.add(
        OrgVolunteerRecord(
          id: 'PRY-KL-${seq++}',
          name: name,
          phone: phone,
          address: address,
          aadhaarNumber: aadhaar.length == 12 ? aadhaar : '400000000000',
          district: district,
          organizationName: org.name,
          role: 'Volunteer Member',
          bloodGroup: blood,
          skills: skills,
          approvalStatus: _preVerifyBulk
              ? VolunteerApprovalStatus.approved
              : VolunteerApprovalStatus.pendingOrg,
          verifiedByAuthority: _preVerifyBulk ? org.authorityName : null,
        ),
      );
    }

    if (parsed.isEmpty) {
      setState(
        () => _bulkError =
            'Could not parse rows. Format: Name, Phone, Address, Aadhaar(12), Blood, District, Skills',
      );
      return;
    }

    setState(() => _bulkError = null);
    widget.onBulkAddVolunteers(parsed);
    _bulkController.clear();
    setState(() => _tab = _OrgPortalTab.dashboard);
    _showSnack(
      'Imported ${parsed.length} volunteers into ${org.name}${_preVerifyBulk ? ' (Verified)' : ' (Pending)'}.',
      backgroundColor: AppColors.green,
    );
  }

  Future<void> _openIssueCertificateSheet(OrgVolunteerRecord volunteer) async {
    final org = _selectedOrg;
    final citationCtrl = TextEditingController(
      text:
          'In grateful recognition of ${volunteer.missionsCount} rescue/aid missions, '
          '${volunteer.mealsServed} meals served, and ${volunteer.bloodUnits} blood units coordinated '
          'with ${org.name} across Kerala.',
    );

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Issue Appreciation Certificate',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Recipient: ${volunteer.name} (${volunteer.id}) · ${org.name}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: citationCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Citation Text'),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.workspace_premium_rounded),
              label: const Text('Issue & Save Certificate'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    final cert = AppreciationCertificate(
      id: 'CERT-2026-${100 + widget.certificates.length}',
      volunteerId: volunteer.id,
      volunteerName: volunteer.name,
      organizationName: org.name,
      authorityName: org.authorityName,
      authorityTitle: org.authorityTitle,
      title: 'Certificate of Appreciation',
      citation: citationCtrl.text.trim(),
      issuedDate: DateFormat('d MMM yyyy').format(DateTime.now()),
      missionsCount: volunteer.missionsCount,
      mealsServed: volunteer.mealsServed,
      bloodUnits: volunteer.bloodUnits,
    );
    widget.onIssueCertificate(cert);
    setState(() => _tab = _OrgPortalTab.certificates);
    _showSnack(
      'Appreciation Certificate issued for ${volunteer.name}!',
      backgroundColor: AppColors.green,
    );
  }

  Future<void> _printCertificate(AppreciationCertificate cert) async {
    try {
      await CertificatePdfService.printOrSaveCertificate(cert);
    } catch (_) {
      if (!mounted) return;
      _showSnack('PDF preview unavailable on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final org = _selectedOrg;
    final members = _orgVolunteers;
    final certs = _orgCertificates;

    final verifiedCount = members
        .where((m) => m.approvalStatus == VolunteerApprovalStatus.approved)
        .length;
    final pendingMembers = members
        .where((m) => m.approvalStatus == VolunteerApprovalStatus.pendingOrg)
        .toList();
    final totalMissions = members.fold<int>(0, (s, m) => s + m.missionsCount);
    final totalMeals = members.fold<int>(0, (s, m) => s + m.mealsServed);
    final totalBlood = members.fold<int>(0, (s, m) => s + m.bloodUnits);

    final sortedByPerf = [...members]
      ..sort((a, b) => b.performanceScore.compareTo(a.performanceScore));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organization Portal'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _openCreateOrgSheet,
              icon: const Icon(Icons.add_business_outlined, size: 18),
              label: const Text('Create Org'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              // Org selector strip
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: widget.organizations.map((o) {
                          final selected = o.id == org.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(o.name),
                              selected: selected,
                              showCheckmark: false,
                              selectedColor: AppColors.navy,
                              backgroundColor: AppColors.background,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.navy
                                    : AppColors.border,
                              ),
                              labelStyle: theme.textTheme.labelSmall?.copyWith(
                                color: selected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedOrgId = o.id),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<_OrgPortalTab>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment<_OrgPortalTab>(
                            value: _OrgPortalTab.dashboard,
                            icon: const Icon(Icons.dashboard_outlined, size: 16),
                            label: Text('Dashboard (${members.length})'),
                          ),
                          const ButtonSegment<_OrgPortalTab>(
                            value: _OrgPortalTab.bulkAdd,
                            icon: Icon(Icons.group_add_outlined, size: 16),
                            label: Text('Bulk Add'),
                          ),
                          ButtonSegment<_OrgPortalTab>(
                            value: _OrgPortalTab.certificates,
                            icon: const Icon(
                              Icons.workspace_premium_outlined,
                              size: 16,
                            ),
                            label: Text('Certificates (${certs.length})'),
                          ),
                        ],
                        selected: {_tab},
                        onSelectionChanged: (s) =>
                            setState(() => _tab = s.first),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              Expanded(
                child: switch (_tab) {
                  _OrgPortalTab.dashboard => _buildDashboard(
                    theme: theme,
                    org: org,
                    totalMembers: members.length,
                    verifiedCount: verifiedCount,
                    pendingMembers: pendingMembers,
                    totalMissions: totalMissions,
                    totalMeals: totalMeals,
                    totalBlood: totalBlood,
                    rankedMembers: sortedByPerf,
                  ),
                  _OrgPortalTab.bulkAdd => _buildBulkAdd(theme, org),
                  _OrgPortalTab.certificates => _buildCertificates(
                    theme,
                    org,
                    certs,
                    members,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard({
    required ThemeData theme,
    required OrganizationProfile org,
    required int totalMembers,
    required int verifiedCount,
    required List<OrgVolunteerRecord> pendingMembers,
    required int totalMissions,
    required int totalMeals,
    required int totalBlood,
    required List<OrgVolunteerRecord> rankedMembers,
  }) {
    return ListView(
      key: const ValueKey('org_dashboard'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Org summary header card
        AppCard(
          backgroundColor: AppColors.navy,
          borderColor: AppColors.navy,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                child: Text(
                  org.initials,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            org.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: Color(0xFF66BB6A),
                        ),
                      ],
                    ),
                    Text(
                      '${org.category} · ${org.district}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Authority: ${org.authorityName} (${org.authorityTitle}) · Reg: ${org.registrationNo}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // KPI Grid
        Row(
          children: [
            Expanded(
              child: _KpiBox(
                label: 'Volunteers',
                value: '$totalMembers',
                accent: AppColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiBox(
                label: 'Verified',
                value: '$verifiedCount',
                accent: AppColors.green,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiBox(
                label: 'Pending',
                value: '${pendingMembers.length}',
                accent: AppColors.amberDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _KpiBox(
                label: 'Missions',
                value: '$totalMissions',
                accent: AppColors.navy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiBox(
                label: 'Meals Served',
                value: '$totalMeals',
                accent: AppColors.amber,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiBox(
                label: 'Blood Units',
                value: '$totalBlood',
                accent: AppColors.emergencyRed,
              ),
            ),
          ],
        ),

        // Pending Authority Verification Queue
        if (pendingMembers.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pending Authority Verification',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusPill(
                label: '${pendingMembers.length} WAITING',
                foregroundColor: AppColors.amberDark,
                backgroundColor: AppColors.amberSoft,
                borderColor: AppColors.amberBorder,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final member in pendingMembers) ...[
            _PendingApprovalCard(
              member: member,
              onApprove: () {
                widget.onApproveVolunteer(member, org.authorityName);
                _showSnack(
                  '${member.name} verified by ${org.authorityName}!',
                  backgroundColor: AppColors.green,
                );
              },
              onReject: () {
                widget.onRejectVolunteer(member);
                _showSnack(
                  '${member.name} marked rejected.',
                  backgroundColor: AppColors.emergencyRed,
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ],

        const SizedBox(height: 18),
        Text(
          'Volunteer Details & Performance',
          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: 10),

        for (final member in rankedMembers) ...[
          _MemberPerformanceCard(
            member: member,
            onIssueCertificate: () => _openIssueCertificateSheet(member),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildBulkAdd(ThemeData theme, OrganizationProfile org) {
    return ListView(
      key: const ValueKey('org_bulk_add'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bulk Volunteer Upload',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Target organization: ${org.name}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _bulkController.text =
                            OrganizationMockData.sampleBulkCsv;
                        _bulkError = null;
                      });
                    },
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                    label: const Text('Load Sample'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.navySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CSV Format (one volunteer per line):\n'
                  'Full Name, Phone, Address, Aadhaar (12 digits), Blood Group, District, Skill1|Skill2',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bulkController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText:
                      'Ameen K, +91 98470 55101, Beach Road Kozhikode, 412345678901, O+, Kozhikode, Bike|First Aid',
                  errorText: _bulkError,
                ),
              ),
              const SizedBox(height: 10),
              Material(
                color: _preVerifyBulk
                    ? AppColors.greenSoft
                    : AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _preVerifyBulk
                        ? AppColors.greenBorder
                        : AppColors.border,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  value: _preVerifyBulk,
                  activeThumbColor: AppColors.green,
                  title: Text(
                    'Pre-verify on import',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Stamped as verified by ${org.authorityName}',
                    style: theme.textTheme.bodySmall,
                  ),
                  onChanged: (v) => setState(() => _preVerifyBulk = v),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _importBulkVolunteers,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(50),
                ),
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Import Volunteers into Roster'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCertificates(
    ThemeData theme,
    OrganizationProfile org,
    List<AppreciationCertificate> certs,
    List<OrgVolunteerRecord> members,
  ) {
    return ListView(
      key: const ValueKey('org_certificates'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        if (members.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openIssueCertificateSheet(members.first),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.workspace_premium_rounded),
              label: const Text('Issue New Appreciation Certificate'),
            ),
          ),
        const SizedBox(height: 14),
        if (certs.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.workspace_premium_outlined,
                  size: 38,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  'No certificates issued for ${org.name} yet.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (final cert in certs) ...[
            AppCard(
              borderColor: AppColors.amberBorder,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.amberDark,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cert.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        cert.id,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cert.volunteerName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'ID: ${cert.volunteerId} · Issued ${cert.issuedDate} by ${cert.authorityName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cert.citation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      StatusPill(
                        label: '${cert.missionsCount} MISSIONS',
                        foregroundColor: AppColors.navy,
                        backgroundColor: AppColors.navySoft,
                        borderColor: AppColors.navyBorder,
                        dense: true,
                      ),
                      StatusPill(
                        label: '${cert.mealsServed} MEALS',
                        foregroundColor: AppColors.amberDark,
                        backgroundColor: AppColors.amberSoft,
                        borderColor: AppColors.amberBorder,
                        dense: true,
                      ),
                      StatusPill(
                        label: '${cert.bloodUnits} BLOOD UNITS',
                        foregroundColor: AppColors.emergencyRedDark,
                        backgroundColor: AppColors.emergencyRedSoft,
                        borderColor: AppColors.emergencyRedBorder,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _printCertificate(cert),
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: const Text('Print / Save Certificate PDF'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  const _PendingApprovalCard({
    required this.member,
    required this.onApprove,
    required this.onReject,
  });

  final OrgVolunteerRecord member;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      borderColor: AppColors.amberBorder,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.amberSoft,
                child: Text(
                  member.initials,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.amberDark,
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
                      member.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${member.phone} · Aadhaar: ${member.maskedAadhaar}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: member.bloodGroup,
                foregroundColor: AppColors.emergencyRedDark,
                backgroundColor: AppColors.emergencyRedSoft,
                borderColor: AppColors.emergencyRedBorder,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Address: ${member.address}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.emergencyRed,
                    side: const BorderSide(color: AppColors.emergencyRedBorder),
                    minimumSize: const Size(0, 40),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onApprove,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    minimumSize: const Size(0, 40),
                  ),
                  icon: const Icon(Icons.verified_rounded, size: 17),
                  label: const Text('Approve & Verify'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberPerformanceCard extends StatelessWidget {
  const _MemberPerformanceCard({
    required this.member,
    required this.onIssueCertificate,
  });

  final OrgVolunteerRecord member;
  final VoidCallback onIssueCertificate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final approved =
        member.approvalStatus == VolunteerApprovalStatus.approved;
    final rejected =
        member.approvalStatus == VolunteerApprovalStatus.rejected;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.navySoft,
                child: Text(
                  member.initials,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            member.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusPill(
                          label: member.approvalStatus.badgeLabel,
                          foregroundColor: approved
                              ? AppColors.green
                              : rejected
                                  ? AppColors.emergencyRedDark
                                  : AppColors.amberDark,
                          backgroundColor: approved
                              ? AppColors.greenSoft
                              : rejected
                                  ? AppColors.emergencyRedSoft
                                  : AppColors.amberSoft,
                          borderColor: approved
                              ? AppColors.greenBorder
                              : rejected
                                  ? AppColors.emergencyRedBorder
                                  : AppColors.amberBorder,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${member.id} · ${member.role} · ${member.phone}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    ),
                    Text(
                      'Aadhaar: ${member.maskedAadhaar} · ${member.address}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusPill(
                      label: '${member.missionsCount} missions',
                      foregroundColor: AppColors.navy,
                      backgroundColor: AppColors.navySoft,
                      borderColor: AppColors.navyBorder,
                      dense: true,
                    ),
                    StatusPill(
                      label: '${member.mealsServed} meals',
                      foregroundColor: AppColors.amberDark,
                      backgroundColor: AppColors.amberSoft,
                      borderColor: AppColors.amberBorder,
                      dense: true,
                    ),
                    StatusPill(
                      label: '${member.bloodUnits} blood',
                      foregroundColor: AppColors.emergencyRedDark,
                      backgroundColor: AppColors.emergencyRedSoft,
                      borderColor: AppColors.emergencyRedBorder,
                      dense: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onIssueCertificate,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.workspace_premium_outlined, size: 16),
                label: const Text('Certificate'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
