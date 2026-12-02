import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/widgets/district_thana_fields.dart';
import '../../../core/widgets/form_field_label.dart';
import '../../auth/data/auth_providers.dart';
import '../../catalog/data/catalog_providers.dart';
import '../data/profile_providers.dart';
import '../data/profile_repository.dart';
import '../domain/buyer_profile.dart';

AppBar _bar() => AppBar(toolbarHeight: 40, backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 0);

/// Loads the profile, then shows the form. The form is a separate widget so it
/// is built once with the loaded values and keeps the buyer's typing.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authProvider) == null) {
      return Scaffold(appBar: _bar(), body: const Center(child: Text('Please sign in to continue.')));
    }
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: _bar(),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(e is ProfileException ? (e.message ?? 'Could not load your profile.') : 'Could not load your profile.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => ref.invalidate(profileProvider), child: const Text('Try again')),
              ],
            ),
          ),
        ),
        data: (p) => _ProfileForm(initial: p),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.initial});

  final BuyerProfile initial;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late BuyerProfile _saved = widget.initial;
  late final _name = TextEditingController(text: _saved.name);
  late final _description = TextEditingController(text: _saved.description ?? '');
  late final _address = TextEditingController(text: _saved.addressLine ?? '');
  late final _skills = TextEditingController(text: freeFormLines(_saved.skills) ?? '');
  late final _experiences = TextEditingController(text: freeFormLines(_saved.experiences) ?? '');
  late final _interests = TextEditingController(text: freeFormLines(_saved.interests) ?? '');
  late final _educations = TextEditingController(text: freeFormLines(_saved.educations) ?? '');
  String? _district;
  String? _thana;
  bool _locationReady = false;
  bool _saving = false;
  bool _avatarBusy = false;
  String? _banner;
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    _loadLocationNames();
  }

  @override
  void dispose() {
    for (final c in [_name, _description, _address, _skills, _experiences, _interests, _educations]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The profile stores ids; the dropdowns show names.
  Future<void> _loadLocationNames() async {
    final cityId = _saved.cityId;
    String? district;
    String? thana;
    if (cityId != null) {
      try {
        final districts = await ref.read(districtPlacesProvider.future);
        district = districts.where((d) => d.id == cityId).firstOrNull?.name;
        if (district != null && _saved.thanaId != null) {
          final thanas = await ref.read(thanaPlacesProvider(cityId).future);
          thana = thanas.where((t) => t.id == _saved.thanaId).firstOrNull?.name;
        }
      } catch (_) {
        // Leave the pickers empty; the buyer can choose again.
      }
    }
    if (!mounted) return;
    setState(() {
      _district = district;
      _thana = thana;
      _locationReady = true;
    });
  }

  bool _editable(Object? v) => freeFormLines(v) != null;

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
    if (picked == null) return;
    await _avatar(() => ref.read(profileRepositoryProvider).setAvatar(picked), 'Photo updated');
  }

  Future<void> _removeAvatar() => _avatar(() => ref.read(profileRepositoryProvider).removeAvatar(), 'Photo removed');

  Future<void> _avatar(Future<BuyerProfile> Function() call, String done) async {
    setState(() => _avatarBusy = true);
    try {
      final p = await call();
      await ref.read(authProvider.notifier).applyProfile(profilePicUrl: p.profilePicUrl, clearProfilePic: p.profilePicUrl == null);
      if (!mounted) return;
      setState(() => _saved = BuyerProfile.fromJson({..._asJson(_saved), 'profile_pic_url': p.profilePicUrl}));
      _toast(done);
    } on ProfileException catch (e) {
      if (mounted) _toast(e.fields['image'] ?? e.message ?? 'Could not update the photo.');
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  // Only the picture changes through avatar calls, so rebuild the saved
  // snapshot from what the form was loaded with plus the new picture.
  Map<String, dynamic> _asJson(BuyerProfile p) => {
        'id': p.id,
        'name': p.name,
        'phone': p.phone,
        'email': p.email,
        'description': p.description,
        'address_line': p.addressLine,
        'country': p.countryId,
        'state': p.stateId,
        'city': p.cityId,
        'thana': p.thanaId,
        'skills': p.skills,
        'experiences': p.experiences,
        'interests': p.interests,
        'educations': p.educations,
        'wallet_balance': p.walletBalance,
        'email_verified_at': p.emailVerified ? 'x' : null,
        'phone_verified_at': p.phoneVerified ? 'x' : null,
      };

  /// Only fields that differ from what the server last returned.
  Future<Map<String, dynamic>> _buildPatch() async {
    final patch = <String, dynamic>{};
    if (_name.text.trim() != _saved.name) patch['name'] = _name.text.trim();
    if (_description.text.trim() != (_saved.description ?? '')) patch['description'] = _description.text.trim();
    if (_address.text.trim() != (_saved.addressLine ?? '')) patch['address_line'] = _address.text.trim();

    void freeForm(String key, TextEditingController c, Object? original) {
      if (!_editable(original)) return;
      final before = freeFormLines(original) ?? '';
      if (c.text.trim() == before.trim()) return;
      patch[key] = parseFreeFormLines(c.text);
    }

    freeForm('skills', _skills, _saved.skills);
    freeForm('experiences', _experiences, _saved.experiences);
    freeForm('interests', _interests, _saved.interests);
    freeForm('educations', _educations, _saved.educations);

    if (_district != null) {
      final districts = await ref.read(districtPlacesProvider.future);
      final city = districts.firstWhere((d) => d.name == _district);
      int? thanaId;
      if (_thana != null) {
        final thanas = await ref.read(thanaPlacesProvider(city.id).future);
        thanaId = thanas.firstWhere((t) => t.name == _thana).id;
      }
      if (city.id != _saved.cityId || thanaId != _saved.thanaId) {
        patch['country'] = city.countryId;
        patch['state'] = city.stateId;
        patch['city'] = city.id;
        patch['thana'] = thanaId;
      }
    }
    return patch;
  }

  Future<void> _save() async {
    setState(() {
      _banner = null;
      _errors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final patch = await _buildPatch();
      if (patch.isEmpty) {
        _toast('Nothing to save');
        return;
      }
      final p = await ref.read(profileRepositoryProvider).update(patch);
      await ref.read(authProvider.notifier).applyProfile(name: p.name, address: p.addressLine);
      ref.invalidate(profileProvider);
      if (!mounted) return;
      setState(() => _saved = p);
      _toast('Profile updated');
    } on ProfileException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = e.fields;
        _banner = e.message ?? (e.fields.isNotEmpty ? 'Please fix the highlighted fields and try again.' : null);
      });
    } catch (_) {
      if (mounted) setState(() => _banner = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationError = [_errors['country'], _errors['state'], _errors['city'], _errors['thana']].whereType<String>().join('\n');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
            ),
            _AvatarSection(url: _saved.profilePicUrl, busy: _avatarBusy, onPick: _pickAvatar, onRemove: _removeAvatar),
            const SizedBox(height: 20),
            if (_banner != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEF3F2), borderRadius: BorderRadius.circular(8)),
                child: Text(_banner!, style: const TextStyle(color: Color(0xFFB42318))),
              ),
            const FormFieldLabel('Phone'),
            _ReadOnly(label: 'Phone', value: _saved.phone),
            const SizedBox(height: 16),
            const FormFieldLabel('Email'),
            _ReadOnly(label: 'Email', value: (_saved.email ?? '').isEmpty ? 'Not set' : _saved.email!),
            const SizedBox(height: 16),
            const FormFieldLabel('Name', required: true),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
              decoration: InputDecoration(errorText: _errors['name']),
            ),
            const SizedBox(height: 16),
            const FormFieldLabel('About you'),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(hintText: 'A few words about yourself', errorText: _errors['description']),
            ),
            const SizedBox(height: 16),
            const FormFieldLabel('Address'),
            TextFormField(controller: _address, decoration: InputDecoration(errorText: _errors['address_line'])),
            const SizedBox(height: 16),
            if (!_locationReady)
              const LinearProgressIndicator()
            else
              DistrictThanaFields(
                required: false,
                district: _district,
                thana: _thana,
                onDistrictChanged: (v) => setState(() {
                  _district = v;
                  _thana = null;
                }),
                onThanaChanged: (v) => setState(() => _thana = v),
              ),
            if (locationError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(locationError, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
              ),
            const SizedBox(height: 16),
            _freeForm('Skills', 'One per line', _skills, _saved.skills, 'skills'),
            _freeForm('Experiences', 'One per line', _experiences, _saved.experiences, 'experiences'),
            _freeForm('Interests', 'One per line', _interests, _saved.interests, 'interests'),
            _freeForm('Education', 'One per line', _educations, _saved.educations, 'educations'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(onPressed: () => context.push('/profile/change-password'), child: const Text('Change password')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _freeForm(String label, String hint, TextEditingController c, Object? original, String key) {
    final editable = _editable(original);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormFieldLabel(label),
          TextFormField(
            controller: c,
            enabled: editable,
            minLines: 2,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: editable ? hint : 'Saved in a format this app cannot edit',
              errorText: _errors[key],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnly extends StatelessWidget {
  const _ReadOnly({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label, cannot be changed',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: const Color(0xFFF3F5F4), borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Expanded(child: Text(value, style: const TextStyle(color: Colors.black54))),
            const Icon(Icons.lock_outline_rounded, size: 16, color: Colors.black38),
          ],
        ),
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({required this.url, required this.busy, required this.onPick, required this.onRemove});

  final String? url;
  final bool busy;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final has = url != null && url!.isNotEmpty;
    return Row(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: const Color(0xFFEDF1EF),
          backgroundImage: has ? NetworkImage(url!) : null,
          child: busy
              ? const CircularProgressIndicator(strokeWidth: 2)
              : (has ? null : const Icon(Icons.person_outline_rounded, size: 34, color: Colors.black38)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : onPick,
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: Text(has ? 'Change photo' : 'Upload photo'),
              ),
              if (has)
                TextButton(
                  onPressed: busy ? null : onRemove,
                  child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
