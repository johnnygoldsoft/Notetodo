import 'package:NoteToDo/Screens/creditScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../features/notes/presentation/screens/note_editor_screen.dart';
import '../features/notes/presentation/screens/notes_screen.dart';
import '../features/todos/presentation/screens/todo_editor_screen.dart';
import '../features/todos/presentation/screens/todos_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    initialization();
  }

  Future<void> initialization() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    FlutterNativeSplash.remove();
  }

  int _currentIndex = 0;

  final List<Widget> _pages = [
    const NotesScreen(),
    const TodosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note ToDo'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Creditscreen(),
                  ),
                );
              },
              child: Image.asset(
                'assets/images/icone.png',
                width: 30,
                height: 30,
              ),
            ),
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        elevation: 1,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFEFEFEF),
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.note_alt_outlined),
            label: 'Prise de Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle_outline),
            label: 'Tâche Liste',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: _currentIndex == 0 ? 'Nouvelle note' : 'Nouvelle tâche',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => _currentIndex == 0
                  ? const NoteEditorScreen()
                  : const TodoEditorScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
