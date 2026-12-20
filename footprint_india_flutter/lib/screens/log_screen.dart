import 'package:flutter/material.dart';
import 'package:footprint_india_client/footprint_india_client.dart';

import '../client.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key, required this.ownerId, required this.onOpen});
  final String ownerId;
  final ValueChanged<PlaceReport> onOpen;

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  bool _bookmarksOnly = false;
  late Future<List<UserLog>> _logs = _load();

  Future<List<UserLog>> _load() => client.place.getUserLogs(
    widget.ownerId,
    _bookmarksOnly,
  );

  void _refresh() => setState(() => _logs = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exploration Log')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('All places')),
                ButtonSegment(value: true, label: Text('Bookmarks')),
              ],
              selected: {_bookmarksOnly},
              onSelectionChanged: (value) {
                setState(() {
                  _bookmarksOnly = value.first;
                  _logs = _load();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<UserLog>>(
              future: _logs,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _message(
                    context,
                    'Could not load your exploration log.',
                    action: TextButton(
                      onPressed: _refresh,
                      child: const Text('Try again'),
                    ),
                  );
                }
                final logs = snapshot.data ?? const <UserLog>[];
                if (logs.isEmpty) {
                  return _message(
                    context,
                    _bookmarksOnly
                        ? 'Save a place with the bookmark icon to find it here.'
                        : 'Places you explore will be collected here.',
                    icon: _bookmarksOnly
                        ? Icons.bookmark_border
                        : Icons.explore_outlined,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    itemCount: logs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _LogCard(
                      log: logs[index],
                      ownerId: widget.ownerId,
                      onChanged: _refresh,
                      onOpen: () => _open(logs[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _open(UserLog log) async {
    final id = log.placeReportId;
    try {
      final report = await client.place.getReportById(id);
      if (report != null && mounted) widget.onOpen(report);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open this place: $error')),
        );
      }
    }
  }

  Widget _message(
    BuildContext context,
    String message, {
    IconData icon = Icons.history,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center),
            ?action,
          ],
        ),
      ),
    );
  }
}

class _LogCard extends StatefulWidget {
  const _LogCard({
    required this.log,
    required this.ownerId,
    required this.onChanged,
    required this.onOpen,
  });
  final UserLog log;
  final String ownerId;
  final VoidCallback onChanged;
  final VoidCallback onOpen;

  @override
  State<_LogCard> createState() => _LogCardState();
}

class _LogCardState extends State<_LogCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final log = widget.log;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: (log.coverPhotoUrl ?? '').isNotEmpty
                      ? Image.network(
                          log.coverPhotoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _coverPlaceholder(),
                        )
                      : _coverPlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      log.placeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(log.stateOrRegion),
                    const SizedBox(height: 5),
                    Text(
                      _visitedDate(log.viewedAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if ((log.personalNote ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        log.personalNote!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                PopupMenuButton<String>(
                  onSelected: _performAction,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'bookmark',
                      child: Text(
                        log.isBookmarked ? 'Remove bookmark' : 'Bookmark',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'note',
                      child: Text('Edit travel note'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Remove from log'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _coverPlaceholder() => Container(
    color: Theme.of(context).colorScheme.secondary.withValues(alpha: .13),
    child: Icon(
      Icons.temple_hindu_outlined,
      color: Theme.of(context).colorScheme.secondary,
    ),
  );

  String _visitedDate(DateTime date) {
    final local = date.toLocal();
    return 'Last explored ${local.day}/${local.month}/${local.year}';
  }

  Future<void> _performAction(String action) async {
    if (action == 'note') {
      await _editNote();
      return;
    }
    setState(() => _busy = true);
    try {
      if (action == 'bookmark') {
        await client.place.toggleBookmark(
          widget.ownerId,
          widget.log.placeReportId,
        );
      } else if (action == 'delete' && widget.log.id != null) {
        await client.place.deleteUserLog(widget.ownerId, widget.log.id!);
      }
      widget.onChanged();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update this log item: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(
      text: widget.log.personalNote ?? '',
    );
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Travel note'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText: 'Add a memory or reminder…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save note'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null) return;
    setState(() => _busy = true);
    try {
      await client.place.updateTravelNote(
        widget.ownerId,
        widget.log.placeReportId,
        note,
      );
      widget.onChanged();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your note: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
