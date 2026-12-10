import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'avatar_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  bool _working = false;

  Future<void> _choose(ImageSource source) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      if (!mounted) return;
      final documents = await getApplicationDocumentsDirectory();
      final destination = File(
        '${documents.path}${Platform.pathSeparator}avatar.jpg',
      );
      await File(picked.path).copy(destination.path);
      if (!mounted) return;
      await context.read<AvatarModel>().setPath(destination.path);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isGranted) {
      await _choose(ImageSource.camera);
      return;
    }
    if (status.isPermanentlyDenied) {
      await _showSettingsDialog();
      return;
    }
    final message = status.isRestricted
        ? 'Camera access is restricted on this device.'
        : 'Camera permission was denied. You can still choose a photo.';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission is blocked'),
        content: const Text(
          'Android will not ask again. Open app settings and allow Camera to take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (!mounted || open != true) return;
    final opened = await openAppSettings();
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open app settings')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<AvatarModel>().path;
    final file = path == null ? null : File(path);
    final hasPhoto = file?.existsSync() ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 64,
                backgroundImage: hasPhoto ? FileImage(file!) : null,
                child: hasPhoto
                    ? null
                    : const Text('U', style: TextStyle(fontSize: 48)),
              ),
              const SizedBox(height: 16),
              Text(
                'Your profile photo',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'The selected image is copied into Documents and survives a restart.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _working ? null : () => _choose(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose photo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _working ? null : _takePhoto,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take photo'),
              ),
              if (_working) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
