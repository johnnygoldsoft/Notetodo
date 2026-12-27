import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notes/presentation/screens/note_editor_screen.dart';
import '../../notes/presentation/screens/notes_screen.dart';
import '../../todos/presentation/screens/todo_editor_screen.dart';
import '../../todos/presentation/screens/todos_screen.dart';
import '../../credits/presentation/credits_screen.dart';
import 'package:flutter/material.dart';

/// Onglet actif de l'écran principal (0 = Notes, 1 = Tâches).
final selectedHomeTabProvider = StateProvider<int>((ref) => 0);

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const List<String> _titles = ['Mes notes', 'Mes tâches'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(selectedHomeTabProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Crédits',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CreditsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: currentIndex,
          children: const [
            NotesScreen(),
            TodosScreen(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: currentIndex == 0 ? 'Nouvelle note' : 'Nouvelle tâche',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => currentIndex == 0
                  ? const NoteEditorScreen()
                  : const TodoEditorScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(selectedHomeTabProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Tâches',
          ),
        ],
      ),
    );
  }
}
