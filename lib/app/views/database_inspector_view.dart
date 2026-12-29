import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/kost_controller.dart';
import '../models/kostku_role.dart';
import '../theme/kostku_theme.dart';

/// Layar inspeksi isi database SQLite lokal (`kostku_local.db`) langsung di aplikasi.
class DatabaseInspectorView extends StatefulWidget {
  const DatabaseInspectorView({super.key});

  @override
  State<DatabaseInspectorView> createState() => _DatabaseInspectorViewState();
}

class _DatabaseInspectorViewState extends State<DatabaseInspectorView> {
  late final KostController _controller;
  String _selectedTable = KostDatabaseHelper.tableKost;
  bool _loading = true;
  Map<String, List<Map<String, Object?>>> _tables = const {};

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<KostController>()
        ? Get.find<KostController>()
        : Get.put(KostController(), permanent: true);
    _refreshTables();
  }

  Future<void> _refreshTables() async {
    setState(() => _loading = true);
    final helper = _controller.databaseHelper;
    if (helper == null) {
      setState(() {
        _tables = {
          KostDatabaseHelper.tableKost: const [],
          KostDatabaseHelper.tableUsers: const [],
          KostDatabaseHelper.tableFavorites: const [],
          KostDatabaseHelper.tableBookings: const [],
        };
        _loading = false;
      });
      return;
    }

    await helper.seedDefaultKostsIfEmpty();
    final data = await helper.inspectAllTables();
    if (!mounted) return;
    setState(() {
      _tables = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().userRole.value == KostkuRole.admin;

    if (!isAdmin) {
      return Scaffold(
        backgroundColor: KostkuColors.warmCream,
        appBar: AppBar(title: const Text('Database SQLite KostKu')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 52,
                  color: KostkuColors.caramelAccent,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Akses Khusus Pemilik Kost (Admin)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KostkuColors.espressoBrown,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Menu Database SQLite hanya ditampilkan untuk akun dengan peran Pemilik Kost (Admin).',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KostkuColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Get.back<void>(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rows = _tables[_selectedTable] ?? const [];

    return Scaffold(
      backgroundColor: KostkuColors.warmCream,
      appBar: AppBar(
        title: const Text('Database SQLite KostKu'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang SQLite',
            onPressed: _refreshTables,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: KostkuColors.espressoBrown,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '${KostDatabaseHelper.databaseName} (v${KostDatabaseHelper.databaseVersion})',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tabel: kost (${_tables[KostDatabaseHelper.tableKost]?.length ?? 0}) • '
                          'users (${_tables[KostDatabaseHelper.tableUsers]?.length ?? 0}) • '
                          'favorites (${_tables[KostDatabaseHelper.tableFavorites]?.length ?? 0}) • '
                          'bookings (${_tables[KostDatabaseHelper.tableBookings]?.length ?? 0})',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _TableTabChip(
                        label: 'kost',
                        count: _tables[KostDatabaseHelper.tableKost]?.length ?? 0,
                        selected: _selectedTable == KostDatabaseHelper.tableKost,
                        onTap: () => setState(
                          () => _selectedTable = KostDatabaseHelper.tableKost,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _TableTabChip(
                        label: 'users',
                        count:
                            _tables[KostDatabaseHelper.tableUsers]?.length ?? 0,
                        selected:
                            _selectedTable == KostDatabaseHelper.tableUsers,
                        onTap: () => setState(
                          () => _selectedTable = KostDatabaseHelper.tableUsers,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _TableTabChip(
                        label: 'favorites',
                        count:
                            _tables[KostDatabaseHelper.tableFavorites]?.length ??
                                0,
                        selected:
                            _selectedTable == KostDatabaseHelper.tableFavorites,
                        onTap: () => setState(
                          () =>
                              _selectedTable = KostDatabaseHelper.tableFavorites,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _TableTabChip(
                        label: 'bookings',
                        count:
                            _tables[KostDatabaseHelper.tableBookings]?.length ??
                                0,
                        selected:
                            _selectedTable == KostDatabaseHelper.tableBookings,
                        onTap: () => setState(
                          () =>
                              _selectedTable = KostDatabaseHelper.tableBookings,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: KostkuColors.espressoBrown,
                          ),
                        )
                      : rows.isEmpty
                          ? Center(
                              child: Text(
                                'Tabel "$_selectedTable" masih kosong.',
                                style: const TextStyle(
                                  color: KostkuColors.secondaryText,
                                  fontSize: 13.5,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                              itemCount: rows.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final row = rows[index];
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: KostkuColors.ivoryCard,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: KostkuColors.cardBorder,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: row.entries.map((entry) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              width: 112,
                                              child: Text(
                                                entry.key,
                                                style: const TextStyle(
                                                  color: KostkuColors
                                                      .caramelAccent,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                '${entry.value ?? 'null'}',
                                                style: const TextStyle(
                                                  color: KostkuColors
                                                      .espressoBrown,
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TableTabChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _TableTabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? KostkuColors.espressoBrown : KostkuColors.ivoryCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? KostkuColors.espressoBrown
                    : KostkuColors.cardBorder,
              ),
            ),
            child: Center(
              child: Text(
                '$label ($count)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : KostkuColors.espressoBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
