import 'package:isar/isar.dart';

part 'sparepart.g.dart';

@collection
class Sparepart {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  final String id;
  
  String name;        
  String category;    
  int price;          
  int stock;

  Sparepart({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
  });
}