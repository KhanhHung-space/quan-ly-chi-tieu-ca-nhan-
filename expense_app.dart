import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const ExpenseManagerApp());
}

// Model cho Giao dịch
class Transaction {
  final String id;
  final String title;
  final double amount;
  String category;
  IconData icon;
  Color color;
  final bool isIncome;
  final DateTime date; // Thêm ngày tháng năm và thời gian thực

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.icon,
    required this.color,
    this.isIncome = false,
    required this.date,
  });
}

class ExpenseManagerApp extends StatelessWidget {
  const ExpenseManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ExpenseHomeScreen(),
    );
  }
}

class ExpenseHomeScreen extends StatefulWidget {
  const ExpenseHomeScreen({super.key});

  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  int _selectedIndex = 0; // Quản lý chuyển đổi tab

  final List<Transaction> _transactions = [];
  final Map<String, dynamic> _categories = {
    'Ăn uống': {'icon': Icons.restaurant, 'color': Colors.orange},
    'Lương': {'icon': Icons.wallet, 'color': Colors.green},
    'Di chuyển': {'icon': Icons.directions_car, 'color': Colors.blue},
    'Mua sắm': {'icon': Icons.shopping_bag, 'color': Colors.pink},
    'Giải trí': {'icon': Icons.movie, 'color': Colors.purple},
    'Học tập': {'icon': Icons.book, 'color': Colors.teal},
  };

  final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  void _addNewTransaction(Transaction tx) {
    setState(() {
      _transactions.insert(0, tx);
    });
  }

  void _addCategory(String name) {
    setState(() {
      _categories[name] = {
        'icon': Icons.category_outlined,
        'color': Colors.blueGrey
      };
    });
  }

  void _showTransactionDetail(Transaction tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  const Text('Chi tiết giao dịch', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  _detailRow('Tên:', tx.title),
                  _detailRow('Số tiền:', currencyFormat.format(tx.amount)),
                  _detailRow('Ngày:', DateFormat('dd/MM/yyyy HH:mm').format(tx.date)),
                  _detailRow('Loại:', tx.isIncome ? 'Thu nhập' : 'Chi tiêu'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('Phân loại hiện tại: ', style: TextStyle(color: Colors.grey)),
                      Chip(avatar: Icon(tx.icon, size: 16, color: tx.color), label: Text(tx.category)),
                    ],
                  ),
                  const Divider(height: 30),
                  const Text('Thay đổi phân loại:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: _categories.keys.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: tx.category == cat,
                            onSelected: (val) {
                              if (val) {
                                setState(() {
                                  tx.category = cat;
                                  tx.icon = _categories[cat]['icon'];
                                  tx.color = _categories[cat]['color'];
                                });
                                setModalState(() {});
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text('XÁC NHẬN'))),
                ],
              ),
            );
          }
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 16)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  double get _totalIncome => _transactions.where((tx) => tx.isIncome).fold(0, (sum, item) => sum + item.amount);
  double get _totalExpense => _transactions.where((tx) => !tx.isIncome).fold(0, (sum, item) => sum + item.amount);
  double get _totalBalance => _totalIncome - _totalExpense;

  @override
  Widget build(BuildContext context) {
    // Danh sách các màn hình ứng với các tab
    final List<Widget> _pages = [
      _buildHomeContent(), // Tab Trang chủ
      const Center(child: Text('Giao diện Thống kê (Sẽ viết ở file khác)')),
      const Center(child: Text('Giao diện Ví (Sẽ viết ở file khác)')),
      const Center(child: Text('Giao diện Cá nhân (Sẽ viết ở file khác)')),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_getAppBarTitle(), style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () async {
          final newTx = await Navigator.push<Transaction>(context, MaterialPageRoute(builder: (context) => AddExpenseScreen(categories: _categories, onAddCategory: _addCategory)));
          if (newTx != null) _addNewTransaction(newTx);
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ) : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Thống kê'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Ví'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0: return 'Quản lý chi tiêu';
      case 1: return 'Thống kê';
      case 2: return 'Ví của tôi';
      case 3: return 'Cá nhân';
      default: return 'Quản lý chi tiêu';
    }
  }

  // Nội dung trang chủ cũ
  Widget _buildHomeContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(25),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 10))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tổng số dư', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 8),
                Text(currencyFormat.format(_totalBalance), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildIncomeExpense('Thu nhập', currencyFormat.format(_totalIncome), Icons.arrow_upward, Colors.greenAccent),
                    _buildIncomeExpense('Chi tiêu', currencyFormat.format(_totalExpense), Icons.arrow_downward, Colors.redAccent),
                  ],
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Giao dịch gần đây', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ViewAllScreen(transactions: _transactions, currencyFormat: currencyFormat)),
                    );
                  },
                  child: const Text('Xem tất cả'),
                ),
              ],
            ),
          ),
          _transactions.isEmpty 
            ? const Padding(padding: EdgeInsets.only(top: 50), child: Center(child: Text("Nhấn nút + để thêm giao dịch", style: TextStyle(color: Colors.grey))))
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _transactions.length > 5 ? 5 : _transactions.length,
                itemBuilder: (ctx, index) {
                  final tx = _transactions[index];
                  return InkWell(
                    onTap: () => _showTransactionDetail(tx),
                    child: _buildTransactionItem(tx.category, tx.title, tx.isIncome ? "+ ${currencyFormat.format(tx.amount)}" : "- ${currencyFormat.format(tx.amount)}", tx.icon, tx.color, tx.isIncome),
                  );
                },
              ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpense(String title, String amount, IconData icon, Color color) {
    return Row(children: [Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)), const SizedBox(width: 8), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)), Text(amount, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))])]);
  }

  Widget _buildTransactionItem(String category, String title, String amount, IconData icon, Color color, bool isIncome) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(category, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        trailing: Text(amount, style: TextStyle(fontWeight: FontWeight.bold, color: isIncome ? Colors.green : Colors.red)),
      ),
    );
  }
}

