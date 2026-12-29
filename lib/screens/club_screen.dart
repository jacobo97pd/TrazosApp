import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/router.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../models/club_model.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/trazo.dart';
import '../widgets/entrada.dart';

class ClubScreen extends ConsumerWidget {
  const ClubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('RunClub')),
      body: userAsync.when(
        loading: () => const TrazoCargando(),
        error: (e, _) => EstadoVacioCentrado(
            child: EstadoVacio(titulo: l.errorWithDetails(e.toString()))),
        data: (user) {
          if (user == null) return const SizedBox.shrink();
          return user.isInClub
              ? _ClubView(clubId: user.clubId!)
              : const _NoClubView();
        },
      ),
    );
  }
}

// ── Vista cuando el usuario YA tiene club ─────────────────────────────────────
class _ClubView extends ConsumerWidget {
  const _ClubView({required this.clubId});
  final String clubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final clubAsync = ref.watch(clubProvider(clubId));
    return clubAsync.when(
      loading: () => const TrazoCargando(),
      error: (e, _) => EstadoVacioCentrado(
          child: EstadoVacio(titulo: l.errorWithDetails(e.toString()))),
      data: (club) => club == null
          ? EstadoVacioCentrado(child: EstadoVacio(titulo: l.clubNotFound))
          : _contenido(context, ref, club),
    );
  }

  Widget _contenido(BuildContext context, WidgetRef ref, ClubModel club) {
    final l = AppLocalizations.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isAdmin = uid != null && uid == club.adminId;

    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 4, 16, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        Row(
          children: [
            _ClubAvatar(club: club, canEdit: isAdmin),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(club.name, style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text(
                    [
                      l.clubCityMemberCount(club.city, club.memberCount),
                      if (isAdmin) l.clubAdminBadge,
                    ].join(' · '),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Center(child: RenderTrazos('club', alto: 190)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Dato(
              valor: formatLocalizedNumber(l, club.totalZones),
              etiqueta: l.clubZonesStat,
              tamano: 48,
              color: AppColors.accent,
            ),
          ),
          Expanded(
            child: Dato(
              valor: formatLocalizedNumber(l, club.totalKm),
              etiqueta: l.clubTotalKmStat,
              tamano: 48,
            ),
          ),
        ]),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: conToque(() => context.push(AppRoutes.clubChat)),
          icon: const Icon(Icons.chat_bubble_rounded, size: 20),
          label: Text(l.clubChatAction),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: conToque(() => context.push(AppRoutes.clubEvents)),
          icon: const Icon(Icons.event_rounded, size: 20),
          label: Text(l.clubEventsAction),
        ),
        const SizedBox(height: 24),
        _InviteCodeCard(code: club.inviteCode),
        const SizedBox(height: 28),
        TextButton.icon(
          onPressed: () => _confirmAndLeave(context, ref, club),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: Text(l.leaveClubAction),
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
        ),
        if (isAdmin)
          Text(
            l.clubAdminLeaveNotice,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

// Avatar/logo del club. El admin puede tocarlo para subir un logo a Storage.
class _ClubAvatar extends ConsumerStatefulWidget {
  const _ClubAvatar({required this.club, required this.canEdit});
  final ClubModel club;
  final bool canEdit;

  @override
  ConsumerState<_ClubAvatar> createState() => _ClubAvatarState();
}

class _ClubAvatarState extends ConsumerState<_ClubAvatar> {
  static const double _size = 72;
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    if (!widget.canEdit || _uploading) return;
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (file == null) return;

    setState(() => _uploading = true);
    try {
      final bytes = await file.readAsBytes();
      final ref =
          FirebaseStorage.instance.ref('club_logos/${widget.club.id}/logo.jpg');
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance
          .collection('clubs')
          .doc(widget.club.id)
          .update({'logoUrl': url});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context).clubLogoUpdated)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(AppLocalizations.of(context)
                .clubLogoUploadError(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.canEdit ? _pickAndUpload : null,
      child: Stack(
        children: [
          AvatarTrazos(
              nombre: widget.club.name, foto: widget.club.logoUrl, size: _size),
          if (_uploading)
            Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background.withValues(alpha: 0.6),
              ),
              child: const Center(
                child: TrazoGiro(size: 20, color: AppColors.accent),
              ),
            ),
          if (widget.canEdit)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    size: 14, color: AppColors.onAccent),
              ),
            ),
        ],
      ),
    );
  }
}

// Doble verificación antes de abandonar el club.
Future<void> _confirmAndLeave(
    BuildContext context, WidgetRef ref, ClubModel club) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;
  final isAdmin = uid == club.adminId;
  final l = AppLocalizations.of(context);

  final first = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.leaveClubAction),
      content: Text(isAdmin
          ? l.clubAdminLeaveConfirmation(club.name)
          : l.clubLeaveConfirmation(club.name)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.continueAction)),
      ],
    ),
  );
  if (first != true || !context.mounted) return;

  final second = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.confirmTitle),
      content: Text(l.clubLeaveIrreversibleConfirmation),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false), child: Text(l.noAction)),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          child: Text(l.yesLeaveClub),
        ),
      ],
    ),
  );
  if (second != true || !context.mounted) return;

  try {
    await _leaveClub(club, uid);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.clubLeftSuccess)));
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l.clubLeaveError(e.toString()))));
    }
  }
}

