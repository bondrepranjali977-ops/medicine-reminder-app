import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/medicine_controller.dart';
import '../models/medicine.dart';
import '../services/notification_service.dart';
import '../utils/app_colors.dart';

class AddMedicineView extends StatefulWidget {
  const AddMedicineView({super.key});

  @override
  State<AddMedicineView> createState() => _AddMedicineViewState();
}

class _AddMedicineViewState extends State<AddMedicineView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController doseController = TextEditingController();

  TimeOfDay? selectedTime;

  @override
  void dispose() {
    nameController.dispose();
    doseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<MedicineController>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Medicine',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Medicine Details',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// Medicine Name
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Medicine Name',
                    prefixIcon:
                        const Icon(Icons.medication, color: AppColors.primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// Dose
                TextField(
                  controller: doseController,
                  decoration: InputDecoration(
                    labelText: 'Dose',
                    prefixIcon:
                        const Icon(Icons.science, color: AppColors.primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// Time Picker
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedTime == null
                            ? 'Select Reminder Time'
                            : 'Time: ${selectedTime!.format(context)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      ElevatedButton(
                        onPressed: _pickTime,
                        child: const Text('Pick Time'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// Save Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text(
                      'Save Medicine',
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: () => _saveMedicine(controller),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Pick Time
  Future<void> _pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  /// Save Medicine Logic
  void _saveMedicine(MedicineController controller) {
    if (nameController.text.trim().isEmpty ||
        doseController.text.trim().isEmpty ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all details'),
          backgroundColor: AppColors.accentColor,
        ),
      );
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime medicineTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    final medicine = Medicine(
      name: nameController.text.trim(),
      dose: doseController.text.trim(),
      time: medicineTime,
    );

    controller.addMedicine(medicine);

    NotificationService.scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '💊 Medicine Reminder',
      body:
          'It’s time to take your medicine:\n${medicine.name} (${medicine.dose})',
      scheduledTime: medicineTime,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicine added successfully'),
        backgroundColor: AppColors.primaryColor,
      ),
    );

    Navigator.pop(context);
  }
}
