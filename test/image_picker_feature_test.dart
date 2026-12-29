import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_nav_app/app/controllers/kost_controller.dart';
import 'package:get_nav_app/app/models/kost_model.dart';
import 'package:get_nav_app/app/services/image_picker_service.dart';
import 'package:get_nav_app/app/theme/kostku_theme.dart';
import 'package:get_nav_app/app/widgets/kost_crud_sheets.dart';
import 'package:image_picker/image_picker.dart';

// PNG 1x1 transparan valid untuk tes rendering Image.memory.
const _kSamplePngDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

class _FakeImagePickerService extends KostImagePickerService {
  PickedImageResult nextResult;
  ImageSource? lastSource;

  _FakeImagePickerService(this.nextResult);

  @override
  Future<PickedImageResult> pickImage(ImageSource source) async {
    lastSource = source;
    return nextResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put<KostController>(
      KostController(
        autoFetchLocation: false,
        enableLocalStorage: false,
      ),
      permanent: true,
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
      'Ambil Foto dari kamera mengganti pratinjau menjadi Foto Kustom dan tersimpan saat update kost',
      (tester) async {
    final controller = Get.find<KostController>();
    final fakePicker = _FakeImagePickerService(
      const PickedImageResult(
        status: PickImageStatus.success,
        dataUri: _kSamplePngDataUri,
        fileName: 'kamera_kost.png',
      ),
    );
    final existing = kSurabayaKostList.first;

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showKostFormSheet(
                ctx,
                controller,
                existing: existing,
                imagePickerService: fakePicker,
              ),
              child: const Text('Buka Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Form'));
    await tester.pumpAndSettle();

    expect(find.text('Template Bawaan'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Pilih Galeri'), findsOneWidget);

    await tester.ensureVisible(find.text('Ambil Foto'));
    await tester.tap(find.text('Ambil Foto'));
    await tester.pumpAndSettle();

    expect(fakePicker.lastSource, ImageSource.camera);
    expect(find.text('Foto Kustom'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan Perubahan ke SQLite'));
    await tester.tap(find.text('Simpan Perubahan ke SQLite'));
    await tester.pumpAndSettle();

    final updated = controller.allKosts.firstWhere((k) => k.id == existing.id);
    expect(updated.imageAsset, _kSamplePngDataUri);
  });

  testWidgets('Pilih Galeri memanggil ImageSource.gallery dengan benar',
      (tester) async {
    final controller = Get.find<KostController>();
    final fakePicker = _FakeImagePickerService(
      const PickedImageResult(
        status: PickImageStatus.success,
        dataUri: _kSamplePngDataUri,
        fileName: 'galeri_kost.png',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showKostFormSheet(
                ctx,
                controller,
                imagePickerService: fakePicker,
              ),
              child: const Text('Buka Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Form'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Pilih Galeri'));
    await tester.tap(find.text('Pilih Galeri'));
    await tester.pumpAndSettle();

    expect(fakePicker.lastSource, ImageSource.gallery);
    expect(find.text('Foto Kustom'), findsOneWidget);
  });

  testWidgets('Izin kamera ditolak menampilkan peringatan tanpa crash',
      (tester) async {
    final controller = Get.find<KostController>();
    final fakePicker = _FakeImagePickerService(
      const PickedImageResult(
        status: PickImageStatus.permissionDenied,
        message: 'Izin akses kamera ditolak. Aktifkan izin di pengaturan.',
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: KostkuTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showKostFormSheet(
                ctx,
                controller,
                imagePickerService: fakePicker,
              ),
              child: const Text('Buka Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Form'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ambil Foto'));
    await tester.tap(find.text('Ambil Foto'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Izin akses kamera ditolak'), findsOneWidget);
    expect(find.text('Template Bawaan'), findsOneWidget);
  });
}
