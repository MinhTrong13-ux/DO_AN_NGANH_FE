import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

String formatDate(dynamic dateInput, {String pattern = 'dd/MM/yyyy'}) {
  if (dateInput == null) return '--/--/----';

  try {
    DateTime? date;

    if (dateInput is DateTime) {
      date = dateInput;
    }
    else if (dateInput is String) {
      if (dateInput.trim().isEmpty) return '--/--/----';
      date = DateTime.tryParse(dateInput);
    }

    if (date == null) return '--/--/----';

    return DateFormat(pattern).format(date);
  } catch (e) {
    return dateInput.toString();
  }
}

void showTaskListBottomSheet(Map<String, dynamic> crop) {
  final List tasks = crop['tasks'] ?? [];

  Get.bottomSheet(
    Container(
      constraints: BoxConstraints(
        maxHeight: Get.height * 0.7,
      ),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.task_alt, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  const Text(
                    'Danh sách công việc',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),

          tasks.isEmpty
              ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(
              child: Text(
                'Chưa có công việc nào được lên lịch.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
              : Expanded(
            child: ListView.separated(
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final task = tasks[index];
                final isCompleted = task['status'] == 'COMPLETED';
                final title = task['standard_process']?['title'] ?? 'Công việc canh tác';
                final workDate = formatDate(task['work_date']); // Gọi thẳng hàm formatDate cùng file
                final actualDate = task['actual_date'] != null ? formatDate(task['actual_date']) : null;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCompleted ? Colors.grey[50] : Colors.green[50]!.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCompleted ? Colors.grey[200]! : Colors.green[200]!,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: isCompleted ? Colors.green[600] : Colors.orange[700],
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                decoration: isCompleted ? TextDecoration.lineThrough : null,
                                color: isCompleted ? Colors.grey[600] : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isCompleted && actualDate != null
                                  ? 'Đã làm: $actualDate'
                                  : 'Dự kiến: $workDate',
                              style: TextStyle(
                                fontSize: 12,
                                color: isCompleted ? Colors.grey[500] : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCompleted ? Colors.green[100] : Colors.orange[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isCompleted ? 'Hoàn thành' : 'Đang làm',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isCompleted ? Colors.green[800] : Colors.orange[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    isScrollControlled: true,
  );
}