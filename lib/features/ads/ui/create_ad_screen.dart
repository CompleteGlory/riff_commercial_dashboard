import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../logic/cubit/ads_cubit.dart';
import '../logic/cubit/ads_state.dart';

class CreateAdScreen extends StatefulWidget {
  const CreateAdScreen({super.key});
  @override
  State<CreateAdScreen> createState() => _CreateAdScreenState();
}

class _CreateAdScreenState extends State<CreateAdScreen> {
  final _captionCtrl = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _picked = [];

  @override
  void dispose() { _captionCtrl.dispose(); super.dispose(); }

  Future<void> _pickMedia() async {
    final files = await _picker.pickMultipleMedia();
    if (files.isNotEmpty) setState(() => _picked.addAll(files));
  }

  Future<void> _submit() async {
    final cubit = context.read<AdsCubit>();
    final ok = await cubit.createAd(
      caption: _captionCtrl.text.trim().isEmpty ? null : _captionCtrl.text.trim(),
      files: _picked,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Ad'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: BlocListener<AdsCubit, AdsState>(
        listener: (ctx, state) {
          if (state is AdsFailure) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Caption',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(
                controller: _captionCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Write something about your ad...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true, fillColor: Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Media (images / videos)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              if (_picked.isNotEmpty)
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _picked.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: kIsWeb
                              ? Image.network(_picked[i].path,
                                  width: 110, height: 110, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 110, height: 110,
                                    color: Colors.grey.shade200,
                                    child: const Icon(Icons.videocam, size: 36, color: Colors.grey),
                                  ))
                              : Image.file(File(_picked[i].path),
                              width: 110, height: 110, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 110, height: 110, color: Colors.grey.shade200,
                                child: const Icon(Icons.videocam, size: 36, color: Colors.grey),
                              )),
                        ),
                        Positioned(
                          top: 4, right: 4,
                          child: GestureDetector(
                            onTap: () => setState(() => _picked.removeAt(i)),
                            child: Container(
                              decoration: const BoxDecoration(
                                  color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickMedia,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Add media'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 32),
              BlocBuilder<AdsCubit, AdsState>(
                builder: (_, state) {
                  final creating = state is AdsCreating;
                  return SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: creating ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black, foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: creating
                          ? const SizedBox(width: 22, height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Publish Ad', style: TextStyle(fontSize: 16)),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
