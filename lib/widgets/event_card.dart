import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_formatters.dart';
import '../models/event_model.dart';
import '../providers/auth_provider.dart';
import '../providers/events_provider.dart';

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
        backgroundColor: AppColors.surface,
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

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active
              ? AppColors.accent.withValues(alpha: 0.9)
              : AppColors.border,
          width: active ? 1.5 : 1,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.18),
                  blurRadius: 24,
                  spreadRadius: -6,
                ),
              ]
            : null,
      ),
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
                          const Spacer(),
                          // Sin imagen, "Público" va aquí arriba.
                          if (!hasImage && e.isPublic)
                            _Badge(
                              icon: Icons.public_rounded,
                              label: l.publicVisibility,
                              color: AppColors.green,
                            ),
                          if (canManage)
                            GestureDetector(
                              onTap: _delete,
                              child: const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(Icons.delete_outline_rounded,
                                    size: 20, color: AppColors.textSecondary),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        e.title,
                        style: AppTextStyles.titleLarge.copyWith(
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.showClubName && e.clubName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.shield_outlined,
                                size: 14, color: AppColors.cyan),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                e.clubName.toUpperCase(),
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.cyan),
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
                if (hasImage) ...[
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 138,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: e.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) =>
                                const ColoredBox(color: AppColors.surfaceAlt),
                            errorWidget: (_, __, ___) => const ColoredBox(
                              color: AppColors.surfaceAlt,
                              child: Icon(Icons.broken_image_outlined,
                                  color: AppColors.textDisabled),
                            ),
                          ),
                          if (e.isPublic)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: _Badge(
                                icon: Icons.public_rounded,
                                label: l.publicVisibility,
                                color: AppColors.green,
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
                          foregroundColor: AppColors.green,
                          side: const BorderSide(
                              color: AppColors.green, width: 1.5),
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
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
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: AppColors.gradientAccent,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.onAccent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? const Color(0xE6122A1C) : color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: solid ? Border.all(color: color.withValues(alpha: 0.6)) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.labelMedium
                .copyWith(color: color, fontWeight: FontWeight.w700),
          ),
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
