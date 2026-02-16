// lib/features/profile/presentation/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension
import 'package:syndrok/features/settings/settings_controller.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _genderController = TextEditingController();

  bool _isUpdating = false;
  bool _hasChanges = false;
  bool _initialized = false; // ← Prevents multiple listener additions

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (mounted && !_isUpdating) {
      setState(() => _hasChanges = true);
    }
  }

  void _setupListeners() {
    _nameController.addListener(_onFieldChanged);
    _ageController.addListener(_onFieldChanged);
    _weightController.addListener(_onFieldChanged);
    _heightController.addListener(_onFieldChanged);
    _genderController.addListener(_onFieldChanged);
  }

  void _initializeFields(dynamic profile) {
    if (_initialized) return; // ← Only run once

    _nameController.text = profile.fullName ?? '';
    _ageController.text = profile.age?.toString() ?? '';
    _weightController.text = profile.weightKg?.toString() ?? '';
    _heightController.text = profile.heightCm?.toString() ?? '';
    _genderController.text = profile.gender ?? '';

    _setupListeners();
    _initialized = true;
  }


Future<void> _showAgePickerDialog() async {
  final currentAge = int.tryParse(_ageController.text) ?? 24;
  int tempAge = currentAge;

  final result = await showDialog<int>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: context.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),
        title: Text("Select Age", style: context.titleMd),
        content: StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("$tempAge years", style: context.display.copyWith(fontSize: 36)),
                Slider(
                  value: tempAge.toDouble(),
                  min: 10,
                  max: 100,
                  divisions: 90,
                  activeColor: context.primary,
                  onChanged: (v) {
                    setModalState(() => tempAge = v.toInt());
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Discard", style: context.body.copyWith(color: context.muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, tempAge),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
            ),
            child: Text("Save", style: context.bodyLg.copyWith(color: context.textDark)),
          ),
        ],
      );
    },
  );

  if (result != null) {
    _ageController.text = result.toString();
    _onFieldChanged();
    setState(() {});
  }
}

