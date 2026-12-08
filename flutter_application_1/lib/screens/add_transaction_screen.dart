// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/category_service.dart';
import '../services/transaction_service.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  final _transactionService = TransactionService();
  final _categoryService = CategoryService();

  String _type = 'EXPENSE';
  String? _categoryId;

  DateTime _date = DateTime.now();

  List<CategoryModel> _categories = [];

  bool _loadingCategories = true;
  bool _saving = false;

  bool get _isEdit => widget.transaction != null;

  List<CategoryModel> get _availableCategories {
    return _categories.where((category) => category.type == _type).toList();
  }

  @override
  void initState() {
    super.initState();

    final transaction = widget.transaction;

    if (transaction != null) {
      _titleCtrl.text = transaction.title;
      _amountCtrl.text = transaction.amount.toString();
      _noteCtrl.text = transaction.note ?? '';
      _type = transaction.categoryType;
      _categoryId = transaction.categoryId;
      _date = transaction.date;
    }

    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryService.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;

        final available = _availableCategories;

        if (!available.any((item) => item.id == _categoryId)) {
          _categoryId = available.isNotEmpty ? available.first.id : null;
        }

        _loadingCategories = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadingCategories = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat kategori: $error')));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _changeType(String type) {
    setState(() {
      _type = type;

      final available = _availableCategories;

      _categoryId = available.isNotEmpty ? available.first.id : null;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih kategori terlebih dahulu')),
      );
      return;
    }

    final amount = double.tryParse(
      _amountCtrl.text.trim().replaceAll(',', '.'),
    );

    if (amount == null || amount <= 0) return;

    setState(() {
      _saving = true;
    });

    try {
      if (_isEdit) {
        await _transactionService.updateTransaction(
          id: widget.transaction!.id,
          categoryId: _categoryId!,
          title: _titleCtrl.text.trim(),
          amount: amount,
          date: _date,
          note: _noteCtrl.text.trim(),
        );
      } else {
        await _transactionService.createTransaction(
          categoryId: _categoryId!,
          title: _titleCtrl.text.trim(),
          amount: amount,
          date: _date,
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan transaksi: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _type == 'INCOME';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Transaksi' : 'Tambah Transaksi'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: _loadingCategories
            ? const Center(child: CircularProgressIndicator())
            : _buildForm(isIncome),
      ),
    );
  }

  Widget _buildForm(bool isIncome) {
    final availableCategories = _availableCategories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'INCOME',
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: 'EXPENSE',
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                _changeType(selection.first);
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Transaksi',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul wajib diisi';
                }
                return null;
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Jumlah (Rp)',
                border: OutlineInputBorder(),
                prefixText: 'Rp ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jumlah wajib diisi';
                }

                final amount = double.tryParse(
                  value.trim().replaceAll(',', '.'),
                );

                if (amount == null || amount <= 0) {
                  return 'Jumlah tidak valid';
                }

                return null;
              },
            ),

            const SizedBox(height: 12),

            if (availableCategories.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Belum ada kategori untuk jenis transaksi ini. '
                  'Silakan tambahkan kategori melalui Manajemen Kategori.',
                  style: TextStyle(color: Colors.deepOrange),
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: availableCategories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category.id,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _categoryId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Kategori wajib dipilih';
                  }
                  return null;
                },
              ),

            const SizedBox(height: 12),

            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_date)),
              ),
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _saving || availableCategories.isEmpty ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(_isEdit ? 'SIMPAN PERUBAHAN' : 'SIMPAN'),
            ),
          ],
        ),
      ),
    );
  }
}