// --- MÀN HÌNH XEM TẤT CẢ ---
class ViewAllScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final NumberFormat currencyFormat;
  const ViewAllScreen({super.key, required this.transactions, required this.currencyFormat});

  @override
  State<ViewAllScreen> createState() => _ViewAllScreenState();
}

class _ViewAllScreenState extends State<ViewAllScreen> {
  String _searchQuery = "";
  
  List<Transaction> get _filteredTransactions {
    return widget.transactions.where((tx) {
      final titleMatch = tx.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final categoryMatch = tx.category.toLowerCase().contains(_searchQuery.toLowerCase());
      final dateStr = DateFormat('dd/MM/yyyy').format(tx.date);
      final dateMatch = dateStr.contains(_searchQuery);
      return titleMatch || categoryMatch || dateMatch;
    }).toList();
  }

  Map<String, List<Transaction>> get _groupedTransactions {
    Map<String, List<Transaction>> groups = {};
    for (var tx in _filteredTransactions) {
      String dateKey = DateFormat('dd/MM/yyyy').format(tx.date);
      if (groups[dateKey] == null) groups[dateKey] = [];
      groups[dateKey]!.add(tx);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groupedTransactions;
    final sortedKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: const Text('Tất cả giao dịch')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm theo tên, loại, ngày...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: _filteredTransactions.isEmpty
                ? const Center(child: Text("Không tìm thấy giao dịch nào"))
                : ListView.builder(
                    itemCount: sortedKeys.length,
                    itemBuilder: (context, index) {
                      String date = sortedKeys[index];
                      List<Transaction> txs = groups[date]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            child: Text(date, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                          ),
                          ...txs.map((tx) => _buildItem(tx)).toList(),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(Transaction tx) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: tx.color.withOpacity(0.1), child: Icon(tx.icon, color: tx.color)),
        title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${tx.category} • ${DateFormat('HH:mm').format(tx.date)}"),
        trailing: Text(
          tx.isIncome ? "+ ${widget.currencyFormat.format(tx.amount)}" : "- ${widget.currencyFormat.format(tx.amount)}",
          style: TextStyle(fontWeight: FontWeight.bold, color: tx.isIncome ? Colors.green : Colors.red),
        ),
      ),
    );
  }
}

