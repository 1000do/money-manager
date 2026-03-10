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

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.initialData != null) {
      _amountController.text = widget.initialData!['amount'].toString();
      selectedDate = widget.initialData!['date'] ?? DateTime.now();
      selectedCategoryId = widget.initialData!['categoryId'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryAsync = ref.watch(categoryProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDatePicker(),
          const SizedBox(height: 16),
          _buildAmountField(),
          const SizedBox(height: 24),
          const Text('Danh mục', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          categoryAsync.when(
            data: (categories) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, mainAxisSpacing: 16, childAspectRatio: 0.8,
              ),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
                if (index == categories.length) {
                  return _buildCateItem(
                    name: 'Chỉnh sửa',
                    icon: Icons.edit,
                    isSelected: false,
                    onTap: () => _openCateForm(context),
                  );
                }
                final cat = categories[index];
                return _buildCateItem(
                  name: cat.categoryName,
                  icon: IconData(cat.categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'),
                  isSelected: selectedCategoryId == cat.categoryId,
                  onTap: () => setState(() => selectedCategoryId = cat.categoryId),
                );
              },
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }

  void _openCateForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      builder: (context) => const CateForm(),
    );
  }

  Widget _buildDatePicker() {
    return Row(
      children: [
        const SizedBox(width: 60, child: Text('Ngày', style: TextStyle(color: Colors.white))),
        Expanded(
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF2C2C2C), borderRadius: BorderRadius.circular(8)),
              child: Text(DateFormat('dd/MM/yyyy').format(selectedDate), style: const TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return TextField(
      controller: _amountController,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 24, color: Colors.white),
      decoration: const InputDecoration(
        suffixText: 'đ',
        suffixStyle: TextStyle(color: Colors.white),
        filled: true,
        fillColor: Color(0xFF2C2C2C),
        border: OutlineInputBorder(borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildCateItem({required String name, required IconData icon, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2C),
              border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isSelected ? Colors.white : Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(name, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class CateForm extends ConsumerWidget {
  const CateForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final controller = TextEditingController();

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16, right: 16, top: 16
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Thêm danh mục', style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Tên danh mục mới',
              hintStyle: const TextStyle(color: Colors.grey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    ref.read(categoryProvider.notifier).addCategory(controller.text, iconCode: Icons.category.codePoint);
                    controller.clear();
                  }
                },
              ),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
            ),
          ),
          const SizedBox(height: 16),
          categories.when(
            data: (list) => SizedBox(
              height: 250,
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => ListTile(
                  leading: Icon(IconData(list[i].categoryIcon ?? Icons.category.codePoint, fontFamily: 'MaterialIcons'), color: Colors.orange),
                  title: Text(list[i].categoryName, style: const TextStyle(color: Colors.white)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => ref.read(categoryProvider.notifier).deleteCategory(list[i].categoryId!),
                  ),
                ),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Text('Lỗi: $e', style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
