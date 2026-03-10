import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../Models/Category.dart';
import '../../providers/Category_notifier.dart';

class TransactionForm extends ConsumerStatefulWidget {
  final bool isIncome;
  final bool isEditMode;
  final Map<String, dynamic>? initialData;

  const TransactionForm({
    super.key,
    required this.isIncome,
    this.isEditMode = false,
    this.initialData,
  });

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  DateTime selectedDate = DateTime.now();
  int? selectedCategoryId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.initialData != null) {
      _amountController.text = widget.initialData!['amount'].toString();
      _noteController.text = widget.initialData!['note'] ?? '';
      selectedDate = widget.initialData!['date'] ?? DateTime.now();
      selectedCategoryId = widget.initialData!['categoryId'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryProvider);
    final labelAmount = widget.isIncome ? 'Tiền thu' : 'Tiền chi';

    return Container(
      color: Colors.black,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row Ngày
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
            // Row Ghi chú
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
            // Row Tiền chi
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
            // Grid Danh mục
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
              error: (e, s) => Text('Error: $e'),
            ),
            const SizedBox(height: 40),
            // Nút Nhập khoản
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C2C2C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                  elevation: 0,
                ),
                child: Text(
                  'Nhập khoản $labelAmount',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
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

  void _showCateManagement(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => const CateManagementSheet(),
    );
  }
}

class CateManagementSheet extends ConsumerWidget {
  const CateManagementSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final controller = TextEditingController();

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Quản lý danh mục', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Tên danh mục mới',
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: const Color(0xFF2C2C2C),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.white),
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    ref.read(categoryProvider.notifier).addCategory(controller.text, iconCode: Icons.category.codePoint);
                    controller.clear();
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          categories.when(
            data: (list) => SizedBox(
              height: 300,
              child: ListView.separated(
                itemCount: list.length,
                separatorBuilder: (context, index) => const Divider(color: Colors.white10),
                itemBuilder: (context, i) => ListTile(
                  leading: const Icon(Icons.category, color: Colors.blue),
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
    );
  }
}
