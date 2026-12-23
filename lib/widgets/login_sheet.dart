import 'package:flutter/material.dart';

import '../models/organization.dart';
import '../models/squad.dart';
import '../theme/app_theme.dart';

enum LoginAccountType { volunteer, organization }

class LoginResult {
  const LoginResult({
    required this.type,
    required this.username,
    this.organization,
  });

  final LoginAccountType type;
  final String username;
  final OrganizationProfile? organization;
}

Future<LoginResult?> showLoginSheet(
  BuildContext context, {
  required List<OrganizationProfile> organizations,
  required VolunteerProfile currentVolunteer,
  LoginAccountType initialType = LoginAccountType.volunteer,
}) {
  return showModalBottomSheet<LoginResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _LoginSheetContent(
      organizations: organizations,
      currentVolunteer: currentVolunteer,
      initialType: initialType,
    ),
  );
}

class _LoginSheetContent extends StatefulWidget {
  const _LoginSheetContent({
    required this.organizations,
    required this.currentVolunteer,
    required this.initialType,
  });

  final List<OrganizationProfile> organizations;
  final VolunteerProfile currentVolunteer;
  final LoginAccountType initialType;

  @override
  State<_LoginSheetContent> createState() => _LoginSheetContentState();
}

class _LoginSheetContentState extends State<_LoginSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late LoginAccountType _type = widget.initialType;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _fillDemo() {
    setState(() {
      _errorMessage = null;
      if (_type == LoginAccountType.organization) {
        final org = widget.organizations.first;
        _usernameCtrl.text = org.officialEmail;
        _passwordCtrl.text = org.password;
      } else {
        _usernameCtrl.text = widget.currentVolunteer.memberId;
        _passwordCtrl.text = 'vol123';
      }
    });
  }

  void _submit() {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final user = _usernameCtrl.text.trim();
    final pass = _passwordCtrl.text.trim();
    final userLower = user.toLowerCase();

    if (_type == LoginAccountType.organization) {
      OrganizationProfile? matched;
      for (final org in widget.organizations) {
        final emailMatch = org.officialEmail.toLowerCase() == userLower;
        final nameMatch = org.name.toLowerCase() == userLower;
        final regMatch = org.registrationNo.toLowerCase() == userLower;
        if ((emailMatch || nameMatch || regMatch) && org.password == pass) {
          matched = org;
          break;
        }
      }
      if (matched == null) {
        setState(() {
          _errorMessage =
              'Invalid organization credentials. Check your email / reg no. & password, or register your organization first.';
        });
        return;
      }
      Navigator.of(context).pop(
        LoginResult(
          type: LoginAccountType.organization,
          username: user,
          organization: matched,
        ),
      );
      return;
    }

    // Volunteer login
    Navigator.of(context).pop(
      LoginResult(
        type: LoginAccountType.volunteer,
        username: user,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOrg = _type == LoginAccountType.organization;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          maxWidth: 520,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.navySoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.login_rounded,
                        color: AppColors.navy,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sign In to Prathyasha',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            isOrg
                                ? 'Log in to access your Organization Dashboard'
                                : 'Log in to access Volunteer Dispatch & Radio',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Account type selector: Volunteer vs Organization
                SegmentedButton<LoginAccountType>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<LoginAccountType>(
                      value: LoginAccountType.volunteer,
                      icon: Icon(Icons.volunteer_activism_outlined, size: 17),
                      label: Text('Volunteer'),
                    ),
                    ButtonSegment<LoginAccountType>(
                      value: LoginAccountType.organization,
                      icon: Icon(Icons.apartment_rounded, size: 17),
                      label: Text('Organization'),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() {
                    _type = s.first;
                    _errorMessage = null;
                  }),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _usernameCtrl,
                  keyboardType: isOrg
                      ? TextInputType.emailAddress
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: isOrg
                        ? 'Organization Email / Reg No. / Name'
                        : 'Username / Email / Member ID',
                    hintText: isOrg
                        ? 'e.g. coord@youthbrigade.kerala.example'
                        : 'e.g. PRY-KL-4082 or phone number',
                    prefixIcon: Icon(
                      isOrg
                          ? Icons.business_outlined
                          : Icons.person_outline_rounded,
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your username or email'
                      : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your password'
                      : null,
                ),
                const SizedBox(height: 10),

                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.emergencyRedSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.emergencyRedBorder),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.emergencyRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navySoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.navyBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          isOrg
                              ? 'Demo Org: ${widget.organizations.first.officialEmail} / ${widget.organizations.first.password}'
                              : 'Demo Volunteer: ${widget.currentVolunteer.memberId} / vol123',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _fillDemo,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text('Use Demo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                FilledButton.icon(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: isOrg ? AppColors.navy : AppColors.green,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(
                    isOrg
                        ? Icons.dashboard_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    isOrg
                        ? 'Login to Organization Dashboard'
                        : 'Login as Volunteer',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
