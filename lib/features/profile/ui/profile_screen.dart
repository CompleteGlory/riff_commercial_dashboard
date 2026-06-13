import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/networks/api_constants.dart';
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
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ProfileFailure) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<ProfileCubit>().loadProfile(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final profile = state is ProfileSuccess
            ? state.profile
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

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.storeName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _pickedLogo = file);
  }

  Future<void> _save() async {
    final cubit = context.read<ProfileCubit>();
    try {
      await cubit.updateProfile(
        storeName: _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim() : null,
        logoFile: _pickedLogo,
      );
      if (mounted) {
        setState(() => _pickedLogo = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated'), backgroundColor: Colors.green),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Update failed'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String? _resolveLogoUrl(String? path) {
    if (path == null) return null;
    return path.startsWith('http') ? path : '${ApiConstants.baseUrl}$path';
  }

  @override
  Widget build(BuildContext context) {
    final logoUrl = _resolveLogoUrl(widget.profile.storeLogo);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Logo section ──────────────────────────────────────────
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: widget.isUpdating ? null : _pickLogo,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: _pickedLogo != null
                            ? NetworkImage(_pickedLogo!.path)
                            : (logoUrl != null ? NetworkImage(logoUrl) : null),
                        child: (_pickedLogo == null && logoUrl == null)
                            ? const Icon(Icons.store, size: 48, color: Colors.grey)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap to change logo',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── Store info ────────────────────────────────────────────
          Text('Store Information',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: 'Store Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              prefixIcon: const Icon(Icons.store_outlined),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            controller: TextEditingController(text: widget.profile.email),
          ),

          const SizedBox(height: 32),

          // ── Save button ───────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: widget.isUpdating ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: widget.isUpdating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Save Changes',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