Future<void> _showWeightPickerDialog() async {
  final currentWeight = double.tryParse(_weightController.text) ?? 65;
  double tempWeight = currentWeight;

  final result = await showDialog<double>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: context.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),
        title: Text("Select Weight", style: context.titleMd),
        content: StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${tempWeight.toStringAsFixed(0)} kg", style: context.display.copyWith(fontSize: 36)),
                Slider(
                  value: tempWeight,
                  min: 30,
                  max: 200,
                  divisions: 170,
                  activeColor: context.primary,
                  onChanged: (v) {
                    setModalState(() => tempWeight = v);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Discard", style: context.body.copyWith(color: context.muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, tempWeight),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
            ),
            child: Text("Save", style: context.bodyLg.copyWith(color: context.textDark)),
          ),
        ],
      );
    },
  );

  if (result != null) {
    _weightController.text = result.toStringAsFixed(0);
    _onFieldChanged();
    setState(() {});
  }
}
Future<void> _showHeightPickerDialog() async {
  final currentHeight = int.tryParse(_heightController.text) ?? 170;
  int tempHeight = currentHeight;

  final result = await showDialog<int>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: context.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),
        title: Text("Select Height", style: context.titleMd),
        content: StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("$tempHeight cm", style: context.display.copyWith(fontSize: 36)),
                Slider(
                  value: tempHeight.toDouble(),
                  min: 120,
                  max: 220,
                  divisions: 100,
                  activeColor: context.primary,
                  onChanged: (v) {
                    setModalState(() => tempHeight = v.toInt());
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Discard", style: context.body.copyWith(color: context.muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, tempHeight),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
            ),
            child: Text("Save", style: context.bodyLg.copyWith(color: context.textDark)),
          ),
        ],
      );
    },
  );

  if (result != null) {
    _heightController.text = result.toString();
    _onFieldChanged();
    setState(() {});
  }
}
Future<void> _showGenderDialog() async {
  final currentGender = _genderController.text.trim().toLowerCase();
  String selected = currentGender.isEmpty ? "male" : currentGender;

  final result = await showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: context.bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),
        title: Text("Select Gender", style: context.titleMd),
        content: StatefulBuilder(
          builder: (context, setModalState) {
            Widget option(String value, IconData icon, String label) {
              final isSelected = selected == value;

              return InkWell(
                onTap: () => setModalState(() => selected = value),
                borderRadius: BorderRadius.circular(context.radiusMd),
                child: Container(
                  padding: EdgeInsets.all(context.spaceMd),
                  decoration: BoxDecoration(
                    color: isSelected ? context.primary.withOpacity(0.15) : context.surface,
                    borderRadius: BorderRadius.circular(context.radiusMd),
                    border: Border.all(
                      color: isSelected ? context.primary : context.divider,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: isSelected ? context.primary : context.muted),
                      SizedBox(width: context.spaceSm),
                      Text(label, style: context.bodyLg),
                      const Spacer(),
                      if (isSelected) Icon(Icons.check_circle, color: context.primary),
                    ],
                  ),
                ),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                option("male", Icons.male, "Male"),
                SizedBox(height: context.spaceSm),
                option("female", Icons.female, "Female"),
                SizedBox(height: context.spaceSm),
                option("non-binary", Icons.transgender, "Non-binary"),
                SizedBox(height: context.spaceSm),
                option("other", Icons.person, "Other"),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Discard", style: context.body.copyWith(color: context.muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selected),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
            ),
            child: Text("Save", style: context.bodyLg.copyWith(color: context.textDark)),
          ),
        ],
      );
    },
  );

  if (result != null) {
    _genderController.text = result;
    _onFieldChanged();
    setState(() {});
  }
}


  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }

  Future<void> _handleSave(dynamic profile) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUpdating = true);

    try {
      final updated = profile.copyWith(
        fullName: _nameController.text.trim(),
        age: _ageController.text.trim().isEmpty ? null : int.tryParse(_ageController.text.trim()),
        weightKg: _weightController.text.trim().isEmpty ? null : double.tryParse(_weightController.text.trim()),
        heightCm: _heightController.text.trim().isEmpty ? null : int.tryParse(_heightController.text.trim()),
        gender: _genderController.text.trim().isEmpty ? null : _genderController.text.trim(),
      );

      await ref.read(profileProvider.notifier).updateProfile(updated);

      if (mounted) {
        setState(() => _hasChanges = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully!', style: context.body),
            backgroundColor: context.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile', style: context.body),
            backgroundColor: context.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      backgroundColor: context.surface,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
          color: context.text,
        ),
        title: Text("Profile", style: context.titleMd),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () => ref.read(settingsControllerProvider).logout(),
            tooltip: 'Logout',
            color: context.text,
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          // Initialize fields and listeners only once
          _initializeFields(profile);

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProfileHeader(profile, isTablet),
                  SizedBox(height: isTablet ? context.spaceXl : context.spaceLg),
                  _buildAccountInfoSection(isTablet),
                  SizedBox(height: isTablet ? context.spaceXl : context.spaceLg),
                  _buildHealthDetailsSection(isTablet),
                  SizedBox(height: isTablet ? context.spaceXxl : context.spaceXl),
                  _buildSaveButton(profile, isTablet),
                  SizedBox(height: isTablet ? context.spaceXxl : context.spaceXl),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildErrorState(error),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic profile, bool isTablet) {
    return Container(
      color: context.bg,
      padding: EdgeInsets.symmetric(vertical: isTablet ? 48 : 32, horizontal: context.spaceMd),
      child: Column(
        children: [
          _buildAvatar(profile),
          SizedBox(height: isTablet ? context.spaceLg : context.spaceMd),
          Text(profile.fullName, style: context.headline.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          SizedBox(height: context.spaceXs),
          Text(profile.email ?? 'email@example.com', style: context.body.copyWith(color: context.muted)),
        ],
      ),
    );
  }

  Widget _buildAvatar(dynamic profile) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: context.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(context.radiusLg),
          ),
          alignment: Alignment.center,
          child: Text(
            _getInitials(profile.fullName),
            style: context.display.copyWith(fontSize: 36, fontWeight: FontWeight.bold, color: context.primary),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: context.primary,
            borderRadius: BorderRadius.circular(context.radiusMd),
            child: InkWell(
              onTap: () {}, // TODO: Avatar upload
              borderRadius: BorderRadius.circular(context.radiusMd),
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfoSection(bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? context.spaceLg : context.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('ACCOUNT INFO'),
          SizedBox(height: context.spaceMd),
          _TapProfileField(
            label: "Full Name",
            value: _nameController.text.isEmpty ? "Add" : _nameController.text,
           onTap: () async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) {
      final temp = TextEditingController(text: _nameController.text);

      return AlertDialog(
                backgroundColor: context.bg,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),

        title: Text("Edit Name", style: context.titleMd),
        content: TextField(controller: temp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: context.bodyLg.copyWith(color: context.muted)),
          ),
           ElevatedButton(
            onPressed: () => Navigator.pop(context, temp.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
            ),
            child: Text("Save", style: context.bodyLg.copyWith(color: context.textDark)),
          ),
        ],
      );
    },
  );

  if (result != null) {
    _nameController.text = result;
    _onFieldChanged();
  }
},

           ),
          SizedBox(height: context.spaceMd),
          // _ProfileField(label: 'Email', value: 'email@example.com', isEditable: false), // Replace with real email
        ],
      ),
    );
  }

  Widget _buildHealthDetailsSection(bool isTablet) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: isTablet ? context.spaceLg : context.spaceMd),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('HEALTH DETAILS'),
        SizedBox(height: context.spaceMd),

        Row(
          children: [
            Expanded(
              child: _TapProfileField(
                label: "Age",
                value: _ageController.text.isEmpty ? "Add" : "${_ageController.text} years",
                onTap: () => _showAgePickerDialog(),
              ),
            ),
            SizedBox(width: context.spaceMd),
            Expanded(
              child: _TapProfileField(
                label: "Weight",
                value: _weightController.text.isEmpty ? "Add" : "${_weightController.text} kg",
                onTap: () => _showWeightPickerDialog(),
              ),
            ),
          ],
        ),

        SizedBox(height: context.spaceMd),

        Row(
          children: [
            Expanded(
              child: _TapProfileField(
                label: "Height",
                value: _heightController.text.isEmpty ? "Add" : "${_heightController.text} cm",
                onTap: () => _showHeightPickerDialog(),
              ),
            ),
            SizedBox(width: context.spaceMd),
            Expanded(
              child: _TapProfileField(
                label: "Gender",
                value: _genderController.text.isEmpty ? "Add" : _genderController.text,
                onTap: () => _showGenderDialog(),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}


  Widget _buildSectionHeader(String title) {
    return Text(title, style: context.captionStrong.copyWith(color: context.muted, letterSpacing: 0.5));
  }
Widget _buildSaveButton(dynamic profile, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? context.spaceLg : context.spaceMd),
      child: SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: (_isUpdating || !_hasChanges) ? null : () => _handleSave(profile),
          style: ElevatedButton.styleFrom(
            backgroundColor: context.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: context.disabled,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusSm)),
            elevation: 0,
          ),
          child: _isUpdating
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                )
              : Text('Save changes', style: context.bodyLg.copyWith(fontWeight: FontWeight.w600,)),
        ),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.spaceLg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: context.danger.withOpacity(0.6)),
            SizedBox(height: context.spaceMd),
            Text("Error loading profile", style: context.titleMd.copyWith(fontWeight: FontWeight.w600)),
            SizedBox(height: context.spaceSm),
            Text(error.toString(), style: context.bodySm.copyWith(color: context.muted), textAlign: TextAlign.center),
            SizedBox(height: context.spaceLg),
            OutlinedButton.icon(onPressed: () => ref.invalidate(profileProvider), icon: const Icon(Icons.refresh), label: const Text('Retry'), style: OutlinedButton.styleFrom(foregroundColor: context.primary)),
          ],
        ),
      ),
    );
  }
}
class _TapProfileField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TapProfileField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.bg,
      borderRadius: BorderRadius.circular(context.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.radiusMd),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(context.spaceMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radiusMd),
            boxShadow: [context.shadowLow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.caption.copyWith(color: context.muted)),
              SizedBox(height: context.spaceSm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: context.bodyLg.copyWith(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.edit, size: 18, color: context.muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
