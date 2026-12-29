import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/haptics.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../models/event_model.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';
import 'trazo.dart';

String _formatEventDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.MMMEd(locale).add_jm().format(date);
}

/// Tarjeta de evento (club y tablón), con portada opcional a la derecha.
class EventCard extends ConsumerStatefulWidget {
  const EventCard({
    super.key,
    required this.event,
    this.showClubName = false,
    this.featured = false,
  });

  final EventModel event;
  final bool showClubName;
  final bool featured;

  @override
  ConsumerState<EventCard> createState() => _EventCardState();
}

class _EventCardState extends ConsumerState<EventCard> {
  bool _busy = false;

  Future<void> _toggle(String uid, String name) async {
    if (_busy) return;
    Haptica.accion();
    setState(() => _busy = true);
    try {
      if (widget.event.isAttending(uid)) {
        await EventsService.leave(widget.event, uid);
      } else {
        await EventsService.join(widget.event, uid, name);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            AppLocalizations.of(context).errorWithDetails(e.toString()),
          ),
        ));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.eventDeleteTitle),
        content: Text(l.eventDeleteConfirmation(widget.event.title)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) await EventsService.delete(widget.event);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = widget.event;
    final user = ref.watch(userProfileProvider).valueOrNull;
    final uid = user?.uid;
    final name = user?.displayName.trim() ?? '';
    final attending = uid != null && e.isAttending(uid);
    final canManage = uid != null && uid == e.createdBy;
    final active = widget.featured && !e.isPast;
    final hasImage = e.imageUrl != null && e.imageUrl!.isNotEmpty;
    // Sin portada propia va el arco de salida, si la pantalla deja sitio.
    final conPortada = hasImage ||
        MediaQuery.sizeOf(context).width >= 360 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final arco = ColoredBox(
      color: AppColors.surfaceAlt,
      child: Padding(
        // Hueco para que la etiqueta "Público" no tape el arco.
        padding: EdgeInsets.fromLTRB(6, e.isPublic ? 38 : 6, 6, 6),
        child: const Center(child: RenderTrazos('salida')),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        borde: active ? AppColors.accent : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Columna de información (izquierda).
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (widget.featured)
                              _Badge(
                                icon: Icons.star_rounded,
                                label: l.eventFeaturedBadge,
                                color: AppColors.accent,
                              ),
                            if (widget.featured) const SizedBox(width: 6),
                            // Sin portada, "Público" va aquí arriba.
                            if (!conPortada && e.isPublic)
                              _Badge(
                                icon: Icons.public_rounded,
                                label: l.publicVisibility,
                                color: AppColors.textPrimary,
                              ),
                            const Spacer(),
                            if (canManage)
                              IconButton(
                                onPressed: _delete,
                                tooltip: l.delete,
                                icon: const Icon(Icons.delete_outline_rounded,
                                    size: 22, color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          e.title,
                          style: AppTextStyles.headlineLarge,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.showClubName && e.clubName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.shield_outlined,
                                  size: 14, color: AppColors.textPrimary),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  e.clubName,
                                  style: AppTextStyles.caption
                                      .copyWith(color: AppColors.textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        _IconLine(
                            icon: Icons.calendar_today_rounded,
                            text: _formatEventDate(context, e.dateTime)),
                        const SizedBox(height: 6),
                        _IconLine(icon: Icons.place_rounded, text: e.location),
                        if (e.notes.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _IconLine(
                              icon: Icons.notes_rounded,
                              text: e.notes,
                              maxLines: 3),
                        ],
                      ],
                    ),
                  ),

                  // Portada (derecha), a toda la altura de la tarjeta.
                  if (conPortada) ...[
                    const SizedBox(width: 14),
                    Container(
                      width: 112,
                      constraints: const BoxConstraints(minHeight: 128),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (hasImage)
                              CachedNetworkImage(
                                imageUrl: e.imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => const ColoredBox(
                                    color: AppColors.surfaceAlt),
                                errorWidget: (_, __, ___) => arco,
                              )
                            else
                              arco,
                            if (e.isPublic)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: _Badge(
                                  icon: Icons.public_rounded,
                                  label: l.publicVisibility,
                                  color: AppColors.textPrimary,
                                  solid: true,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            _AttendeesBar(event: e),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: e.isPast
                  ? OutlinedButton(
                      onPressed: null,
                      child: Text(l.eventEnded),
                    )
                  : (attending
                      ? OutlinedButton.icon(
                          onPressed: _busy ? null : () => _toggle(uid, name),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(l.eventAttendingLeave),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(
                                color: AppColors.textPrimary, width: 1.5),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: (_busy || uid == null)
                              ? null
                              : () => _toggle(uid, name),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(l.eventJoin),
                        )),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendeesBar extends StatelessWidget {
  const _AttendeesBar({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = event.attendees.values
        .map((name) => localizedRunnerName(l, name))
        .toList();
    final shown = names.take(3).toList();
    final extra = names.length - shown.length;

    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          const Icon(Icons.group_rounded,
              size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            l.eventAttendeeCount(event.attendeeCount),
            style: AppTextStyles.labelMedium,
          ),
          const Spacer(),
          if (names.length == 1) ...[
            _InitialAvatar(name: names.first),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                names.first,
                style: AppTextStyles.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ] else if (names.isNotEmpty) ...[
            for (var i = 0; i < shown.length; i++)
              Align(
                widthFactor: 0.72,
                child: _InitialAvatar(name: shown[i]),
              ),
            if (extra > 0) ...[
              const SizedBox(width: 10),
              Text(
                '+${formatLocalizedNumber(l, extra)}',
                style: AppTextStyles.caption,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) =>
      AvatarTrazos(nombre: name, size: 32, anillo: AppColors.background);
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    this.solid = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? AppColors.background : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label, style: AppTextStyles.labelMedium.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text, this.maxLines = 2});

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