// --- MÀN HÌNH THÊM GIAO DỊCH ---
class AddExpenseScreen extends StatefulWidget {
  final Map<String, dynamic> categories;
  final Function(String) onAddCategory;
  const AddExpenseScreen({super.key, required this.categories, required this.onAddCategory});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  late String _selectedCategory;
  bool _isIncome = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.keys.first;
  }

  void _submitData() {
    final enteredTitle = _titleController.text;
    final enteredAmountStr = _amountController.text;

    // KIỂM TRA ĐIỀU KIỆN TRỐNG
    if (enteredTitle.isEmpty || enteredAmountStr.isEmpty) {
      _showErrorSnackBar("Vui lòng nhập đầy đủ Tên và Số tiền!");
      return;
    }

    final enteredAmount = double.tryParse(enteredAmountStr);
    if (enteredAmount == null || enteredAmount <= 0) {
      _showErrorSnackBar("Số tiền phải là một con số hợp lệ và lớn hơn 0!");
      return;
    }

    final newTransaction = Transaction(
      id: DateTime.now().toString(),
      title: enteredTitle,
      amount: enteredAmount,
      category: _selectedCategory,
      icon: widget.categories[_selectedCategory]['icon'],
      color: widget.categories[_selectedCategory]['color'],
      isIncome: _isIncome,
      date: DateTime.now(),
    );
    Navigator.of(context).pop(newTransaction);
  }

  // Hàm hiển thị thông báo lỗi
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm giao dịch')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(children: [
              Expanded(child: ChoiceChip(label: const Center(child: Text('Chi tiêu')), selected: !_isIncome, selectedColor: Colors.red.withOpacity(0.2), onSelected: (val) => setState(() => _isIncome = !val))),
              const SizedBox(width: 10),
              Expanded(child: ChoiceChip(label: const Center(child: Text('Thu nhập')), selected: _isIncome, selectedColor: Colors.green.withOpacity(0.2), onSelected: (val) => setState(() => _isIncome = val))),
            ]),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController, 
              decoration: const InputDecoration(labelText: 'Tên giao dịch ', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amountController, 
              keyboardType: TextInputType.number, 
              decoration: const InputDecoration(labelText: 'Số tiền ', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            const Align(alignment: Alignment.centerLeft, child: Text('Phân loại', style: TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10, runSpacing: 5,
              children: [
                ...widget.categories.keys.map((cat) => ChoiceChip(label: Text(cat), selected: _selectedCategory == cat, onSelected: (val) { if (val) setState(() => _selectedCategory = cat); })),
                ActionChip(avatar: const Icon(Icons.add, size: 20), label: const Text('Thêm mới'), onPressed: () {
                  final categoryController = TextEditingController();
                  showDialog(context: context, builder: (ctx) => AlertDialog(
                    title: const Text('Thêm phân loại mới'),
                    content: TextField(controller: categoryController, decoration: const InputDecoration(hintText: 'Tên phân loại'), autofocus: true),
                    actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')), ElevatedButton(onPressed: () { if (categoryController.text.isNotEmpty) { widget.onAddCategory(categoryController.text); setState(() => _selectedCategory = categoryController.text); Navigator.pop(ctx); } }, child: const Text('Thêm'))],
                  ));
                }),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: _submitData, style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: const Text('LƯU GIAO DỊCH'))),
          ],
        ),
      ),
    );
  }
}
