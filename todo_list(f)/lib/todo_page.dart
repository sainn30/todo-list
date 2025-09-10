import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'dart:convert';
import 'update_page.dart';

class TodoPage extends StatefulWidget {
  final String baseUrl;
  const TodoPage({super.key, required this.baseUrl});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List todos = [];
  final _titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  void fetchTodos() async {
    final response = await http.get(Uri.parse("${widget.baseUrl}/todo"));
    setState(() {
      todos = jsonDecode(response.body);
    });
  }

  Future<void> addTodo() async {
    if (_titleController.text.isEmpty) return;
    await http.post(
      Uri.parse("${widget.baseUrl}/todo"),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(
        {
          'title': _titleController.text,
          'done': 0,
        },
      )
    );

    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.scale,
      title: 'Success',
      desc: 'Todo ini sudah selesai ditambahkan!',
      btnOkText: "OK",
      btnOkColor: Colors.deepOrangeAccent,
      padding: const EdgeInsets.all(20), // custom padding
      dialogBackgroundColor: Colors.orange.shade50, // custom background
      btnOkOnPress: () {},
    ).show();

    _titleController.clear();
    fetchTodos();
  }

  Future<void> deleteTodo(int id) async {
    await http.delete(Uri.parse("${widget.baseUrl}/todo/$id"));
    fetchTodos();

    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: 'Delete Success',
      desc: 'Todo berhasil dihapus!',
      btnOkOnPress: () {},
      btnOkColor: Colors.red,
      dialogBackgroundColor: Colors.red.shade50,
    ).show();

    // CoolAlert.show(
    //   context: context,
    //   type: CoolAlertType.success,
    //   text: "Todo berhasil dihapus!",
    // );
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Tambah Todo", style: TextStyle(color: Colors.deepOrangeAccent)),
        content: TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: "Tulis nama todo...",
            filled: true,
            fillColor: Colors.deepOrangeAccent[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.deepOrangeAccent),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.deepOrangeAccent, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _titleController.clear();
            },
            child: Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              addTodo();
              Navigator.pop(context);
            },
            child: Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepOrangeAccent[50],
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        title: Text("Todo List", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrangeAccent,
        onPressed: showAddDialog,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: todos.isEmpty
          ? Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final item = todos[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: item['done'] == 1
                          ? Colors.deepOrangeAccent
                          : Colors.deepOrange.shade200,
                      child: Icon(
                        item['done'] == 1 ? Icons.check : Icons.access_time,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      item['title'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: item['done'] == 1
                            ? TextDecoration.lineThrough
                            : null,
                        color:
                            item['done'] == 1 ? Colors.deepOrange.shade200 : Colors.black,
                      ),
                    ),
                    subtitle: Text(
                      item['done'] == 1 ? "Sudah selesai" : "Belum selesai",
                      style: TextStyle(
                        color: item['done'] == 1
                            ? Colors.deepOrange.shade200
                            : Colors.deepOrangeAccent,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.deepOrangeAccent),
                          onPressed: () async {
                            final result = 
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdatePage(
                                  baseUrl: widget.baseUrl,
                                  todo: item,
                                ),
                              ),
                            );
                            fetchTodos();

                            if (result != null && result == true) {
                              // kalau ditandai selesai
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.success,
                                animType: AnimType.scale,
                                title: 'Success',
                                desc: 'Todo ini sudah selesai dikerjakan!',
                                btnOkText: "OK",
                                btnOkColor: Colors.deepOrangeAccent,
                                padding: const EdgeInsets.all(20), // custom padding
                                dialogBackgroundColor: Colors.orange.shade50, // custom background
                                btnOkOnPress: () {},
                              ).show();
                            } else if (result != null && result == false) {
                              // kalau ditandai belum selesai
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.info,
                                animType: AnimType.bottomSlide,
                                title: 'Info',
                                desc: 'Todo ditandai belum selesai!',
                                btnOkText: "Oke",
                                btnOkColor: Colors.orange,
                                dialogBackgroundColor: Colors.orange.shade50,
                                btnOkOnPress: () {},
                              ).show();
                            }
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteTodo(item['id_todo']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
