import 'package:get/get.dart';
import '../models/item_model.dart';

class ListController extends GetxController {
  final items = <ItemModel>[
    ItemModel(name: 'Laptop', description: 'Perangkat komputasi portabel untuk bekerja dan belajar.'),
    ItemModel(name: 'Smartphone', description: 'Ponsel pintar dengan layar sentuh dan berbagai aplikasi.'),
    ItemModel(name: 'Headphone', description: 'Perangkat audio untuk mendengarkan musik dan podcast.'),
    ItemModel(name: 'Kamera', description: 'Alat untuk mengambil foto dan merekam video.'),
    ItemModel(name: 'Smartwatch', description: 'Jam tangan pintar untuk memantau aktivitas dan notifikasi.'),
  ].obs;
}