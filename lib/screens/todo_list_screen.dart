// lib/screens/todo_list_screen.dart
import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/local_storage_service.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<Todo> _todos = [];
  String _filter = 'All'; // 'All', 'Completed', 'Pending'
  bool _isLoading = true; // State untuk loading data awal

  @override
  void initState() {
    super.initState();
    _loadTodos(); // Dipanggil sekali saat widget dibuat [cite: 436]
  }

  // --- Operasi Data dan Penyimpanan ---

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
    });
    List<Todo> loadedTodos = await LocalStorageService.loadTodos();
    setState(() {
      _todos = loadedTodos;
      _isLoading = false;
    });
  }

  Future<void> _saveTodos() async {
    await LocalStorageService.saveTodos(_todos);
  }

  // --- Operasi CRUD yang Memicu setState() dan Penyimpanan ---

  void _addTodo(String title) {
    if (title.isEmpty) return;
    setState(() {
      // Panggil setState untuk membangun ulang UI [cite: 498]
      _todos.add(
        Todo(
          id: DateTime.now().toString(),
          title: title,
          createdAt: DateTime.now(),
        ),
      );
    });
    _saveTodos(); // Simpan ke storage [cite: 426, 429]
  }

  void _toggleTodo(int index) {
    setState(() {
      _todos[index].isCompleted = !_todos[index].isCompleted;
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    final deletedTitle = _todos[index].title;
    setState(() {
      _todos.removeAt(index); // Hapus data [cite: 135]
    });
    _saveTodos(); // Simpan ke storage [cite: 427, 429]
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('✅ Todo "$deletedTitle" dihapus')));
  }

  void _updateTodo(int index, String newTitle) {
    if (newTitle.isEmpty) return;
    setState(() {
      _todos[index].title = newTitle; // Update data [cite: 128]
    });
    _saveTodos(); // Simpan ke storage [cite: 428, 429]
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✏️ Todo berhasil diperbarui')),
    );
  }

  // --- Filter Data ---

  List<Todo> get _filteredTodos {
    if (_filter == 'Completed') {
      return _todos.where((todo) => todo.isCompleted).toList();
    } else if (_filter == 'Pending') {
      return _todos.where((todo) => !todo.isCompleted).toList();
    }
    return _todos;
  }

  // Mendapatkan index asli dari todo di list _todos
  int _getOriginalIndex(Todo todo) {
    return _todos.indexOf(todo);
  }

  // --- Dialog Tambah/Edit ---

  void _showAddEditDialog({Todo? todoToEdit, int? index}) {
    final isEditing = todoToEdit != null;
    final TextEditingController controller = TextEditingController(
      text: isEditing ? todoToEdit.title : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Todo' : 'Tambah Todo Baru',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nama Todo',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon: const Icon(Icons.task),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('BATAL', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (isEditing && index != null) {
                  _updateTodo(index, controller.text);
                } else {
                  _addTodo(controller.text);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 15),
              ),
              child: Text(isEditing ? 'UPDATE' : 'SIMPAN'),
            ),
          ],
        );
      },
    );
  }

  // --- Widget Build ---

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredTodos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('✨ Todo List App '),
        actions: [
          PopupMenuButton<String>(
            onSelected: (String result) {
              setState(() {
                _filter = result;
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'All', child: Text('Semua')),
              const PopupMenuItem<String>(
                value: 'Completed',
                child: Text('Selesai'),
              ),
              const PopupMenuItem<String>(
                value: 'Pending',
                child: Text('Belum Selesai'),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            ) // Menampilkan loading indicator saat data dimuat
          : filteredList.isEmpty && _todos.isNotEmpty
          ? Center(
              child: Text(
                'Tidak ada todo (${_filter})',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : filteredList.isEmpty && _todos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada todo. Mari mulai!',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              // ListView.builder untuk efisiensi [cite: 48]
              padding: const EdgeInsets.all(10),
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final todo = filteredList[index];
                final originalIndex = _getOriginalIndex(todo);

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),

                    leading: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (bool? value) {
                        _toggleTodo(originalIndex);
                      },
                      activeColor: Theme.of(
                        context,
                      ).floatingActionButtonTheme.backgroundColor,
                      checkColor: Colors.white,
                    ),

                    title: Text(
                      todo.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        decoration: todo.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: todo.isCompleted
                            ? Colors.grey.shade600
                            : Colors.indigo.shade900,
                      ),
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.indigo,
                          ),
                          tooltip: 'Edit',
                          onPressed: () => _showAddEditDialog(
                            todoToEdit: todo,
                            index: originalIndex,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          tooltip: 'Hapus',
                          onPressed: () => _deleteTodo(originalIndex),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
        tooltip: 'Tambah Todo',
      ),
    );
  }
}
