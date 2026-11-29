import 'package:equatable/equatable.dart';
import 'package:flutter_app_first/my/models/item_model.dart';

sealed class StorageState extends Equatable {
  const StorageState();

  @override
  List<Object?> get props => [];
}

class StorageInitial extends StorageState {
  const StorageInitial();
}

class StorageLoading extends StorageState {
  const StorageLoading();
}

class StorageCreate extends StorageLoading {
  const StorageCreate();
}

class StorageDelete extends StorageLoading {
  const StorageDelete();
}

class StorageError extends StorageState {
  const StorageError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class StorageLoaded extends StorageState {
  const StorageLoaded({this.items = const []});

  final List<Item> items;

  StorageLoaded copyWith({List<Item>? items}) {
    return StorageLoaded(items: List.from(items ?? this.items));
  }

  @override
  List<Object?> get props => [items];
}
