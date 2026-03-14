import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../Models/Category.dart';
import '../../Models/Transaction.dart';
import '../../providers/Category_notifier.dart';
import '../../providers/Transaction_notifier.dart';

class TransactionForm extends ConsumerStatefulWidget {
  final bool isIncome;
  final bool isEditMode;
  final Transaction? initialTransaction;

  const TransactionForm({
    super.key,
    required this.isIncome,
    this.isEditMode = false,
    this.initialTransaction,
  });

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  late bool _isIncome;
  DateTime selectedDate = DateTime.now();
  int? selectedCategoryId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isIncome = widget.isIncome;
    if (widget.isEditMode && widget.initialTransaction != null) {
      _amountController.text = widget.initialTransaction!.amount.toString();
      _noteController.text = widget.initialTransaction!.note ?? '';
      if (widget.initialTransaction!.transactionDate != null) {
        selectedDate = DateTime.parse(widget.initialTransaction!.transactionDate!);
      }
      selectedCategoryId = widget.initialTransaction!.categoryId;
      _isIncome = widget.initialTransaction!.transactionType == 'income';
    }
  }

  void _saveTransaction() async {
    if (selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn danh mục')),
      );
      return;
    }

    final double? amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
      );
      return;
    }

    final transaction = Transaction(
      transactionId: widget.isEditMode ? widget.initialTransaction!.transactionId : null,
      accountId: 1, // Default account
      categoryId: selectedCategoryId!,
      transactionType: _isIncome ? 'income' : 'expense',
      amount: amount,
      note: _noteController.text,
      transactionDate: DateFormat('yyyy-MM-dd').format(selectedDate),
    );

    if (widget.isEditMode) {
      await ref.read(transactionProvider.notifier).updateTransaction(transaction);
    } else {
      await ref.read(transactionProvider.notifier).addTransaction(transaction);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryProvider);
    final labelAmount = _isIncome ? 'Tiền thu' : 'Tiền chi';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.isEditMode ? 'Sửa giao dịch' : 'Thêm giao dịch', 
          style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saveTransaction,
            child: const Text('LƯU', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: Column(
        children: [
          // Thêm Toggle Thu nhập / Chi tiêu
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTypeToggleButton('Chi tiêu', !_isIncome, Colors.red, () {
                  setState(() => _isIncome = false);
                }),
                const SizedBox(width: 16),
                _buildTypeToggleButton('Thu nhập', _isIncome, Colors.green, () {
                  setState(() => _isIncome = true);
                }),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputRow(
                    label: 'Ngày',
                    child: InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.chevron_left, color: Colors.grey, size: 20),
                            Expanded(
                              child: Text(
                                DateFormat('dd/MM/yyyy').format(selectedDate),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            const Icon(Icons.calendar_today, color: Colors.grey, size: 18),
                            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInputRow(
                    label: 'Ghi chú',
                    child: TextField(
                      controller: _noteController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Thêm ghi chú',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInputRow(
                    label: labelAmount,
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Danh mục', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 16),
                  categoryAsync.when(
                    data: (categories) => GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return _buildCategoryItem(
                          name: cat.categoryName,
                          icon: IconData(cat.categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'),
                          color: _getCategoryColor(cat.categoryName),
                          isSelected: selectedCategoryId == cat.categoryId,
                          onTap: () => setState(() => selectedCategoryId = cat.categoryId),
                        );
                      },
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, s) => Text('Error: $e', style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          ),
          // Bọc nút bấm vào SafeArea để tránh bị thanh điều hướng đè lên
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C2C2C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.isEditMode ? 'Cập nhật giao dịch' : 'Nhập khoản $labelAmount',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeToggleButton(String label, bool isSelected, Color activeColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? activeColor : Colors.grey),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInputRow({required String label, required Widget child}) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16))),
        Expanded(child: child),
      ],
    );
  }

  Widget _buildCategoryItem({
    required String name,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String name) {
    switch (name) {
      case 'Ăn uống': return Colors.orange;
      case 'Chi tiêu': return Colors.green;
      case 'Quần áo': return Colors.blue;
      case 'Mỹ phẩm': return Colors.pink;
      case 'Phí gia': return Colors.amber;
      case 'Y tế': return Colors.teal;
      default: return Colors.white70;
    }
  }
}
