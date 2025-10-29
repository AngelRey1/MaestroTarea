import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@HiveType(typeId: 0, adapterName: 'TaskModelAdapter')
@freezed
class TaskModel with _$TaskModel {
  const factory TaskModel({
    @HiveField(0) int? id,
    @HiveField(1) required String title,
    @HiveField(2) @JsonKey(name: 'body') required String description,
    @HiveField(3) @Default(false) bool completed,
    @HiveField(4) @Default(1) int userId,
  }) = _TaskModel;
  
  factory TaskModel.fromJson(Map<String, dynamic> json) => _$TaskModelFromJson(json);
}
