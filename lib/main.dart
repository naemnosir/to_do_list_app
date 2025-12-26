import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A884),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A884),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const MyHomePage(title: 'To-Do List'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _textController = TextEditingController();
  final List<_TodoItem> _items = <_TodoItem>[];
  _TodoFilter _filter = _TodoFilter.all;

  List<_TodoItem> get _visibleItems {
    switch (_filter) {
      case _TodoFilter.all:
        return _items;
      case _TodoFilter.active:
        return _items.where((_TodoItem item) => !item.isDone).toList();
      case _TodoFilter.completed:
        return _items.where((_TodoItem item) => item.isDone).toList();
    }
  }

  int get _doneCount =>
      _items.where((_TodoItem item) => item.isDone).length;

  int get _activeCount =>
      _items.where((_TodoItem item) => !item.isDone).length;

  String get _emptyStateText {
    switch (_filter) {
      case _TodoFilter.all:
        return 'لا توجد مهام بعد. أضف مهمة بالأعلى.';
      case _TodoFilter.active:
        return 'لا توجد مهام قيد التنفيذ.';
      case _TodoFilter.completed:
        return 'لا توجد مهام مكتملة.';
    }
  }

  void _addTask() {
    final String text = _textController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _items.insert(
        0,
        _TodoItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: text,
        ),
      );
    });

    _textController.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggleTask(String id, bool? value) {
    final bool newValue = value ?? false;
    setState(() {
      for (final _TodoItem item in _items) {
        if (item.id == id) {
          item.isDone = newValue;
          break;
        }
      }
    });
  }

  void _deleteTask(_TodoItem item) {
    final int index = _items.indexWhere((_TodoItem e) => e.id == item.id);
    if (index < 0) {
      return;
    }

    setState(() {
      _items.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حذف: ${item.title}'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            setState(() {
              _items.insert(index, item);
            });
          },
        ),
      ),
    );
  }

  void _clearCompleted() {
    if (_doneCount == 0) {
      return;
    }

    setState(() {
      _items.removeWhere((_TodoItem item) => item.isDone);
    });
  }

  Future<void> _editTask(_TodoItem item) async {
    final TextEditingController controller =
        TextEditingController(text: item.title);

    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تعديل المهمة'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => Navigator.of(context).pop(controller.text),
            decoration: const InputDecoration(
              labelText: 'اسم المهمة',
              border: OutlineInputBorder(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );

    final String newTitle = (result ?? '').trim();
    if (newTitle.isEmpty || newTitle == item.title) {
      return;
    }

    setState(() {
      item.title = newTitle;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'clear_completed') {
                _clearCompleted();
              }
            },
            itemBuilder: (BuildContext context) {
              return <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'clear_completed',
                  enabled: _doneCount > 0,
                  child: const Text('مسح المكتمل'),
                ),
              ];
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      onSubmitted: (_) => _addTask(),
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'مهمة جديدة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _addTask,
                    child: const Text('إضافة'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SegmentedButton<_TodoFilter>(
                segments: const <ButtonSegment<_TodoFilter>>[
                  ButtonSegment<_TodoFilter>(
                    value: _TodoFilter.all,
                    label: Text('الكل'),
                  ),
                  ButtonSegment<_TodoFilter>(
                    value: _TodoFilter.active,
                    label: Text('قيد التنفيذ'),
                  ),
                  ButtonSegment<_TodoFilter>(
                    value: _TodoFilter.completed,
                    label: Text('مكتمل'),
                  ),
                ],
                selected: <_TodoFilter>{_filter},
                onSelectionChanged: (Set<_TodoFilter> selection) {
                  setState(() {
                    _filter = selection.first;
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'المهام: ${_items.length}  |  قيد التنفيذ: $_activeCount  |  مكتمل: $_doneCount',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (_doneCount > 0)
                    TextButton(
                      onPressed: _clearCompleted,
                      child: const Text('مسح المكتمل'),
                    ),
                ],
              ),
              Expanded(
                child: _visibleItems.isEmpty
                    ? Center(
                        child: Text(_emptyStateText),
                      )
                    : ListView.separated(
                        itemCount: _visibleItems.length,
                        separatorBuilder: (BuildContext context, int index) {
                          return const SizedBox(height: 8);
                        },
                        itemBuilder: (BuildContext context, int index) {
                          final _TodoItem item = _visibleItems[index];

                          return Dismissible(
                            key: ValueKey<String>(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              color: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              child: Icon(
                                Icons.delete,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) => _deleteTask(item),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: Checkbox(
                                  value: item.isDone,
                                  onChanged: (bool? value) =>
                                      _toggleTask(item.id, value),
                                ),
                                title: Text(
                                  item.title,
                                  style: TextStyle(
                                    decoration: item.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: item.isDone
                                        ? Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant
                                        : null,
                                  ),
                                ),
                                trailing: IconButton(
                                  onPressed: () => _deleteTask(item),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete task',
                                ),
                                onTap: () =>
                                    _toggleTask(item.id, !item.isDone),
                                onLongPress: () => _editTask(item),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _TodoFilter { all, active, completed }

class _TodoItem {
  _TodoItem({required this.id, required this.title});

  final String id;
  String title;
  bool isDone = false;
}
