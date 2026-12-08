// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  final _transactionService = TransactionService();
  late TabController _tabController;

  List<TransactionModel> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      final data = await _transactionService.getTransactions();

      if (!mounted) return;

      setState(() {
        _transactions = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat statistik: $e')));
    }
  }

  String _formatCurrency(double value) => NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(value);

  // ====== MINGGUAN (7 hari terakhir) ======
  List<ChartBar> _getWeeklyData() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startDate = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );

    final List<ChartBar> result = [];
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    for (int i = 0; i < 7; i++) {
      final day = startDate.add(Duration(days: i));
      final income = _transactions
          .where(
            (t) =>
                t.categoryType == 'INCOME' &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day,
          )
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = _transactions
          .where(
            (t) =>
                t.categoryType == 'EXPENSE' &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day,
          )
          .fold(0.0, (sum, t) => sum + t.amount);

      result.add(
        ChartBar(label: dayNames[i], income: income, expense: expense),
      );
    }
    return result;
  }

  // ====== BULANAN (12 bulan di tahun ini) ======
  List<ChartBar> _getMonthlyData() {
    final now = DateTime.now();
    final List<ChartBar> result = [];
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    for (int m = 1; m <= 12; m++) {
      final income = _transactions
          .where(
            (t) =>
                t.categoryType == 'INCOME' &&
                t.date.year == now.year &&
                t.date.month == m,
          )
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = _transactions
          .where(
            (t) =>
                t.categoryType == 'EXPENSE' &&
                t.date.year == now.year &&
                t.date.month == m,
          )
          .fold(0.0, (sum, t) => sum + t.amount);

      result.add(
        ChartBar(label: monthNames[m - 1], income: income, expense: expense),
      );
    }
    return result;
  }

  // ====== TAHUNAN (5 tahun terakhir) ======
  List<ChartBar> _getYearlyData() {
    final now = DateTime.now();
    final List<ChartBar> result = [];

    for (int i = 4; i >= 0; i--) {
      final year = now.year - i;
      final income = _transactions
          .where((t) => t.categoryType == 'INCOME' && t.date.year == year)
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = _transactions
          .where((t) => t.categoryType == 'EXPENSE' && t.date.year == year)
          .fold(0.0, (sum, t) => sum + t.amount);

      result.add(ChartBar(label: '$year', income: income, expense: expense));
    }
    return result;
  }

  List<ChartBar> get _currentData {
    switch (_tabController.index) {
      case 0:
        return _getWeeklyData();
      case 1:
        return _getMonthlyData();
      case 2:
        return _getYearlyData();
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Mingguan'),
            Tab(text: 'Bulanan'),
            Tab(text: 'Tahunan'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryCard(),
                  const SizedBox(height: 16),
                  _buildChartCard(),
                  const SizedBox(height: 16),
                  _buildLegend(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard() {
    final data = _currentData;
    final totalIncome = data.fold(0.0, (sum, bar) => sum + bar.income);
    final totalExpense = data.fold(0.0, (sum, bar) => sum + bar.expense);
    final selisih = totalIncome - totalExpense;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _summaryItem(
                    'Pemasukan',
                    _formatCurrency(totalIncome),
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _summaryItem(
                    'Pengeluaran',
                    _formatCurrency(totalExpense),
                    Colors.red,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.teal,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Selisih: ',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  _formatCurrency(selisih),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selisih >= 0 ? Colors.teal : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard() {
    final data = _currentData;
    if (data.isEmpty || data.every((b) => b.income == 0 && b.expense == 0)) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.bar_chart, size: 60, color: Colors.grey),
              SizedBox(height: 12),
              Text('Belum ada data di periode ini'),
              SizedBox(height: 4),
              Text(
                'Tambahkan transaksi dulu, ya!',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    final maxY = data.fold<double>(
      0,
      (max, b) => [max, b.income, b.expense].reduce((a, c) => a > c ? a : c),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tabController.index == 0
                  ? '7 Hari Terakhir'
                  : _tabController.index == 1
                  ? '12 Bulan Tahun ${DateTime.now().year}'
                  : '5 Tahun Terakhir',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 280,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY == 0 ? 100 : maxY * 1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          _formatCurrency(rod.toY),
                          TextStyle(
                            color: rod.color == Colors.green.shade400
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= data.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              data[idx].label,
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY == 0 ? 100 : maxY / 4,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: Colors.grey.shade300, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(data.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: data[i].income,
                          color: Colors.green.shade400,
                          width: _tabController.index == 1 ? 6 : 10,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        BarChartRodData(
                          toY: data[i].expense,
                          color: Colors.red.shade400,
                          width: _tabController.index == 1 ? 6 : 10,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem(Colors.green.shade400, 'Pemasukan'),
        const SizedBox(width: 24),
        _legendItem(Colors.red.shade400, 'Pengeluaran'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class ChartBar {
  final String label;
  final double income;
  final double expense;

  ChartBar({required this.label, required this.income, required this.expense});
}
