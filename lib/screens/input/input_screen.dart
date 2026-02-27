import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:money_manager/screens/input/transaction_form.dart';

class InputScreen extends StatelessWidget {
  const InputScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sổ thu chi'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_note),
              onPressed: () {},
            ),
          ],

          bottom: const TabBar(
            indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: 'Chi tiêu', ),
                Tab(text: 'Thu nhập', ),
              ]
          ),
        ),
        body: const TabBarView(
            children: [
              // Tab Chi tiêu (isIncome = false)
              TransactionForm(isIncome: false),
              // Tab Thu nhập (isIncome = true)
              TransactionForm(isIncome: true),
            ],
        ),

      ),
    );
  }
}
