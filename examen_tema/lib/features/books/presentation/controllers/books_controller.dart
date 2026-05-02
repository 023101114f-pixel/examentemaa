// lib/features/books/presentation/controllers/books_controller.dart
//
// ══════════════════════════════════════════════════════
//  ⚠️  IMPLEMENTACIÓN PARCIAL — COMPLETADO
// ══════════════════════════════════════════════════════
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repositories/book_repository.dart';
import '../../../../core/di/injection_container.dart';

final selectedGenreProvider = StateProvider<String?>((ref) => null);

// ── Provider: lista filtrada por género ───────────────
// TODO J COMPLETADO : Implementar filteredBooksProvider
//   - Observar booksStreamProvider y selectedGenreProvider
//   - Si genre == null → retornar todos
//   - Si genre != null → filtrar donde book.genre == genre
//   - Propagar loading/error sin modificar
final filteredBooksProvider = Provider<AsyncValue<List<BookEntity>>>((ref) {
  final booksAsync = ref.watch(booksStreamProvider);
  final genre = ref.watch(selectedGenreProvider);
  if (genre == null) return booksAsync;
  return booksAsync.whenData(
    (books) => books.where((b) => b.genre == genre).toList(),
  );
});

final booksStreamProvider = StreamProvider<List<BookEntity>>((ref) {
  return sl<BookRepository>().watchAllBooks();
});

final availableBooksProvider = StreamProvider<List<BookEntity>>((ref) {
  return sl<BookRepository>().watchAvailableBooks();
});

// ── Provider: conteo de libros disponibles ────────────
// TODO K : Implementar availableCountProvider (Provider<int>)
//   Derivado de availableBooksProvider.
//   Usa ref.watch(...).valueOrNull?.length ?? 0

final availableCountProvider = Provider<int>((ref) {
  return ref.watch(availableBooksProvider).valueOrNull?.length ?? 0;
});

class BooksController extends AsyncNotifier<List<BookEntity>> {
  @override
  Future<List<BookEntity>> build() async {
    return await sl<BookRepository>().watchAllBooks().first;
  }

  // TODO L COMPLETADO: Llamar sl<BookRepository>().addBook(...)
  //         Si es Right → actualizar state con AsyncValue.data(nueva lista)
  //         Si es Left  → lanzar Exception(failure.message)
  Future<void> addBook({
    required String title,
    required String author,
    String? isbn,
    required int year,
    required String genre,
  }) async {
    final result = await sl<BookRepository>().addBook(
      title: title,
      author: author,
      isbn: isbn,
      year: year,
      genre: genre,
    );
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        state = AsyncValue.data(
          await sl<BookRepository>().watchAllBooks().first,
        );
      },
    );
  }

  // TODO M COMPLETADO: Llamar sl<BookRepository>().deleteBook(id)
  //         Manejar Right/Left igual que addBook
  Future<void> deleteBook(int id) async {
    final result = await sl<BookRepository>().deleteBook(id);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        state = AsyncValue.data(
          await sl<BookRepository>().watchAllBooks().first,
        );
      },
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return await sl<BookRepository>().watchAllBooks().first;
    });
  }
}

final booksControllerProvider =
    AsyncNotifierProvider<BooksController, List<BookEntity>>(
        BooksController.new);

final loansStreamProvider = StreamProvider<List<LoanEntity>>((ref) {
  return sl<LoanRepository>().watchAllLoans();
});

class LoansController extends AsyncNotifier<List<LoanEntity>> {
  @override
  Future<List<LoanEntity>> build() async {
    return await sl<LoanRepository>().watchAllLoans().first;
  }

  // TODO N COMPLETADO : Implementar createLoan(int bookId, String borrower, DateTime? dueDate)
  //         Llamar sl<LoanRepository>().createLoan(...)
  //         Manejar Right/Left
  Future<void> createLoan(
      int bookId, String borrower, DateTime? dueDate) async {
    final result = await sl<LoanRepository>().createLoan(
      bookId: bookId,
      borrower: borrower,
      dueDate: dueDate,
    );
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        state = AsyncValue.data(
          await sl<LoanRepository>().watchAllLoans().first,
        );
      },
    );
  }

  // TODO O COMMPLETADO : Implementar returnBook(int loanId, int bookId)
  //         Llamar sl<LoanRepository>().returnBook(loanId, bookId)
  Future<void> returnBook(int loanId, int bookId) async {
    final result = await sl<LoanRepository>().returnBook(loanId, bookId);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) async {
        state = AsyncValue.data(
          await sl<LoanRepository>().watchAllLoans().first,
        );
      },
    );
  }
}

final loansControllerProvider =
    AsyncNotifierProvider<LoansController, List<LoanEntity>>(
        LoansController.new);
