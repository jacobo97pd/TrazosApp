import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../conquest/conquest_post.dart';
import '../conquest/conquest_providers.dart';
import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/trazo.dart';

/// Datos de la conquista para asociar la publicación.
class ConquestContext {
  const ConquestContext({
    this.zoneName = '',
    this.activityId,
    this.distanceMeters = 0,
    this.durationSeconds = 0,
    this.paceMinPerKm = 0,
  });
  final String zoneName;
  final String? activityId;
  final double distanceMeters;
  final int durationSeconds;
  final double paceMinPerKm;
}

Future<void> showCreatePostSheet(BuildContext context, ConquestContext ctx) {
  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CreatePostSheet(ctx: ctx),
  );
}

class _CreatePostSheet extends ConsumerStatefulWidget {
  const _CreatePostSheet({required this.ctx});
  final ConquestContext ctx;
  @override
  ConsumerState<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<_CreatePostSheet> {
  final _caption = TextEditingController();
  ConquestVisibility _visibility =
      ConquestVisibility.onlyMe; // nunca público por defecto
  Uint8List? _pickedBytes;
  ConquestType _type = ConquestType.text;
  bool _isStory = false;
  bool _busy = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source, ConquestType type) async {
    final x = await ImagePicker().pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.front, // selfie
      maxWidth: 2000,
      imageQuality: 95,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() {
      _pickedBytes = bytes;
      _type = type;
    });
  }

  Future<void> _submit({required bool private}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      String? mediaUrl, thumbUrl;
      if (_pickedBytes != null) {
        final up = await ref
            .read(conquestMediaServiceProvider)
            .uploadImage(userId: uid, bytes: _pickedBytes!);
        mediaUrl = up.mediaUrl;
        thumbUrl = up.thumbnailUrl;
      }
      final now = DateTime.now();
      final post = ConquestPost(
        id: const Uuid().v4(),
        userId: uid,
        type: _pickedBytes != null ? _type : ConquestType.text,
        visibility: private ? ConquestVisibility.onlyMe : _visibility,
        createdAt: now,
        activityId: widget.ctx.activityId,
        caption: _caption.text.trim(),
        mediaUrl: mediaUrl,
        thumbnailUrl: thumbUrl,
        expiresAt:
            _isStory ? ref.read(storyServiceProvider).expiresAtFrom(now) : null,
        zoneNameSnapshot: widget.ctx.zoneName,
        distanceSnapshot: widget.ctx.distanceMeters,
        durationSnapshot: widget.ctx.durationSeconds,
        paceSnapshot: widget.ctx.paceMinPerKm,
      );
      await ref.read(conquestPostRepositoryProvider).create(post);
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l.conquestSaved)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.conquestSaveError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final zoneName =
        widget.ctx.zoneName.isEmpty || widget.ctx.zoneName == 'Territorio'
            ? l.territoryFallbackName
            : widget.ctx.zoneName;
    // Limita la altura y permite scroll: con el teclado abierto en pantallas
    // pequeñas el contenido nunca desborda.
    final maxHeight = MediaQuery.of(context).size.height * 0.9;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.viewInsetsOf(context).bottom +
                MediaQuery.paddingOf(context).bottom +
                20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.leaveMyMark, style: AppTextStyles.displayMedium),
                      const SizedBox(height: 4),
                      Text(l.conqueredZone(zoneName),
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                if (_pickedBytes == null) ...[
                  const SizedBox(width: 12),
                  const RenderTrazos('camara', ancho: 104),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (_pickedBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(_pickedBytes!,
                    height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _pick(ImageSource.camera, ConquestType.selfie),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: Text(l.selfieAction),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _pick(ImageSource.gallery, ConquestType.photo),
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: Text(l.photoAction),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _caption,
              maxLength: 200,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l.optionalCaptionLabel,
              ),
            ),
            Row(
              children: [
                Text(l.visibilityLabel, style: AppTextStyles.caption),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<ConquestVisibility>(
                    value: _visibility,
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceAlt,
                    style: AppTextStyles.bodyLarge,
                    onChanged: (v) => setState(() => _visibility = v!),
                    items: [
                      DropdownMenuItem(
                          value: ConquestVisibility.onlyMe,
                          child: Text(l.onlyMeVisibility)),
                      DropdownMenuItem(
                          value: ConquestVisibility.connections,
                          child: Text(l.runnersConnections)),
                      DropdownMenuItem(
                          value: ConquestVisibility.public,
                          child: Text(l.publicOnTrazosVisibility)),
                    ],
                  ),
                ),
              ],
            ),
            Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isStory,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _isStory = value),
                  secondary: const Icon(Icons.auto_awesome_outlined),
                  title: Text(l.shareAsStory),
                  subtitle: Text(l.storyExpiresIn24Hours),
                )),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: conToque(
                    _busy ? null : () => _submit(private: false),
                    Haptica.accion),
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(l.publishAction),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed:
                    conToque(_busy ? null : () => _submit(private: true)),
                child: Text(l.savePrivately),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
