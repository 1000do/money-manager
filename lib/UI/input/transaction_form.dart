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
      child: Column(
        children: [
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
                    error: (e, s) => Text('Error: $e'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SizedBox(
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
          ),
        ],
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

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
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
          // Nút Thêm danh mục mới đặt dưới thanh biểu tượng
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
    );
  }
}
