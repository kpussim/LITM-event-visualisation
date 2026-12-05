import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;
  final String uid;
  final bool initialRsvped;

  const EventDetailScreen({
    super.key,
    required this.event,
    required this.uid,
    required this.initialRsvped,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _firestoreService = FirestoreService();
  late bool _isRsvped;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _isRsvped = widget.initialRsvped;
  }

  Future<void> _handleRsvp() async {
    setState(() => _isUpdating = true);
    try {
      await _firestoreService.toggleRsvp(widget.uid, widget.event.id, _isRsvped);
      setState(() => _isRsvped = !_isRsvped);
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: LitmTheme.blushBorder, height: 1),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: LitmTheme.crimsonSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.event.category,
                        style: const TextStyle(
                          color: LitmTheme.crimson,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.event.title,
                      style: const TextStyle(
                        color: LitmTheme.ink,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _InfoRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Date',
                      value: widget.event.date,
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      label: 'Time',
                      value: widget.event.time,
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.location_on_rounded,
                      label: 'Location',
                      value: widget.event.location,
                    ),
                    const SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.groups_rounded,
                      label: 'Hosted by',
                      value: widget.event.organizer,
                    ),
                    const Divider(height: 36, color: LitmTheme.blushBorder),
                    const Text(
                      'About this event',
                      style: TextStyle(
                        color: LitmTheme.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.event.description,
                      style: const TextStyle(
                        color: LitmTheme.mutedInk,
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: _isRsvped
                          ? OutlinedButton.icon(
                              onPressed: _isUpdating ? null : _handleRsvp,
                              icon: const Icon(Icons.favorite_rounded),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: LitmTheme.crimson,
                                backgroundColor: LitmTheme.crimsonSoft,
                                side: const BorderSide(
                                  color: LitmTheme.crimson,
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              label: const Text(
                                'Going — Tap to Cancel RSVP',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            )
                          : FilledButton.icon(
                              onPressed: _isUpdating ? null : _handleRsvp,
                              icon: const Icon(Icons.favorite_border_rounded),
                              label: const Text('RSVP to Attend'),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: LitmTheme.crimsonSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: LitmTheme.crimson),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: LitmTheme.mutedInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: LitmTheme.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}