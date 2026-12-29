import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';
import '../widgets/trazo.dart';
import '../widgets/entrada.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _dateTime = DateTime.now().add(const Duration(days: 1));
  bool _isPublic = false;
  bool _saving = false;
  Uint8List? _imageBytes;
  int _fallos = 0;

  /// Campos obligatorios ya puestos: cada uno es un tramo del cerco.
  int get _hechos =>
      [_titleCtrl, _locationCtrl].where((c) => c.text.trim().isNotEmpty).length;

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(_alEscribir);
    _locationCtrl.addListener(_alEscribir);
  }

  void _alEscribir() => setState(() {});

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 92,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (mounted) setState(() => _imageBytes = bytes);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (!mounted) return;
    setState(() {
      _dateTime = DateTime(date.year, date.month, date.day,
          time?.hour ?? _dateTime.hour, time?.minute ?? _dateTime.minute);
    });
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final user = ref.read(userProfileProvider).valueOrNull;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final clubId = user?.clubId;
    if (uid == null || clubId == null) return;

    if (_titleCtrl.text.trim().isEmpty || _locationCtrl.text.trim().isEmpty) {
      setState(() => _fallos++);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.eventTitleLocationRequired),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      // Necesitamos el nombre del club para denormalizarlo en el evento.
      final clubSnap = await FirebaseFirestore.instance
          .collection('clubs')
          .doc(clubId)
          .get();
      final clubName = clubSnap.data()?['name'] as String? ?? 'Club';

      String? imageUrl, imagePath;
      if (_imageBytes != null) {
        final up =
            await EventsService.uploadImage(uid: uid, bytes: _imageBytes!);
        imageUrl = up.url;
        imagePath = up.path;
      }

      await EventsService.create(
        clubId: clubId,
        clubName: clubName,
        title: _titleCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        dateTime: _dateTime,
        notes: _notesCtrl.text.trim(),
        isPublic: _isPublic,
        creatorUid: uid,
        creatorName: user?.displayName.trim() ?? '',
        imageUrl: imageUrl,
        imageStoragePath: imagePath,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _fallos++);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            l.eventCreateError(e.toString()),
          ),
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l.newEventTitle)),
      body: EscenaConHoja(
          escena: ManzanaTrazo(
            desde: 0,
            progreso: 0.42 * _hechos,
            esperando: _saving,
            fallos: _fallos,
            alto: 140,
          ),
          hoja: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Portada opcional del evento.
              _ImagePickerTile(
                  bytes: _imageBytes,
                  onPick: _pickImage,
                  onRemove: () => setState(() => _imageBytes = null)),
              const SizedBox(height: 16),
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: l.eventTitleLabel),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _locationCtrl,
                decoration: InputDecoration(
                  labelText: l.eventLocationLabel,
                  hintText: l.eventLocationHint,
                ),
              ),
              const SizedBox(height: 16),

              // Fecha y hora
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF45433F)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                            DateFormat.yMMMEd(l.localeName)
                                .add_jm()
                                .format(_dateTime),
                            style: AppTextStyles.bodyLarge),
                      ),
                      const SizedBox(width: 8),
                      Text(l.changeAction,
                          style: AppTextStyles.labelLarge
                              .copyWith(color: AppColors.accent)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _notesCtrl,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l.eventNotesLabel,
                  hintText: l.eventNotesHint,
                ),
              ),
              const SizedBox(height: 8),

              SwitchListTile(
                value: _isPublic,
                onChanged: (v) => setState(() => _isPublic = v),
                contentPadding: EdgeInsets.zero,
                title: Text(l.eventPublishGeneralBoard),
                subtitle: Text(l.eventPublicDescription,
                    style: AppTextStyles.caption),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: conToque(_saving ? null : _submit, Haptica.accion),
                child: _saving
                    ? const TrazoGiro(size: 20)
                    : Text(l.communityCreateEvent),
              ),
            ],
          )),
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  const _ImagePickerTile({
    required this.bytes,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? bytes;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (bytes != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              bytes!,
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: AppColors.background,
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: AppColors.textPrimary),
                onPressed: onRemove,
                tooltip: l.removeImage,
              ),
            ),
          ),
        ],
      );
    }
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF45433F)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const RenderTrazos('salida', alto: 74),
            const SizedBox(height: 6),
            Text(l.addOptionalCover, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
