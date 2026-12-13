import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/list_controller.dart';
import '../routes/app_routes.dart';

class ItemListView extends GetView<ListController> {
  const ItemListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List Item')),
      body: Obx(
            () => ListView.builder(
          itemCount: controller.items.length,
          itemBuilder: (context, index) {
            final item = controller.items[index];
            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(item.name),
              subtitle: Text(item.description),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed(
                AppRoutes.detail,
                arguments: {
                  'name': item.name,
                  'description': item.description,
                },
              ),
            );
          },
        ),
      ),
    );
  }
}