// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import 'category_management_screen.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Transaction {
  final String id;
  final String categoryId;
  final String title;
  final String category;
  final int amount;
  final bool isIncome;
  final DateTime date;
  final String? note;

  const _Transaction({
    this.id = '',
    this.categoryId = '',
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.note,
  });
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _loadTransactions() async {
    try {
      setState(() {
        _transactionsLoading = true;
        _transactionsError = null;
      });

      final data = await _transactionService.getTransactions();

      if (!mounted) return;

      setState(() {
        _transactions
          ..clear()
          ..addAll(
            data.map(
              (TransactionModel item) => _Transaction(
                id: item.id,
                categoryId: item.categoryId,
                title: item.title,
                category: item.categoryName,
                amount: item.amount.round(),
                isIncome: item.categoryType == 'INCOME',
                date: item.date,
                note: item.note,
              ),
            ),
          );

        _transactions.sort((a, b) => b.date.compareTo(a.date));

        _transactionsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _transactionsLoading = false;
        _transactionsError = error.toString();
      });

      debugPrint('GAGAL MEMUAT TRANSAKSI: $error');
    }
  }

  static const Color primary = Color(0xFF087F73);
  static const Color darkGreen = Color(0xFF075B53);
  static const Color background = Color(0xFFF2F7F6);
  static const Color textDark = Color(0xFF263238);
  static const Color textMuted = Color(0xFF82918F);

  List<CategoryModel> _categories = [];
  bool _categoriesLoading = true;

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryService.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _categoriesLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _categoriesLoading = false;
      });

      debugPrint('GAGAL MEMUAT KATEGORI: $error');
    }
  }

  final CategoryService _categoryService = CategoryService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadCategories();
    _loadTransactions();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _authService.getProfile();

      if (!mounted) return;

      setState(() {
        _profileName = profile['fullName'] ?? 'Pengguna';
        _profileUsername = profile['username'] ?? '';
        _profileLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _profileName = 'Gagal memuat profil';
        _profileUsername = '';
        _profileLoading = false;
      });

      debugPrint('Gagal mengambil profil: $error');
    }
  }

  int _selectedIndex = 0;
  String _transactionFilter = 'Semua';
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _statisticsPeriod = 'Mingguan';
  DateTime? _historyStartDate;
  DateTime? _historyEndDate;
  final AuthService _authService = AuthService();

  String _profileName = 'Memuat profil...';
  String _profileUsername = '';
  bool _profileLoading = true;

  final List<_Transaction> _transactions = [];

  final TransactionService _transactionService = TransactionService();

  bool _transactionsLoading = true;
  String? _transactionsError;
  int get _totalIncome {
    return _transactions
        .where((item) => item.isIncome)
        .fold(0, (sum, item) => sum + item.amount);
  }

  int get _totalExpense {
    return _transactions
        .where((item) => !item.isIncome)
        .fold(0, (sum, item) => sum + item.amount);
  }

  int get _balance => _totalIncome - _totalExpense;

  String _rupiah(int value) {
    final formatted = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp$formatted';
  }

  Future<void> _showAddTransaction({_Transaction? transaction}) async {
    final isEditing = transaction != null;

    final titleController = TextEditingController(
      text: transaction?.title ?? '',
    );
    final amountController = TextEditingController(
      text: transaction?.amount.toString() ?? '',
    );
    final noteController = TextEditingController(text: transaction?.note ?? '');

    bool isIncome = transaction?.isIncome ?? false;
    String category = transaction?.category ?? (isIncome ? 'Gaji' : 'Makanan');

    final result = await showModalBottomSheet<_Transaction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final categories = _categories
                .where((item) => item.type == (isIncome ? 'INCOME' : 'EXPENSE'))
                .toList();

            final categoryNames = categories.map((item) => item.name).toList();

            if (categoryNames.isNotEmpty && !categoryNames.contains(category)) {
              category = categoryNames.first;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        isEditing ? 'Edit Transaksi' : 'Tambah Transaksi',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 18),

                      Row(
                        children: [
                          Expanded(
                            child: _typeButton(
                              label: 'Pengeluaran',
                              selected: !isIncome,
                              color: Colors.redAccent,
                              onTap: () {
                                setSheetState(() {
                                  isIncome = false;

                                  final available = _categories
                                      .where((item) => item.type == 'EXPENSE')
                                      .toList();

                                  category = available.isNotEmpty
                                      ? available.first.name
                                      : '';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _typeButton(
                              label: 'Pemasukan',
                              selected: isIncome,
                              color: primary,
                              onTap: () {
                                setSheetState(() {
                                  isIncome = true;

                                  final available = _categories
                                      .where((item) => item.type == 'INCOME')
                                      .toList();

                                  category = available.isNotEmpty
                                      ? available.first.name
                                      : '';
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      TextField(
                        controller: titleController,
                        decoration: _decoration(
                          'Nama transaksi',
                          Icons.edit_outlined,
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: _decoration(
                          'Nominal (contoh: 50000)',
                          Icons.payments_outlined,
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextField(
                        controller: noteController,
                        minLines: 2,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _decoration(
                          'Catatan (opsional)',
                          Icons.notes_outlined,
                        ),
                      ),

                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        initialValue:
                            categories.any((item) => item.name == category)
                            ? category
                            : null,
                        decoration: _decoration(
                          'Kategori',
                          Icons.category_outlined,
                        ),
                        hint: Text(
                          _categoriesLoading
                              ? 'Memuat kategori...'
                              : categories.isEmpty
                              ? 'Belum ada kategori'
                              : 'Pilih kategori',
                        ),
                        items: categories.map((item) {
                          return DropdownMenuItem<String>(
                            value: item.name,
                            child: Text(item.name),
                          );
                        }).toList(),
                        onChanged: categories.isEmpty
                            ? null
                            : (value) {
                                if (value != null) {
                                  setSheetState(() => category = value);
                                }
                              },
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            final title = titleController.text.trim();
                            final amount = int.tryParse(
                              amountController.text.trim(),
                            );

                            if (title.isEmpty ||
                                amount == null ||
                                amount <= 0 ||
                                category.isEmpty ||
                                categories.isEmpty) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Isi nama dan nominal transaksi dengan benar',
                                  ),
                                ),
                              );
                              return;
                            }

                            final selectedCategory = categories.firstWhere(
                              (item) => item.name == category,
                            );

                            Navigator.pop(
                              sheetContext,
                              _Transaction(
                                id: transaction?.id ?? '',
                                categoryId: selectedCategory.id,
                                title: title,
                                category: selectedCategory.name,
                                amount: amount,
                                isIncome: isIncome,
                                date: transaction?.date ?? DateTime.now(),
                                note: noteController.text.trim().isEmpty
                                    ? null
                                    : noteController.text.trim(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text(
                            isEditing ? 'SIMPAN PERUBAHAN' : 'SIMPAN TRANSAKSI',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    amountController.dispose();
    noteController.dispose();

    if (result != null && mounted) {
      try {
        if (isEditing) {
          await _transactionService.updateTransaction(
            id: transaction.id,
            categoryId: result.categoryId,
            title: result.title,
            amount: result.amount.toDouble(),
            date: result.date,
            note: result.note ?? '',
          );
        } else {
          await _transactionService.createTransaction(
            categoryId: result.categoryId,
            title: result.title,
            amount: result.amount.toDouble(),
            date: result.date,
            note: result.note,
          );
        }

        await _loadTransactions();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Transaksi berhasil diperbarui'
                  : 'Transaksi berhasil ditambahkan',
            ),
            backgroundColor: primary,
          ),
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan transaksi: $error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmation(_Transaction item) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus transaksi?',
            style: TextStyle(fontWeight: FontWeight.w800, color: textDark),
          ),
          content: Text(
            'Transaksi "${item.title}" akan dihapus secara permanen dari daftar.',
            style: const TextStyle(color: textMuted, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal', style: TextStyle(color: textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && mounted) {
      try {
        await _transactionService.deleteTransaction(item.id);
        await _loadTransactions();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil dihapus'),
            backgroundColor: Colors.redAccent,
          ),
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus transaksi: $error'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _typeButton({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : background,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: selected ? color : Colors.transparent),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? color : textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primary, darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 19,
              ),
              const SizedBox(width: 8),
              const Text(
                'Total Saldo',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              Icon(
                Icons.more_horiz,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            _rupiah(_balance),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.trending_up, color: Colors.white, size: 17),
                SizedBox(width: 7),
                Text(
                  'Ringkasan keuanganmu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int amount,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 19),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 13),
            Text(title, style: const TextStyle(fontSize: 12, color: textMuted)),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _rupiah(amount),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 23),
              ),
              const SizedBox(height: 9),
              Text(
                label,
                style: const TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    if (DateUtils.isSameDay(date, now)) return 'Hari ini';
    if (DateUtils.isSameDay(date, yesterday)) return 'Kemarin';

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildTransactionItem(_Transaction item) {
    final color = item.isIncome ? primary : Colors.redAccent;
    final icon = item.isIncome
        ? Icons.south_west_rounded
        : _categoryIcon(item.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item.category} • ${_dateLabel(item.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: textMuted),
                ),
                if (item.note != null && item.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notes_outlined,
                        size: 13,
                        color: textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.note!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 112,
            child: Text(
              '${item.isIncome ? '+' : '-'}${_rupiah(item.amount)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),

          SizedBox(
            width: 34,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert, color: textMuted, size: 21),
              onSelected: (value) {
                if (value == 'edit') {
                  _showAddTransaction(transaction: item);
                } else if (value == 'delete') {
                  _showDeleteConfirmation(item);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 19, color: primary),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: Colors.redAccent,
                      ),
                      SizedBox(width: 10),
                      Text('Hapus', style: TextStyle(color: Colors.redAccent)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Makanan':
        return Icons.restaurant_outlined;
      case 'Transportasi':
        return Icons.directions_car_outlined;
      case 'Belanja':
        return Icons.shopping_bag_outlined;
      case 'Tagihan':
        return Icons.receipt_long_outlined;
      case 'Hiburan':
        return Icons.movie_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  Widget _buildDashboard() {
    final recentTransactions = _transactions.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Selamat Datang 👋',
                    style: TextStyle(color: textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'NyatetYukzs',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: primary,
                size: 25,
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        _buildBalanceCard(),

        const SizedBox(height: 20),

        Row(
          children: [
            _buildSummaryCard(
              title: 'Pemasukan',
              amount: _totalIncome,
              icon: Icons.trending_up_rounded,
              color: primary,
            ),
            const SizedBox(width: 13),
            _buildSummaryCard(
              title: 'Pengeluaran',
              amount: _totalExpense,
              icon: Icons.trending_down_rounded,
              color: Colors.redAccent,
            ),
          ],
        ),

        const SizedBox(height: 26),

        const Text(
          'Aksi Cepat',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),

        const SizedBox(height: 13),

        Row(
          children: [
            _buildQuickAction(
              icon: Icons.add_circle_outline,
              label: 'Tambah Transaksi',
              color: primary,
              onTap: _showAddTransaction,
            ),
            const SizedBox(width: 12),
            _buildQuickAction(
              icon: Icons.receipt_long_outlined,
              label: 'Riwayat',
              color: Colors.orange,
              onTap: () => setState(() => _selectedIndex = 1),
            ),
          ],
        ),

        const SizedBox(height: 26),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transaksi Terbaru',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _selectedIndex = 1),
              child: const Text(
                'Lihat semua',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        if (_transactionsLoading)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_transactionsError != null)
          Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Text(
                  'Gagal memuat transaksi.',
                  style: TextStyle(color: textMuted),
                ),
                TextButton(
                  onPressed: _loadTransactions,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          )
        else if (recentTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Text(
              'Belum ada transaksi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted),
            ),
          )
        else
          ...recentTransactions.map(_buildTransactionItem),
      ],
    );
  }

  Widget _buildTransactionHistory() {
    final categories = <String>{
      'Semua',
      ..._transactions.map((item) => item.category),
    }.toList()..sort();

    final filtered = _transactions.where((item) {
      final matchesType =
          _transactionFilter == 'Semua' ||
          (_transactionFilter == 'Pemasukan' && item.isIncome) ||
          (_transactionFilter == 'Pengeluaran' && !item.isIncome);

      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;

      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query) ||
          (item.note?.toLowerCase().contains(query) ?? false);
      final transactionDate = _dateOnly(item.date);
      final matchesStartDate = _historyStartDate == null ||
          !transactionDate.isBefore(_dateOnly(_historyStartDate!));
      final matchesEndDate = _historyEndDate == null ||
          !transactionDate.isAfter(_dateOnly(_historyEndDate!));

      return matchesType && matchesCategory && matchesSearch &&
          matchesStartDate && matchesEndDate;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    final income = filtered
        .where((item) => item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);

    final expense = filtered
        .where((item) => !item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);

    final grouped = <String, List<_Transaction>>{};
    for (final item in filtered) {
      final label = _dateLabel(item.date);
      grouped.putIfAbsent(label, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      children: [
        const Text(
          'Riwayat Transaksi',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Pantau semua uang masuk dan keluar.',
          style: TextStyle(fontSize: 12, color: textMuted),
        ),
        const SizedBox(height: 20),

        // Ringkasan mengikuti hasil filter yang sedang aktif.
        Row(
          children: [
            Expanded(
              child: _historySummary(
                'Pemasukan',
                income,
                primary,
                Icons.south_west_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _historySummary(
                'Pengeluaran',
                expense,
                Colors.redAccent,
                Icons.north_east_rounded,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        TextField(
          onChanged: (value) {
            setState(() => _searchQuery = value.trim());
          },
          decoration: InputDecoration(
            hintText: 'Cari nama transaksi...',
            prefixIcon: const Icon(Icons.search, color: primary),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Filter jenis transaksi.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['Semua', 'Pemasukan', 'Pengeluaran'].map((filter) {
              final selected = _transactionFilter == filter;
              final color = filter == 'Pengeluaran'
                  ? Colors.redAccent
                  : primary;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: color.withValues(alpha: 0.13),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? color : textMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: selected ? color : Colors.transparent,
                  ),
                  onSelected: (_) {
                    setState(() => _transactionFilter = filter);
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        // Filter kategori.
        DropdownButtonFormField<String>(
          initialValue: categories.contains(_selectedCategory)
              ? _selectedCategory
              : 'Semua',
          decoration: InputDecoration(
            labelText: 'Filter kategori',
            prefixIcon: const Icon(Icons.category_outlined, color: primary),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
          items: categories.map((category) {
            return DropdownMenuItem(value: category, child: Text(category));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedCategory = value);
            }
          },
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(now.year + 5),
                    initialDateRange: _historyStartDate != null && _historyEndDate != null
                        ? DateTimeRange(start: _historyStartDate!, end: _historyEndDate!)
                        : null,
                    helpText: 'Pilih rentang tanggal transaksi',
                    cancelText: 'Batal',
                    confirmText: 'Terapkan',
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _historyStartDate = picked.start;
                      _historyEndDate = picked.end;
                    });
                  }
                },
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  _historyStartDate == null
                      ? 'Filter tanggal'
                      : '${_historyStartDate!.day}/${_historyStartDate!.month}/${_historyStartDate!.year} - ${_historyEndDate!.day}/${_historyEndDate!.month}/${_historyEndDate!.year}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (_historyStartDate != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Hapus filter tanggal',
                onPressed: () => setState(() {
                  _historyStartDate = null;
                  _historyEndDate = null;
                }),
                icon: const Icon(Icons.close),
              ),
            ],
          ],
        ),

        const SizedBox(height: 22),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daftar Transaksi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            Text(
              '${filtered.length} transaksi',
              style: const TextStyle(fontSize: 11, color: textMuted),
            ),
          ],
        ),

        const SizedBox(height: 13),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 35),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(Icons.search_off_rounded, size: 42, color: textMuted),
                SizedBox(height: 12),
                Text(
                  'Transaksi tidak ditemukan',
                  style: TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Coba ubah kata kunci atau filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textMuted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...grouped.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  child: Text(
                    entry.key,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                ),
                ...entry.value.map(_buildTransactionItem),
              ],
            );
          }),
      ],
    );
  }

  Widget _historySummary(String title, int amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 17),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: textMuted),
              ),
            ],
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _rupiah(amount),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  List<_ChartEntry> _statisticsEntries() {
    final now = DateTime.now();
    if (_statisticsPeriod == 'Mingguan') {
      return List.generate(7, (index) {
        final day = _dateOnly(now).subtract(Duration(days: 6 - index));
        final dayTransactions = _transactions.where(
          (item) => DateUtils.isSameDay(item.date, day),
        );
        final income = dayTransactions
            .where((item) => item.isIncome)
            .fold<int>(0, (sum, item) => sum + item.amount);
        final expense = dayTransactions
            .where((item) => !item.isIncome)
            .fold<int>(0, (sum, item) => sum + item.amount);
        const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        return _ChartEntry(
          label: weekdays[day.weekday - 1],
          income: income,
          expense: expense,
        );
      });
    }

    return List.generate(5, (index) {
      final monthStart = DateTime(now.year, now.month, 1);
      final start = monthStart.add(Duration(days: index * 7));
      final end = start.add(const Duration(days: 7));
      final monthEnd = DateTime(now.year, now.month + 1, 1);
      final periodTransactions = _transactions.where((item) {
        return !item.date.isBefore(start) &&
            item.date.isBefore(end.isAfter(monthEnd) ? monthEnd : end) &&
            item.date.month == now.month &&
            item.date.year == now.year;
      });
      final income = periodTransactions
          .where((item) => item.isIncome)
          .fold<int>(0, (sum, item) => sum + item.amount);
      final expense = periodTransactions
          .where((item) => !item.isIncome)
          .fold<int>(0, (sum, item) => sum + item.amount);
      return _ChartEntry(
        label: 'M${index + 1}',
        income: income,
        expense: expense,
      );
    });
  }

  List<_Transaction> _statisticsTransactions() {
    final now = DateTime.now();
    if (_statisticsPeriod == 'Mingguan') {
      final start = _dateOnly(now).subtract(const Duration(days: 6));
      return _transactions.where((item) {
        final date = _dateOnly(item.date);
        return !date.isBefore(start) && !date.isAfter(_dateOnly(now));
      }).toList();
    }
    return _transactions.where((item) {
      return item.date.month == now.month && item.date.year == now.year;
    }).toList();
  }

  Widget _statisticsSummaryCard(
    String title,
    int amount,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 11, color: textMuted)),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _rupiah(amount),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    final transactions = _statisticsTransactions();
    final income = transactions
        .where((item) => item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);
    final expense = transactions
        .where((item) => !item.isIncome)
        .fold<int>(0, (sum, item) => sum + item.amount);
    final entries = _statisticsEntries();

    final categoryTotals = <String, int>{};
    for (final item in transactions.where((item) => !item.isIncome)) {
      categoryTotals[item.category] =
          (categoryTotals[item.category] ?? 0) + item.amount;
    }
    final categories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCategory = categories.isEmpty ? 0 : categories.first.value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 35),
      children: [
        const Text(
          'Statistik Keuangan',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Pantau pola pemasukan dan pengeluaranmu.',
          style: TextStyle(fontSize: 12, color: textMuted),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: ['Mingguan', 'Bulanan'].map((period) {
              final selected = _statisticsPeriod == period;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _statisticsPeriod = period),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      period,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected ? Colors.white : textMuted,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _statisticsSummaryCard(
              'Pemasukan',
              income,
              primary,
              Icons.trending_up_rounded,
            ),
            const SizedBox(width: 10),
            _statisticsSummaryCard(
              'Pengeluaran',
              expense,
              Colors.redAccent,
              Icons.trending_down_rounded,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, color: primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Selisih periode',
                  style: TextStyle(color: textMuted, fontSize: 12),
                ),
              ),
              Text(
                _rupiah(income - expense),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: income - expense >= 0 ? primary : Colors.redAccent,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        const Text(
          'Pemasukan vs Pengeluaran',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(15, 17, 15, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  _chartLegend(primary, 'Pemasukan'),
                  const SizedBox(width: 18),
                  _chartLegend(Colors.redAccent, 'Pengeluaran'),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 155,
                width: double.infinity,
                child: CustomPaint(
                  painter: _StatisticsChartPainter(entries: entries),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: entries.map((entry) {
                  return Expanded(
                    child: Text(
                      entry.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Pengeluaran per Kategori',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: categories.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Belum ada data pengeluaran pada periode ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textMuted, fontSize: 12),
                  ),
                )
              : Column(
                  children: categories.map((entry) {
                    final ratio = maxCategory == 0
                        ? 0.0
                        : entry.value / maxCategory;
                    final totalRatio = expense == 0 ? 0 : entry.value / expense;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 17),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                  ),
                                ),
                              ),
                              Text(
                                _rupiah(entry.value),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: textDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: background,
                              valueColor: const AlwaysStoppedAnimation(primary),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${(totalRatio * 100).toStringAsFixed(1)}% dari pengeluaran',
                            style: const TextStyle(
                              fontSize: 10,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _chartLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 10, color: textMuted)),
      ],
    );
  }

  Future<void> _showLogoutDialog() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Keluar dari akun?',
            style: TextStyle(fontWeight: FontWeight.w800, color: textDark),
          ),
          content: const Text(
            'Lu akan kembali ke halaman login. Pastikan pekerjaan lu sudah aman.',
            style: TextStyle(color: textMuted, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal', style: TextStyle(color: textMuted)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: const Text('Ya, keluar'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && mounted) {
      try {
        await _authService.logout();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal keluar dari akun: $error'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Widget _profileMenuTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color iconColor = primary,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(color: textMuted, fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
              trailing ??
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: textMuted,
                    size: 21,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: primary,
                size: 35,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'NyatetYukzs',
              style: TextStyle(
                color: textDark,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Aplikasi pencatatan pemasukan dan pengeluaran pribadi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            const Text(
              'Versi 1.0.0',
              style: TextStyle(
                color: primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup', style: TextStyle(color: primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfileDialog() async {
    final nameController = TextEditingController(text: _profileName);
    final usernameController = TextEditingController(text: _profileUsername);
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isSaving = false;
    bool obscurePassword = true;
    bool obscureConfirmation = true;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Informasi akun'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama lengkap', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password baru (opsional)',
                    helperText: 'Kosongkan jika tidak ingin mengganti password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off), onPressed: () => setDialogState(() => obscurePassword = !obscurePassword)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: obscureConfirmation,
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi password baru',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(icon: Icon(obscureConfirmation ? Icons.visibility : Icons.visibility_off), onPressed: () => setDialogState(() => obscureConfirmation = !obscureConfirmation)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: isSaving ? null : () => Navigator.pop(dialogContext), child: const Text('Batal')),
            ElevatedButton(
              onPressed: isSaving ? null : () async {
                final fullName = nameController.text.trim();
                final username = usernameController.text.trim();
                final password = passwordController.text;
                if (fullName.isEmpty || username.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(content: Text('Nama lengkap dan username wajib diisi')));
                  return;
                }
                if (password.isNotEmpty && password.length < 8) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(content: Text('Password minimal 8 karakter')));
                  return;
                }
                if (password != confirmPasswordController.text) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(content: Text('Konfirmasi password tidak sama')));
                  return;
                }
                setDialogState(() => isSaving = true);
                try {
                  final profile = await _authService.updateProfile(fullName: fullName, username: username, password: password.isEmpty ? null : password);
                  if (!mounted) return;
                  setState(() {
                    _profileName = profile['fullName']?.toString() ?? fullName;
                    _profileUsername = profile['username']?.toString() ?? username;
                  });
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('Informasi akun berhasil diperbarui'), backgroundColor: primary));
                } catch (error) {
                  setDialogState(() => isSaving = false);
                  ScaffoldMessenger.of(dialogContext).showSnackBar(SnackBar(content: Text('Gagal memperbarui akun: $error')));
                }
              },
              child: isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }

  Widget _buildProfile() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 35),
      children: [
        const Text(
          'Profil & Pengaturan',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: textDark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Kelola informasi dan preferensi aplikasi.',
          style: TextStyle(fontSize: 12, color: textMuted),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, darkGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _profileLoading
                          ? 'Mengambil data dari server...'
                          : '@$_profileUsername',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified_user_outlined, color: Colors.white70),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'AKUN',
          style: TextStyle(
            color: textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        _profileMenuTile(
          icon: Icons.person_outline_rounded,
          title: 'Informasi akun',
          subtitle: 'Ubah nama lengkap, username, dan password',
          onTap: _showEditProfileDialog,
        ),
        const SizedBox(height: 9),

        _profileMenuTile(
          icon: Icons.notifications_none_rounded,
          title: 'Notifikasi',
          subtitle: 'Fitur notifikasi belum tersedia',
          trailing: const Icon(Icons.info_outline_rounded, color: textMuted),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Fitur notifikasi akan tersedia pada pembaruan berikutnya.',
                ),
              ),
            );
          },
        ),
          onTap: () {
            setState(() => _notificationsEnabled = !_notificationsEnabled);
          },
        ),
        const SizedBox(height: 9),

        // TAMBAHKAN MENU INI
        _profileMenuTile(
          icon: Icons.category_outlined,
          title: 'Manajemen Kategori',
          subtitle: 'Tambah dan kelola kategori transaksi',
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CategoryManagementScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        const Text(
          'LAINNYA',
          style: TextStyle(
            color: textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 10),
        _profileMenuTile(
          icon: Icons.info_outline_rounded,
          title: 'Tentang aplikasi',
          subtitle: 'Informasi NyatetYukzs',
          onTap: _showAboutDialog,
        ),
        const SizedBox(height: 9),
        _profileMenuTile(
          icon: Icons.help_outline_rounded,
          title: 'Bantuan',
          subtitle: 'Panduan penggunaan aplikasi',
          onTap: () {
            showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Bantuan'),
                content: const Text(
                  'Gunakan Beranda untuk melihat ringkasan keuangan, '
                  'Transaksi untuk memeriksa catatan, dan Statistik untuk '
                  'melihat rangkuman pemasukan serta pengeluaran.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _showLogoutDialog,
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            label: const Text(
              'Keluar dari akun',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.35)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'NyatetYukzs • Versi 1.0.0',
            style: TextStyle(color: textMuted, fontSize: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedPage() {
    switch (_selectedIndex) {
      case 1:
        return _buildTransactionHistory();
      case 2:
        return _buildStatistics();
      case 3:
        return _buildProfile();
      default:
        return _buildDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(child: _buildSelectedPage()),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _showAddTransaction,
              backgroundColor: primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.white,
          indicatorColor: primary.withValues(alpha: 0.1),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Transaksi',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Statistik',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartEntry {
  final String label;
  final int income;
  final int expense;

  const _ChartEntry({
    required this.label,
    required this.income,
    required this.expense,
  });
}

class _StatisticsChartPainter extends CustomPainter {
  final List<_ChartEntry> entries;

  const _StatisticsChartPainter({required this.entries});

  @override
  void paint(Canvas canvas, Size size) {
    const topPadding = 8.0;
    const bottomPadding = 5.0;
    final chartHeight = size.height - topPadding - bottomPadding;
    final maxValue = entries.fold<int>(0, (max, entry) {
      final pairMax = entry.income > entry.expense
          ? entry.income
          : entry.expense;
      return pairMax > max ? pairMax : max;
    });
    final scaleMax = maxValue == 0 ? 1.0 : maxValue.toDouble();

    final gridPaint = Paint()
      ..color = const Color(0xFFEAF0EF)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = topPadding + chartHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final incomePaint = Paint()
      ..color = const Color(0xFF087F73)
      ..style = PaintingStyle.fill;
    final expensePaint = Paint()
      ..color = Colors.redAccent
      ..style = PaintingStyle.fill;

    final groupWidth = size.width / entries.length;
    final barWidth = (groupWidth * 0.25).clamp(5.0, 15.0).toDouble();

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final centerX = groupWidth * (i + 0.5);
      final incomeHeight = chartHeight * entry.income / scaleMax;
      final expenseHeight = chartHeight * entry.expense / scaleMax;
      final incomeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth - 2,
          topPadding + chartHeight - incomeHeight,
          barWidth,
          incomeHeight,
        ),
        const Radius.circular(4),
      );
      final expenseRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX + 2,
          topPadding + chartHeight - expenseHeight,
          barWidth,
          expenseHeight,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(incomeRect, incomePaint);
      canvas.drawRRect(expenseRect, expensePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StatisticsChartPainter oldDelegate) {
    return oldDelegate.entries != entries;
  }
}