// Si el admin se va, hereda el club el miembro más antiguo (primero en members);
// si era el único, el club se elimina. Atómico mediante WriteBatch.
Future<void> _leaveClub(ClubModel club, String uid) async {
  final db = FirebaseFirestore.instance;
  final clubRef = db.collection('clubs').doc(club.id);
  final userRef = db.collection('users').doc(uid);
  final batch = db.batch();

  if (uid == club.adminId) {
    final remaining = club.members.where((m) => m != uid).toList();
    if (remaining.isEmpty) {
      batch.delete(clubRef);
    } else {
      batch.update(clubRef, {
        'adminId': remaining.first, // el más antiguo hereda
        'members': remaining,
      });
    }
  } else {
    batch.update(clubRef, {
      'members': FieldValue.arrayRemove([uid])
    });
  }

  batch.update(userRef, {'clubId': FieldValue.delete()});
  await batch.commit();
}

class _InviteCodeCard extends StatelessWidget {
  const _InviteCodeCard({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.clubInviteCodeLabel, style: AppTextStyles.caption),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(code,
                    style: AppTextStyles.cifra(34).copyWith(letterSpacing: 3)),
              ),
            ]),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            tooltip: MaterialLocalizations.of(context).copyButtonLabel,
            onPressed: () {
              Haptica.toque();
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l.clubCodeCopied)),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Vista cuando el usuario NO tiene club ─────────────────────────────────────
class _NoClubView extends ConsumerStatefulWidget {
  const _NoClubView();

  @override
  ConsumerState<_NoClubView> createState() => _NoClubViewState();
}

class _NoClubViewState extends ConsumerState<_NoClubView> {
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _inviteCtrl.dispose();
    super.dispose();
  }

  // Mínimo 3 caracteres para el nombre del club (null = sin error).
  static const int _minClubNameLength = 3;
  String? _nameError(AppLocalizations l) {
    final n = _nameCtrl.text.trim();
    if (n.isEmpty) return null; // no molestamos hasta que empiece a escribir
    if (n.length < _minClubNameLength) {
      return l.minCharacters(_minClubNameLength);
    }
    return null;
  }

  bool get _canCreateClub =>
      _nameCtrl.text.trim().length >= _minClubNameLength &&
      _cityCtrl.text.trim().isNotEmpty;

  int _fallos = 0;

  /// Por cualquiera de los dos caminos: crear (nombre y ciudad) o el código.
  double get _progreso {
    final crear = [
      _nameCtrl.text.trim().length >= _minClubNameLength,
      _cityCtrl.text.trim().isNotEmpty,
    ].where((h) => h).length;
    final codigo = (_inviteCtrl.text.trim().length / 6).clamp(0.0, 1.0);
    return 0.84 * (codigo > crear / 2 ? codigo : crear / 2);
  }

  // Si Firestore falla, avisa y devuelve el formulario: antes se quedaba
  // bloqueado para siempre.
  Future<void> _conCarga(Future<void> Function() accion) async {
    if (_isLoading) return;
    Haptica.accion();
    setState(() => _isLoading = true);
    try {
      await accion();
    } catch (e) {
      if (mounted) {
        setState(() => _fallos++);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                AppLocalizations.of(context).errorWithDetails(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _createClub() async {
    if (!_canCreateClub) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final clubId = const Uuid().v4();
    final code = clubId.substring(0, 6).toUpperCase();

    final club = ClubModel(
      id: clubId,
      name: _nameCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      adminId: uid,
      inviteCode: code,
      members: [uid],
    );

    await FirebaseFirestore.instance
        .collection('clubs')
        .doc(clubId)
        .set(club.toFirestore());

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({'clubId': clubId});
  }

  Future<void> _joinClub() async {
    final code = _inviteCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('clubs')
        .where('inviteCode', isEqualTo: code)
        .limit(1)
        .get();

    if (!mounted) return;

    if (snap.docs.isEmpty) {
      setState(() => _fallos++);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).clubCodeNotFound)),
      );
      return;
    }

    final clubId = snap.docs.first.id;
    await FirebaseFirestore.instance.collection('clubs').doc(clubId).update({
      'members': FieldValue.arrayUnion([uid])
    });

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({'clubId': clubId});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EscenaConHoja(
      escena: ManzanaTrazo(
        desde: 0,
        progreso: _progreso,
        esperando: _isLoading,
        fallos: _fallos,
        alto: 160,
      ),
      hoja: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.joinOrCreateClubTitle, style: AppTextStyles.displayMedium),
          const SizedBox(height: 6),
          Text(l.clubTeamRankingSubtitle,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          // Crear club
          Text(l.createRunClubTitle, style: AppTextStyles.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.clubNameLabel,
              errorText: _nameError(l),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cityCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.cityLabel),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: (_isLoading || !_canCreateClub)
                ? null
                : () => _conCarga(_createClub),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.createClubAction),
          ),

          const SizedBox(height: 32),
          Row(children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(l.orJoinWithCode, style: AppTextStyles.caption),
            ),
            const Expanded(child: Divider()),
          ]),
          const SizedBox(height: 24),

          // Unirse con código
          TextField(
            controller: _inviteCtrl,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l.clubInviteCodeLabel,
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded),
                onPressed: _isLoading ? null : () => _conCarga(_joinClub),
                tooltip: l.continueAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
