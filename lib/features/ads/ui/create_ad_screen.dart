import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/riff_theme.dart';
import '../logic/cubit/ads_cubit.dart';
import '../logic/cubit/ads_state.dart';

class CreateAdScreen extends StatefulWidget {
  const CreateAdScreen({super.key});
  @override
  State<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends State<CreateAdScreen> {
  final _captionCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _picked = [];

  @override
  void dispose() { _captionCtrl.dispose(); _linkCtrl.dispose(); super.dispose(); }

  Future<void> _pickMedia() async {
    final files = await _picker.pickMultipleMedia();
    if (files.isNotEmpty) setState(() => _picked.addAll(files));
  }

  Future<void> _submit() async {
    final cubit = context.read<AdsCubit>();
    final ok = await cubit.createAd(
      caption: _captionCtrl.text.trim().isEmpty ? null : _captionCtrl.text.trim(),
      link: _linkCtrl.text.trim().isEmpty ? null : _linkCtrl.text.trim(),
      files: _picked,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RC.surface,
      body: BlocListener<AdsCubit, AdsState>(
        listener: (ctx, state) {
          if (state is AdsFailure) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: RC.error,
            ));
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;
            if (isWide) return _WideCreateLayout(
              caption: _captionCtrl,
              link: _linkCtrl,
              picked: _picked,
              onPickMedia: _pickMedia,
              onRemove: (i) => setState(() => _picked.removeAt(i)),
              onSubmit: _submit,
            );
            return _NarrowCreateLayout(
              caption: _captionCtrl,
              link: _linkCtrl,
              picked: _picked,
              onPickMedia: _pickMedia,
              onRemove: (i) => setState(() => _picked.removeAt(i)),
              onSubmit: _submit,
            );
          },
        ),
      ),
    );
  }
}

// ── Wide layout (two-column) ───────────────────────────────────────────────────

class _WideCreateLayout extends StatelessWidget {
  final TextEditingController caption;
  final TextEditingController link;
  final List<XFile> picked;
  final VoidCallback onPickMedia;
  final ValueChanged<int> onRemove;
  final VoidCallback onSubmit;

  const _WideCreateLayout({
    required this.caption,
    required this.link,
    required this.picked,
    required this.onPickMedia,
    required this.onRemove,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      // Left: form
      Expanded(
        flex: 6,
        child: Column(children: [
          // Header bar
          Container(
            color: RC.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: RC.black),
                style: IconButton.styleFrom(
                  backgroundColor: RC.grey100,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 16),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Create New Ad', style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700,
                    color: RC.black, fontFamily: 'GeneralSans')),
                Text('Fill in the details and add media',
                    style: TextStyle(fontSize: 13, color: RC.grey600,
                        fontFamily: 'GeneralSans')),
              ]),
            ]),
          ),
          const Divider(height: 1, color: RC.grey200),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('Ad Caption'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: caption,
                    maxLines: 5,
                    style: const TextStyle(fontFamily: 'GeneralSans', fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Write something compelling about your brand...',
                      hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
                      filled: true, fillColor: RC.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.grey200)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.grey200)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.black, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel('Ad Link (optional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: link,
                    keyboardType: TextInputType.url,
                    style: const TextStyle(fontFamily: 'GeneralSans', fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'https://yourstore.com/product',
                      hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
                      prefixIcon: const Icon(Icons.link, color: RC.grey400, size: 20),
                      filled: true, fillColor: RC.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.grey200)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.grey200)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: RC.black, width: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionLabel('Media (images & videos)'),
                  const SizedBox(height: 8),
                  // Media grid
                  if (picked.isNotEmpty) ...[
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
                      itemCount: picked.length,
                      itemBuilder: (_, i) => _MediaThumb(
                          file: picked[i], onRemove: () => onRemove(i)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _AddMediaButton(onTap: onPickMedia),
                ],
              ),
            ),
          ),
          // Submit footer
          _SubmitFooter(onSubmit: onSubmit),
        ]),
      ),
      // Right: preview panel
      Container(
        width: 320,
        color: RC.black,
        child: _PreviewPanel(caption: caption, picked: picked),
      ),
    ]);
  }
}

