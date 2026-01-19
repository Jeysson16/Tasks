import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import '../../notifications/data/notification_model.dart';
import '../../../offline/offline_service.dart';

class NotificationsState extends Equatable {
  final List<NotificationModel> items;
  const NotificationsState(this.items);
  @override
  List<Object?> get props => [items.map((e) => e.id)];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit() : super(const NotificationsState([])) {
    final box =
        Hive.box<NotificationModel>(OfflineService.notificationsBoxName);
    emit(NotificationsState(box.values.toList()));
    box.watch().listen((_) {
      emit(NotificationsState(box.values.toList()));
    });
  }

  Future<void> markRead(NotificationModel n) async {
    await OfflineService().enqueue('mark_notification_read', {'id': n.id});
  }

  Future<void> postpone(NotificationModel n, int minutes) async {
    await OfflineService().enqueue(
        'postpone_activity', {'activity_id': n.activityId, 'minutes': minutes});
  }

  Future<void> complete(NotificationModel n) async {
    await OfflineService()
        .enqueue('complete_activity', {'activity_id': n.activityId});
  }
}
