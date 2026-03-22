import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_manager/providers/notification_notifier.dart';
import '../../Models/Notification.dart' as model;
import '../../Models/Transaction.dart';
import '../../providers/Category_notifier.dart';
import '../../providers/Transaction_notifier.dart';
import '../../providers/account_notifier.dart';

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

    final account = ref.read(accountProvider).value;
    if (account == null || account.accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lỗi: Không tìm thấy thông tin tài khoản')),
      );
      return;
    }

    final transaction = Transaction(
      transactionId: widget.isEditMode ? widget.initialTransaction!.transactionId : null,
      accountId: account.accountId!, 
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
      ref.read(notificationProvider.notifier).checkAndFire(context);
      Navigator.pop(context);
    }
  }



  void _showCateManagement(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => const CateManagementSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryProvider);
    final labelAmount = _isIncome ? 'Tiền thu' : 'Tiền chi';

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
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
                      itemCount: categories.length + 1,
                      itemBuilder: (context, index) {
                        if (index == categories.length) {
                          return _buildCategoryItem(
                            name: 'Chỉnh sửa',
                            icon: Icons.edit,
                            color: Colors.grey,
                            isSelected: false,
                            onTap: () => _showCateManagement(context),
                          );
                        }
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
              color: isSelected ? color.withOpacity(0.2) : const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(icon, color: isSelected ? color : color.withOpacity(0.8), size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey, 
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String name) {
    switch (name.trim()) {
      case 'Ăn uống': return Colors.orange;
      case 'Chi tiêu': return Colors.green;
      case 'Quần áo': return Colors.blue;
      case 'Mỹ phẩm': return Colors.pink;
      case 'Phí gia': return Colors.amber;
      case 'Y tế': return Colors.teal;
      default: 
        return Color((name.hashCode & 0x00FFFFFF) | 0xFF000000).withOpacity(0.8);
    }
  }
}

class CateManagementSheet extends ConsumerStatefulWidget {
  const CateManagementSheet({super.key});

  @override
  ConsumerState<CateManagementSheet> createState() => _CateManagementSheetState();
}

class _CateManagementSheetState extends ConsumerState<CateManagementSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _selectedIconCode = Icons.category.codePoint;

  final List<IconData> _availableIcons = [
    Icons.restaurant,
    Icons.local_mall,
    Icons.checkroom,
    Icons.face_retouching_natural,
    Icons.home,
    Icons.medical_services,
    Icons.directions_car,
    Icons.flight,
    Icons.school,
    Icons.movie,
    Icons.sports_soccer,
    Icons.card_giftcard,
    Icons.work,
    Icons.pets,
    Icons.coffee,
    Icons.fitness_center,
  ];

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryProvider);

    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('Quản lý danh mục', 
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Tên danh mục mới',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF2C2C2C),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Chọn biểu tượng', 
              style: TextStyle(color: Colors.grey, fontSize: 14)
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _availableIcons.length,
                itemBuilder: (context, index) {
                  final icon = _availableIcons[index];
                  final isSelected = _selectedIconCode == icon.codePoint;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconCode = icon.codePoint),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
                        border: Border.all(color: isSelected ? Colors.blue : Colors.grey, width: 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: isSelected ? Colors.blue : Colors.grey),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  if (_nameController.text.isNotEmpty) {
                    ref.read(categoryProvider.notifier).addCategory(
                      _nameController.text,
                      iconCode: _selectedIconCode,
                    );
                    _nameController.clear();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Thêm danh mục', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white10),
            const SizedBox(height: 8),
            categories.when(
              data: (list) => SizedBox(
                height: 200,
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (context, index) => const Divider(color: Colors.white10),
                  itemBuilder: (context, i) => ListTile(
                    leading: Icon(
                      IconData(list[i].categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'),
                      color: Colors.blue,
                    ),
                    title: Text(list[i].categoryName, style: const TextStyle(color: Colors.white)),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                      onPressed: () => ref.read(categoryProvider.notifier).deleteCategory(list[i].categoryId!),
                    ),
                  ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Text('Error: $e'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