// ── Narrow layout ──────────────────────────────────────────────────────────────

class _NarrowCreateLayout extends StatelessWidget {
  final TextEditingController caption;
  final TextEditingController link;
  final List<XFile> picked;
  final VoidCallback onPickMedia;
  final ValueChanged<int> onRemove;
  final VoidCallback onSubmit;

  const _NarrowCreateLayout({
    required this.caption,
    required this.link,
    required this.picked,
    required this.onPickMedia,
    required this.onRemove,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // App bar
      Container(
        color: RC.black,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: RC.white),
              ),
              const SizedBox(width: 8),
              const Text('Create Ad', style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700,
                  color: RC.white, fontFamily: 'GeneralSans')),
            ]),
          ),
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _SectionLabel('Caption'),
            const SizedBox(height: 8),
            TextField(
              controller: caption,
              maxLines: 4,
              style: const TextStyle(fontFamily: 'GeneralSans', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Write something about your ad...',
                hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
                filled: true, fillColor: RC.white,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.grey200)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.grey200)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.black, width: 1.5)),
              ),
            ),
            const SizedBox(height: 16),
            _SectionLabel('Ad Link (optional)'),
            const SizedBox(height: 8),
            TextField(
              controller: link,
              keyboardType: TextInputType.url,
              style: const TextStyle(fontFamily: 'GeneralSans', fontSize: 14),
              decoration: InputDecoration(
                hintText: 'https://yourstore.com/product',
                hintStyle: const TextStyle(color: RC.grey400, fontFamily: 'GeneralSans'),
                prefixIcon: const Icon(Icons.link, color: RC.grey400, size: 20),
                filled: true, fillColor: RC.white,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.grey200)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.grey200)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: RC.black, width: 1.5)),
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel('Media'),
            const SizedBox(height: 8),
            if (picked.isNotEmpty) ...[
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: picked.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => _MediaThumb(
                      file: picked[i], onRemove: () => onRemove(i)),
                ),
              ),
              const SizedBox(height: 12),
            ],
            _AddMediaButton(onTap: onPickMedia),
            const SizedBox(height: 32),
          ]),
        ),
      ),
      _SubmitFooter(onSubmit: onSubmit),
    ]);
  }
}

// ── Reusable sub-widgets ───────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
          color: RC.grey800, fontFamily: 'GeneralSans'));
}

class _MediaThumb extends StatelessWidget {
  final XFile file;
  final VoidCallback onRemove;
  const _MediaThumb({required this.file, required this.onRemove});

  bool get _isVideo {
    final l = file.name.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _isVideo
            ? Container(
                width: 110, height: 110,
                color: RC.black,
                child: const Center(child: Icon(
                    Icons.play_circle_outline, color: RC.white, size: 40)))
            : kIsWeb
                ? Image.network(file.path,
                    width: 110, height: 110, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : Image.file(File(file.path),
                    width: 110, height: 110, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder()),
      ),
      Positioned(
        top: 4, right: 4,
        child: GestureDetector(
          onTap: onRemove,
          child: Container(
            width: 22, height: 22,
            decoration: const BoxDecoration(
                color: RC.black, shape: BoxShape.circle),
            child: const Icon(Icons.close, size: 14, color: RC.white),
          ),
        ),
      ),
    ],
  );

  Widget _placeholder() => Container(
      width: 110, height: 110, color: RC.grey100,
      child: const Icon(Icons.videocam_outlined, color: RC.grey400, size: 36));
}

