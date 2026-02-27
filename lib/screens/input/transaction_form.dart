import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionForm extends StatefulWidget {
  final bool isIncome;
  final bool isEditMode; // Thêm chế độ chỉnh sửa
  final Map<String, dynamic>? initialData; // Dữ liệu ban đầu nếu ở chế độ chỉnh sửa

  const TransactionForm({
    super.key,
    required this.isIncome,
    this.isEditMode = false,
    this.initialData,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  DateTime selectedDate = DateTime.now();
  String? selectedCategoryId;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  final List<Map<String, dynamic>> expenseCategories = [
    {'id': '1', 'name': 'Ăn uống', 'icon': Icons.restaurant, 'color': Colors.orange},
    {'id': '2', 'name': 'Chi tiêu...', 'icon': Icons.local_mall, 'color': Colors.green},
    {'id': '3', 'name': 'Quần áo', 'icon': Icons.checkroom, 'color': Colors.blue},
    {'id': '4', 'name': 'Mỹ phẩm', 'icon': Icons.face_retouching_natural, 'color': Colors.pink},
    {'id': '5', 'name': 'Phí gia...', 'icon': Icons.home, 'color': Colors.amber},
    {'id': '6', 'name': 'Y tế', 'icon': Icons.medical_services, 'color': Colors.teal},
  ];

  final List<Map<String, dynamic>> incomeCategories = [
    {'id': '10', 'name': 'Tiền lư...', 'icon': Icons.account_balance_wallet, 'color': Colors.green},
    {'id': '11', 'name': 'Tiền ph...', 'icon': Icons.savings, 'color': Colors.orange},
    {'id': '12', 'name': 'Tiền th...', 'icon': Icons.card_giftcard, 'color': Colors.red},
    {'id': '13', 'name': 'Thu nh...', 'icon': Icons.monetization_on, 'color': Colors.blue},
  ];

  @override
  void initState() {
    super.initState();
    // Khởi tạo dữ liệu nếu đang ở chế độ chỉnh sửa
    if (widget.isEditMode && widget.initialData != null) {
      _amountController.text = widget.initialData!['amount'].toString();
      _noteController.text = widget.initialData!['note'] ?? '';
      selectedDate = widget.initialData!['date'] ?? DateTime.now();
      selectedCategoryId = widget.initialData!['categoryId'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.isIncome ? incomeCategories : expenseCategories;
    final labelAmount = widget.isIncome ? 'Tiền thu' : 'Tiền chi';
    // Đổi chữ Nút submit nếu là Edit mode
    final buttonText = widget.isEditMode ? 'Ghi đè' : 'Nhập khoản $labelAmount';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 80, child: Text('Ngày', style: TextStyle(fontSize: 16))),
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
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.chevron_left, color: Colors.grey),
                        Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                        const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const SizedBox(width: 80, child: Text('Ghi chú', style: TextStyle(fontSize: 16))),
              Expanded(
                child: TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: 'Thêm ghi chú',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(width: 80, child: Text(labelAmount, style: const TextStyle(fontSize: 16))),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: '0',
                    suffixText: 'đ',
                    suffixStyle: const TextStyle(color: Colors.white, fontSize: 18),
                    filled: true,
                    fillColor: const Color(0xFF2C2C2C),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Danh mục', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 16, childAspectRatio: 0.8,
            ),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              if (index == categories.length) {
                return _buildCategoryItem(id: 'edit', name: 'Chỉnh\nsửa', icon: Icons.edit, color: Colors.grey, isSelected: false);
              }
              final cat = categories[index];
              return _buildCategoryItem(
                id: cat['id'], name: cat['name'], icon: cat['icon'], color: cat['color'],
                isSelected: selectedCategoryId == cat['id'],
              );
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                // Xử lý Ghi đè hoặc Thêm mới ở đây
                if(widget.isEditMode) {
                  Navigator.pop(context); // Quay về sau khi ghi đè
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A4A4A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: Text(buttonText, style: const TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem({required String id, required String name, required IconData icon, required Color color, required bool isSelected}) {
    return GestureDetector(
      onTap: () {
        if (id != 'edit') setState(() => selectedCategoryId = id);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              border: Border.all(color: isSelected ? Colors.white : const Color(0xFF333333), width: isSelected ? 2 : 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}