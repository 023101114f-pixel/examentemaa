// lib/features/books/presentation/widgets/book_card.dart
// ✅ COMPLETO
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/book_entity.dart';
import '../controllers/books_controller.dart';

class BookCard extends ConsumerWidget {
  final BookEntity book;
  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Portada simulada
            Container(
              width: 56, height: 72,
              decoration: BoxDecoration(
                color: book.available
                    ? const Color(0xFF2C4A7C)
                    : Colors.grey[400],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                book.isClassic ? Icons.auto_stories : Icons.menu_book,
                color: Colors.white, size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(book.author,
                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _chip(book.genre, const Color(0xFFE8F0FE), const Color(0xFF2C4A7C)),
                      const SizedBox(width: 6),
                      _chip(book.yearLabel, const Color(0xFFFFF3E0), Colors.orange),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: book.available ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: book.available ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    book.statusLabel,
                    style: TextStyle(
                      color: book.available ? Colors.green[700] : Colors.red[700],
                      fontSize: 12, fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Eliminar libro'),
                        content: Text('¿Eliminar "${book.title}"?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      ref.read(booksControllerProvider.notifier).deleteBook(book.id);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Text(label, style: TextStyle(color: fg, fontSize: 11)),
  );
}

// ─────────────────────────────────────────────────────
// lib/features/books/presentation/widgets/genre_filter.dart
// ✅ COMPLETO
// ─────────────────────────────────────────────────────
class GenreFilter extends ConsumerWidget {
  const GenreFilter({super.key});

  static const _genres = ['Ficción', 'No Ficción', 'Ciencia', 'Historia', 'Técnico', 'Otro'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedGenreProvider);
    return Container(
      height: 46,
      color: const Color(0xFFEBF0FA),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        children: [
          _chip('Todos', selected == null, () =>
              ref.read(selectedGenreProvider.notifier).state = null, ref),
          ..._genres.map((g) => _chip(g, selected == g,
              () => ref.read(selectedGenreProvider.notifier).state = g, ref)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2C4A7C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2C4A7C)),
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(
          color: active ? Colors.white : const Color(0xFF2C4A7C),
          fontSize: 12, fontWeight: active ? FontWeight.bold : FontWeight.normal,
        )),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// lib/features/books/presentation/widgets/add_book_dialog.dart
// ✅ COMPLETO
// ─────────────────────────────────────────────────────
class AddBookDialog extends ConsumerStatefulWidget {
  const AddBookDialog({super.key});
  @override
  ConsumerState<AddBookDialog> createState() => _AddBookDialogState();
}

class _AddBookDialogState extends ConsumerState<AddBookDialog> {
  final _titleCtrl  = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _yearCtrl   = TextEditingController();
  String _genre = 'Ficción';
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose(); _authorCtrl.dispose(); _yearCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar libro'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Título *')),
          TextField(controller: _authorCtrl, decoration: const InputDecoration(labelText: 'Autor *')),
          TextField(controller: _yearCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Año')),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _genre,
            items: ['Ficción','No Ficción','Ciencia','Historia','Técnico','Otro']
                .map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _genre = v!),
            decoration: const InputDecoration(labelText: 'Género'),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            try {
              await ref.read(booksControllerProvider.notifier).addBook(
                title:  _titleCtrl.text.trim(),
                author: _authorCtrl.text.trim(),
                year:   int.tryParse(_yearCtrl.text) ?? DateTime.now().year,
                genre:  _genre,
              );
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                );
              }
            } finally {
              if (mounted) setState(() => _loading = false);
            }
          },
          child: _loading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Agregar'),
        ),
      ],
    );
  }
}
