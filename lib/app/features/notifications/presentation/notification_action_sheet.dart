import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../application/notifications_cubit.dart';
import '../data/notification_model.dart';

class NotificationActionSheet extends StatelessWidget {
  final NotificationModel notification;
  const NotificationActionSheet({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final cubit = NotificationsCubit();
    return BlocProvider.value(
      value: cubit,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            ListTile(
              title: Text(notification.title),
              subtitle: Text(notification.body),
              trailing: Chip(label: Text(notification.type)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => cubit
                        .postpone(notification, 15)
                        .then((_) => Navigator.pop(context)),
                    child: const Text('Posponer 15m'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => cubit
                        .postpone(notification, 60)
                        .then((_) => Navigator.pop(context)),
                    child: const Text('Posponer 1h'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => cubit
                        .complete(notification)
                        .then((_) => Navigator.pop(context)),
                    child: const Text('Completar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
