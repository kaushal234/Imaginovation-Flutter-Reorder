import 'package:flutter/material.dart';

import 'api.dart';

class ReorderScreen extends StatefulWidget {
  const ReorderScreen({super.key, required this.strategy});

  final String strategy; // 'shift' or 'position'

  @override
  State<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends State<ReorderScreen> {
  List<Task> _tasks = [];
  bool _loading = true;
  String? _error;

  bool get _isShift => widget.strategy == 'shift';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tasks = await Api.instance.fetchTasks(widget.strategy);
      setState(() {
        _tasks = tasks;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    // ReorderableListView reports newIndex as if the row were still there.
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex == oldIndex) return;

    final previous = List<Task>.from(_tasks);
    final moved = _tasks[oldIndex];
    setState(() {
      _tasks
        ..removeAt(oldIndex)
        ..insert(newIndex, moved);
    });

    try {
      if (_isShift) {
        await Api.instance.reorderByShift(id: moved.id, to: newIndex + 1);
      } else {
        // Spaced: tell the server the two new neighbours.
        final before = newIndex > 0 ? _tasks[newIndex - 1] : null;
        final after = newIndex < _tasks.length - 1 ? _tasks[newIndex + 1] : null;
        await Api.instance.reorderByPosition(
          id: moved.id,
          beforeId: before?.id,
          afterId: after?.id,
        );
      }

      final fresh = await Api.instance.fetchTasks(widget.strategy);
      if (!mounted) return;
      setState(() => _tasks = fresh);
    } catch (e) {
      setState(() => _tasks = previous);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  String _value(Task task) {
    final v = _isShift ? task.sortIndex?.toString() : task.position?.toString();
    return v ?? '—';
  }

  @override
  Widget build(BuildContext context) {
    final column = _isShift ? 'sort_index' : 'position';
    return Scaffold(
      appBar: AppBar(
        title: Text(_isShift ? 'Reorder by shifting' : 'Reorder by position'),
        actions: [
          IconButton(
            tooltip: 'Reload from server',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_error != null) {
            return Center(child: Text(_error!));
          }
          return ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: _tasks.length,
            onReorder: _onReorder,
            itemBuilder: (context, index) {
              final task = _tasks[index];
              return ListTile(
                key: ValueKey(task.id),
                leading: CircleAvatar(
                  radius: 14,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                title: Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '$column: ${_value(task)}',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
                trailing: ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