class _AddMediaButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddMediaButton({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: RC.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RC.grey200, width: 1.5),
      ),
      child: Column(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: RC.grey100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.add_photo_alternate_outlined,
              color: RC.grey600, size: 24),
        ),
        const SizedBox(height: 12),
        const Text('Click to add images or videos', style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w500,
            color: RC.black, fontFamily: 'GeneralSans')),
        const SizedBox(height: 4),
        const Text('PNG, JPG, MP4, MOV supported',
            style: TextStyle(fontSize: 12, color: RC.grey400,
                fontFamily: 'GeneralSans')),
      ]),
    ),
  );
}

class _SubmitFooter extends StatelessWidget {
  final VoidCallback onSubmit;
  const _SubmitFooter({required this.onSubmit});

  @override
  Widget build(BuildContext context) => Container(
    color: RC.white,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    child: SafeArea(
      top: false,
      child: BlocBuilder<AdsCubit, AdsState>(
        builder: (_, state) {
          final creating = state is AdsCreating;
          return Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: RC.black,
                  side: const BorderSide(color: RC.grey200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Cancel',
                    style: TextStyle(fontFamily: 'GeneralSans')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: creating ? null : onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RC.accent, foregroundColor: RC.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: creating
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(
                            color: RC.black, strokeWidth: 2))
                    : const Text('Publish Ad', style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700,
                        fontFamily: 'GeneralSans')),
              ),
            ),
          ]);
        },
      ),
    ),
  );
}

// ── Preview panel (wide only) ──────────────────────────────────────────────────

class _PreviewPanel extends StatefulWidget {
  final TextEditingController caption;
  final List<XFile> picked;
  const _PreviewPanel({required this.caption, required this.picked});
  @override
  State<_PreviewPanel> createState() => _PreviewPanelState();
}

class _PreviewPanelState extends State<_PreviewPanel> {
  @override
  void initState() {
    super.initState();
    widget.caption.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    widget.caption.removeListener(_refresh);
    super.dispose();
  }

  bool _isVideo(String name) {
    final l = name.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.picked.isNotEmpty ? widget.picked.first : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 28, 24, 0),
          child: Text('Preview', style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: RC.grey400, fontFamily: 'GeneralSans')),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: RC.blackCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RC.grey800),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store header
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    CircleAvatar(radius: 16, backgroundColor: RC.accent,
                        child: const Text('S',
                            style: TextStyle(fontSize: 14, color: RC.black,
                                fontWeight: FontWeight.w700))),
                    const SizedBox(width: 10),
                    const Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your Store', style: TextStyle(
                            color: RC.white, fontSize: 13,
                            fontWeight: FontWeight.w600, fontFamily: 'GeneralSans')),
                        Text('Sponsored', style: TextStyle(
                            color: RC.accent, fontSize: 10,
                            fontFamily: 'GeneralSans')),
                      ],
                    )),
                  ]),
                ),
                // Media preview
                if (first != null)
                  ClipRRect(
                    child: _isVideo(first.name)
                        ? Container(
                            height: 160, color: RC.black,
                            child: const Center(child: Icon(
                                Icons.play_circle_outline, color: RC.white, size: 48)))
                        : kIsWeb
                            ? Image.network(first.path,
                                height: 160, width: double.infinity, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                    height: 160, color: RC.blackDeep,
                                    child: const Icon(Icons.image, color: RC.grey600)))
                            : Image.file(File(first.path),
                                height: 160, width: double.infinity, fit: BoxFit.cover),
                  )
                else
                  Container(
                    height: 120,
                    color: RC.blackDeep,
                    child: const Center(
                      child: Icon(Icons.add_photo_alternate_outlined,
                          color: RC.grey600, size: 40),
                    ),
                  ),
                // Caption
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    widget.caption.text.isEmpty
                        ? 'Your ad caption will appear here...'
                        : widget.caption.text,
                    maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: widget.caption.text.isEmpty
                            ? RC.grey600 : RC.white,
                        fontSize: 13, fontFamily: 'GeneralSans'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
