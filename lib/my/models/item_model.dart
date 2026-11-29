import 'package:equatable/equatable.dart';

class Item extends Equatable {
  const Item({required this.name, required this.id});

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(name: json['name'] as String, id: json['id'] as String);
  }

  final String name;
  final String id;

  Map<String, dynamic> toJson() {
    return {'name': name, 'id': id};
  }

  @override
  List<Object?> get props => [name, id];
}
