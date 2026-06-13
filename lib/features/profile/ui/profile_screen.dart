import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/networks/api_constants.dart';
import '../../../core/theme/riff_theme.dart';
import '../data/models/store_profile.dart';
import '../logic/cubit/profile_cubit.dart';
import '../logic/cubit/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading || state is ProfileInitial) {
          return const Center(child: CircularProgressIndicator(color: RC.black));
        }
        if (state is ProfileFailure) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 48, color: RC.grey400),
            const SizedBox(height: 12),
            Text(state.message, style: const TextStyle(color: RC.grey600,
                fontFamily: 'GeneralSans')),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => context.read<ProfileCubit>().loadProfile(),
              child: const Text('Retry'),
            ),
          ]));
        }
        final profile = state is ProfileSuccess ? state.profile
            : (state as ProfileUpdating).profile;
        final isUpdating = state is ProfileUpdating;
        return _ProfileBody(profile: profile, isUpdating: isUpdating);
      },
    );
  }
}

class _ProfileBody extends StatefulWidget {
  final StoreProfile profile;
  final bool isUpdating;
  const _ProfileBody({required this.profile, required this.isUpdating});
  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  late final TextEditingController _nameCtrl;
  XFile? _pickedLogo;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.storeName);
    _nameCtrl.addListener(_checkChanges);
  }

  void _checkChanges() {
    final changed = _nameCtrl.text.trim() != widget.profile.storeName || _pickedLogo != null;
    if (changed != _hasChanges) setState(() => _hasChanges = changed);
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _pickLogo() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) { setState(() { _pickedLogo = file; _hasChanges = true; }); }
  }

  Future<void> _save() async {
    try {
      await context.read<ProfileCubit>().updateProfile(
        storeName: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : null,
        logoFile: _pickedLogo,
      );
      if (mounted) {
        setState(() { _pickedLogo = null; _hasChanges = false; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: RC.success,
        ));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Failed to update profile'),
        backgroundColor: RC.error,
      ));
    }
  }

  String? _resolveUrl(String? p) {
    if (p == null) return null;
    return p.startsWith('http') ? p : '${ApiConstants.baseUrl}$p';
  }

  @override
  Widget build(BuildContext context) {
    final logoUrl = _resolveUrl(widget.profile.storeLogo);

    return Column(
      children: [
        // Top bar
        Container(
          color: RC.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(children: [
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Store Profile', style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700,
                  color: RC.black, fontFamily: 'GeneralSans')),
              Text('Manage your brand identity',
                  style: TextStyle(fontSize: 13, color: RC.grey600,
                      fontFamily: 'GeneralSans')),
            ]),
            const Spacer(),
            if (_hasChanges && !widget.isUpdating)
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RC.accent, foregroundColor: RC.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text('Save changes', style: TextStyle(
                    fontWeight: FontWeight.w700, fontFamily: 'GeneralSans')),
              ),
            if (widget.isUpdating)
              const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(color: RC.black, strokeWidth: 2)),
          ]),
        ),
        const Divider(height: 1, color: RC.grey200),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: logo card
                      _LogoCard(
                        logoUrl: logoUrl,
                        pickedLogo: _pickedLogo,
                        storeName: widget.profile.storeName,
                        onPick: _pickLogo,
                        isUpdating: widget.isUpdating,
                      ),
                      const SizedBox(width: 24),
                      // Right: fields card
                      Expanded(child: _FieldsCard(
                        profile: widget.profile,
                        nameCtrl: _nameCtrl,
                      )),
                    ],
                  );
                }
                return Column(children: [
                  _LogoCard(
                    logoUrl: logoUrl,
                    pickedLogo: _pickedLogo,
                    storeName: widget.profile.storeName,
                    onPick: _pickLogo,
                    isUpdating: widget.isUpdating,
                  ),
                  const SizedBox(height: 16),
                  _FieldsCard(profile: widget.profile, nameCtrl: _nameCtrl),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (widget.isUpdating || !_hasChanges) ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: RC.accent, foregroundColor: RC.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: widget.isUpdating
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  color: RC.black, strokeWidth: 2))
                          : const Text('Save Changes', style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700,
                              fontFamily: 'GeneralSans')),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ── Logo card ──────────────────────────────────────────────────────────────────

