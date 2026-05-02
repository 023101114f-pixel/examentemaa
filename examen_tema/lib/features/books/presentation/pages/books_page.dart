// lib/features/books/presentation/pages/books_page.dart
//
// ✅ Scaffold de la UI — estructura completa provista.
// El estudiante debe conectar los providers correctamente.
//
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/books_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/genre_filter.dart';
import '../widgets/add_book_dialog.dart';

class BooksPage extends ConsumerWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO Q: Cambiar a filteredBooksProvider para que el filtro funcione
    final booksAsync = ref.watch(filteredBooksProvider);
    // TODO R: Obtener availableCountProvider para el subtítulo

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EF),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('BiblioTrack 📚',
                style: TextStyle(fontWeight: FontWeight.bold)),
            // TODO R: Mostrar "N disponibles" usando availableCountProvider
            Text('Mi biblioteca personal', style: TextStyle(fontSize: 12)),
          ],
        ),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Préstamos activos',
            onPressed: () => context.push('/loans'),
          ),
        ],
      ),
      body: Column(
        children: [
          const GenreFilter(), // ✅ provisto completo
          Expanded(
            child: booksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 8),
                    Text('Error: $e'),
                    TextButton(
                      onPressed: () =>
                          ref.read(booksControllerProvider.notifier).refresh(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
              data: (books) {
                if (books.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                            'No hay libros aún.\nAgrega el primero con el botón +',
                            textAlign: TextAlign.center),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: books.length,
                  itemBuilder: (ctx, i) => BookCard(book: books[i]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddBookDialog(),
        ),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar libro'),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// lib/features/books/presentation/pages/loans_page.dart
// ─────────────────────────────────────────────────────
class LoansPage extends ConsumerWidget {
  const LoansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loansAsync = ref.watch(loansStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EF),
      appBar: AppBar(
        title: const Text('Préstamos Activos'),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
      ),
      body: loansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (loans) {
          final active = loans.where((l) => l.status == 'active').toList();
          if (active.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 64, color: Colors.green),
                  SizedBox(height: 12),
                  Text('No hay préstamos activos 🎉'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: active.length,
            itemBuilder: (ctx, i) {
              final loan = active[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        loan.isOverdue ? Colors.red : const Color(0xFF2C4A7C),
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(loan.borrower,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Libro #${loan.bookId} · ${loan.isOverdue ? "⚠️ VENCIDO" : "En plazo"}',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      ref
                          .read(loansControllerProvider.notifier)
                          .returnBook(loan.id, loan.bookId);
                    },
                    child: const Text('Devolver'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => const AddLoanDialog(),
        ),
        backgroundColor: const Color(0xFF2C4A7C),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo préstamo'),
      ),
    );
  }
}

class AddLoanDialog extends ConsumerStatefulWidget {
  const AddLoanDialog({super.key});

  @override
  ConsumerState<AddLoanDialog> createState() => _AddLoanDialogState();
}

class _AddLoanDialogState extends ConsumerState<AddLoanDialog> {
  final _borrowerCtrl = TextEditingController();
  final _bookIdCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _borrowerCtrl.dispose();
    _bookIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar préstamo'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _bookIdCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'ID del libro *'),
            ),
            TextField(
              controller: _borrowerCtrl,
              decoration:
                  const InputDecoration(labelText: 'Nombre del prestatario *'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _loading
              ? null
              : () async {
                  final bookId = int.tryParse(_bookIdCtrl.text.trim());
                  if (bookId == null || _borrowerCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Completa todos los campos'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  setState(() => _loading = true);
                  try {
                    await ref.read(loansControllerProvider.notifier).createLoan(
                          bookId,
                          _borrowerCtrl.text.trim(),
                          null,
                        );
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.red),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _loading = false);
                  }
                },
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Registrar'),
        ),
      ],
    );
  }
}
