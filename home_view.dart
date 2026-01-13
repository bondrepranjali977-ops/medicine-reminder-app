import 'package:flutter/material.dart';
import 'package:medicine_prj/models/medicine.dart';
import 'package:medicine_prj/view/add_medicine.dart';

import 'package:provider/provider.dart';

import '../controller/medicine_controller.dart';
import '../utils/app_colors.dart';

class HomeView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<MedicineController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Medicine Reminder',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),

      body: controller.medicines.isEmpty
          ? _emptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.medicines.length,
              itemBuilder: (context, index) {
                final medicine = controller.medicines[index];
                return _medicineCard(context, medicine, controller);
              },
            ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add, size: 30),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddMedicineView()),
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.medication_outlined, size: 80, color: Colors.teal),
          SizedBox(height: 12),
          Text(
            'No medicines scheduled',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 4),
          Text(
            'Tap + to add a reminder',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _medicineCard(
    BuildContext context,
    Medicine medicine,
    MedicineController controller,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primaryColor.withOpacity(0.15),
              child: const Icon(Icons.medication, color: AppColors.primaryColor),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dose: ${medicine.dose}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatTime(medicine.time),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.orange),
                  onPressed: () {
                    controller.deleteMedicine(medicine.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Medicine deleted')),
                    );
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour =
        time.hour == 0 ? 12 : time.hour > 12 ? time.hour - 12 : time.hour;
    final min = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $period';
  }
}