class _LogoCard extends StatelessWidget {
  final String? logoUrl;
  final XFile? pickedLogo;
  final String storeName;
  final VoidCallback onPick;
  final bool isUpdating;
  const _LogoCard({
    required this.logoUrl,
    required this.pickedLogo,
    required this.storeName,
    required this.onPick,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: 260,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: RC.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: RC.grey200),
    ),
    child: Column(children: [
      // Avatar
      GestureDetector(
        onTap: isUpdating ? null : onPick,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: RC.surface,
              border: Border.all(color: RC.grey200, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: pickedLogo != null
                ? Image.network(pickedLogo!.path, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _initials(storeName))
                : logoUrl != null
                    ? logoUrl!.toLowerCase().endsWith('.svg')
                        ? SvgPicture.network(logoUrl!, fit: BoxFit.cover,
                            placeholderBuilder: (_) => _initials(storeName))
                        : Image.network(logoUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _initials(storeName))
                    : _initials(storeName),
          ),
          Positioned(
            bottom: 4, right: 4,
            child: Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(
                  color: RC.black, shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt_outlined,
                  color: RC.white, size: 14),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Text(storeName.isEmpty ? 'Your Store' : storeName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
              color: RC.black, fontFamily: 'GeneralSans'),
          textAlign: TextAlign.center),
      const SizedBox(height: 4),
      const Text('Store account', style: TextStyle(
          fontSize: 12, color: RC.grey600, fontFamily: 'GeneralSans')),
      const SizedBox(height: 20),
      const Divider(color: RC.grey200),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: isUpdating ? null : onPick,
        icon: const Icon(Icons.upload_outlined, size: 16),
        label: const Text('Upload logo', style: TextStyle(fontFamily: 'GeneralSans')),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 40),
          side: const BorderSide(color: RC.grey200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      const SizedBox(height: 8),
      const Text('PNG or JPG, 500×500px recommended',
          style: TextStyle(fontSize: 11, color: RC.grey400,
              fontFamily: 'GeneralSans'),
          textAlign: TextAlign.center),
    ]),
  );

  Widget _initials(String name) => Center(
    child: Text(
      name.isEmpty ? '?' : name[0].toUpperCase(),
      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700,
          color: RC.black, fontFamily: 'GeneralSans'),
    ),
  );
}

// ── Fields card ────────────────────────────────────────────────────────────────

class _FieldsCard extends StatelessWidget {
  final StoreProfile profile;
  final TextEditingController nameCtrl;
  const _FieldsCard({required this.profile, required this.nameCtrl});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: RC.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: RC.grey200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Store Information', style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: RC.black, fontFamily: 'GeneralSans')),
        const SizedBox(height: 4),
        const Text('Update your public brand identity',
            style: TextStyle(fontSize: 13, color: RC.grey600,
                fontFamily: 'GeneralSans')),
        const SizedBox(height: 24),

        _FieldLabel('Store Name'),
        const SizedBox(height: 6),
        TextField(
          controller: nameCtrl,
          style: const TextStyle(fontFamily: 'GeneralSans', fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Your brand name',
            hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
            prefixIcon: const Icon(Icons.storefront_outlined, color: RC.grey400, size: 20),
            filled: true, fillColor: RC.grey50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RC.grey200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RC.grey200)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: RC.black, width: 1.5)),
          ),
        ),
        const SizedBox(height: 20),

        _FieldLabel('Email Address'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: RC.grey100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RC.grey200),
          ),
          child: Row(children: [
            const Icon(Icons.email_outlined, color: RC.grey400, size: 20),
            const SizedBox(width: 12),
            Text(profile.email, style: const TextStyle(
                color: RC.grey600, fontSize: 14, fontFamily: 'GeneralSans')),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: RC.grey200, borderRadius: BorderRadius.circular(4)),
              child: const Text('Read-only', style: TextStyle(
                  fontSize: 10, color: RC.grey600, fontFamily: 'GeneralSans')),
            ),
          ]),
        ),

        if (profile.createdAt != null) ...[
          const SizedBox(height: 20),
          _FieldLabel('Member Since'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: RC.grey100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: RC.grey200),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined, color: RC.grey400, size: 18),
              const SizedBox(width: 12),
              Text(_formatDate(profile.createdAt!),
                  style: const TextStyle(color: RC.grey600, fontSize: 14,
                      fontFamily: 'GeneralSans')),
            ]),
          ),
        ],
      ],
    ),
  );

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      const months = ['Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) { return iso; }
  }
}

Widget _FieldLabel(String text) => Text(text, style: const TextStyle(
    fontSize: 12, fontWeight: FontWeight.w600,
    color: RC.grey600, fontFamily: 'GeneralSans'));
