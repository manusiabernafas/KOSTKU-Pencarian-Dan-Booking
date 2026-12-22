enum KostType {
  semua('Semua'),
  putra('Putra'),
  putri('Putri'),
  campur('Campur');

  final String label;
  const KostType(this.label);
}

class KostModel {
  final String id;
  final String name;
  final KostType type;
  final String area;
  final String cityRegion;
  final String address;
  final String landmarkNote;
  final double latitude;
  final double longitude;
  final int pricePerMonth;
  final double rating;
  final int reviewCount;
  final int remainingRooms;
  final List<String> facilities;
  final String imageAsset;
  final String description;

  const KostModel({
    required this.id,
    required this.name,
    required this.type,
    required this.area,
    required this.cityRegion,
    required this.address,
    required this.landmarkNote,
    required this.latitude,
    required this.longitude,
    required this.pricePerMonth,
    required this.rating,
    required this.reviewCount,
    required this.remainingRooms,
    required this.facilities,
    required this.imageAsset,
    required this.description,
  });

  String get formattedPrice {
    final s = pricePerMonth.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  String get shortPrice {
    if (pricePerMonth >= 1000000) {
      final jt = pricePerMonth / 1000000;
      final formatted = jt % 1 == 0
          ? jt.toInt().toString()
          : jt.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll('.', ',');
      return 'Rp $formatted jt';
    }
    final rb = (pricePerMonth / 1000).round();
    return 'Rp $rb rb';
  }
}

/// Koordinat pusat Surabaya (Kawasan Gubeng) sebagai lokasi default.
const double kSurabayaDefaultLat = -7.2655;
const double kSurabayaDefaultLng = 112.7521;

const List<String> kSurabayaPopularAreas = [
  'Gubeng',
  'Sukolilo',
  'Ketintang',
  'Mulyorejo',
  'Tegalsari',
  'Wonokromo',
  'Rungkut',
  'Wiyung',
];

const List<String> kAvailableFacilities = [
  'WiFi Cepat',
  'AC',
  'K. Mandi Dalam',
  'Parkir Mobil',
  'Kasur Queen',
  'Lemari Pakaian',
];

const List<KostModel> kSurabayaKostList = [
  KostModel(
    id: 'k1',
    name: 'Kost Gubeng Asri',
    type: KostType.putri,
    area: 'Gubeng',
    cityRegion: 'Surabaya Timur',
    address: 'Jl. Airlangga No. 18, Gubeng, Surabaya',
    landmarkNote: '5 menit jalan kaki ke St. Gubeng',
    latitude: -7.2655,
    longitude: 112.7521,
    pricePerMonth: 1850000,
    rating: 4.9,
    reviewCount: 48,
    remainingRooms: 2,
    facilities: ['WiFi Cepat', 'AC', 'K. Mandi Dalam'],
    imageAsset: 'assets/images/kost_room.jpg',
    description:
        'Hunian putri eksklusif bernuansa hangat di jantung Gubeng. Dekat Stasiun Gubeng, Kampus B UNAIR, dan RSUD Dr. Soetomo.',
  ),
  KostModel(
    id: 'k2',
    name: 'Kost ITS Harmony',
    type: KostType.campur,
    area: 'Sukolilo',
    cityRegion: 'Surabaya Timur',
    address: 'Jl. Keputih Tegal Timur No. 9, Sukolilo, Surabaya',
    landmarkNote: '4 menit ke Kampus ITS & Galaxy Mall',
    latitude: -7.2824,
    longitude: 112.7945,
    pricePerMonth: 1650000,
    rating: 4.8,
    reviewCount: 36,
    remainingRooms: 4,
    facilities: ['WiFi Cepat', 'AC', 'Parkir Mobil'],
    imageAsset: 'assets/images/kost_lounge.jpg',
    description:
        'Kost modern dengan ruang bersama nyaman dan akses super cepat menuju Kampus ITS Sukolilo serta kawasan kuliner Keputih.',
  ),
  KostModel(
    id: 'k3',
    name: 'Kost Ketintang Residence',
    type: KostType.putra,
    area: 'Ketintang',
    cityRegion: 'Surabaya Selatan',
    address: 'Jl. Ketintang Madya No. 42, Gayungan, Surabaya',
    landmarkNote: '3 menit ke UNESA & Telkom Univ Surabaya',
    latitude: -7.3137,
    longitude: 112.7290,
    pricePerMonth: 1250000,
    rating: 4.7,
    reviewCount: 29,
    remainingRooms: 3,
    facilities: ['WiFi Cepat', 'K. Mandi Dalam', 'Lemari Pakaian'],
    imageAsset: 'assets/images/kost_modern.jpg',
    description:
        'Pilihan favorit mahasiswa Ketintang dengan lingkungan tenang, keamanan 24 jam, dan parkir motor luas.',
  ),
  KostModel(
    id: 'k4',
    name: 'Kost Dharmahusada House',
    type: KostType.putri,
    area: 'Mulyorejo',
    cityRegion: 'Surabaya Timur',
    address: 'Jl. Dharmahusada Indah Timur No. 12, Mulyorejo, Surabaya',
    landmarkNote: '5 menit ke UNAIR Kampus C',
    latitude: -7.2698,
    longitude: 112.7675,
    pricePerMonth: 2150000,
    rating: 4.9,
    reviewCount: 52,
    remainingRooms: 1,
    facilities: ['WiFi Cepat', 'AC', 'K. Mandi Dalam', 'Kasur Queen'],
    imageAsset: 'assets/images/kost_room.jpg',
    description:
        'Kamar luas fully-furnished dengan pencahayaan alami dan akses langsung ke koridor Dharmahusada serta Galaxy Mall.',
  ),
  KostModel(
    id: 'k5',
    name: 'Kost Tegalsari Pavilion',
    type: KostType.putra,
    area: 'Tegalsari',
    cityRegion: 'Surabaya Pusat',
    address: 'Jl. Kedungsari No. 27, Tegalsari, Surabaya',
    landmarkNote: '7 menit ke Tunjungan Plaza',
    latitude: -7.2740,
    longitude: 112.7398,
    pricePerMonth: 1450000,
    rating: 4.7,
    reviewCount: 24,
    remainingRooms: 5,
    facilities: ['WiFi Cepat', 'AC', 'Lemari Pakaian'],
    imageAsset: 'assets/images/kost_modern.jpg',
    description:
        'Berlokasi strategis di pusat kota Surabaya, cocok untuk pekerja maupun mahasiswa yang beraktivitas di sekitar Tunjungan.',
  ),
  KostModel(
    id: 'k6',
    name: 'Kost Rungkut Madya',
    type: KostType.campur,
    area: 'Rungkut',
    cityRegion: 'Surabaya Timur',
    address: 'Jl. Rungkut Asri Tengah No. 15, Rungkut, Surabaya',
    landmarkNote: '5 menit ke UPN Veteran Jatim',
    latitude: -7.3208,
    longitude: 112.7712,
    pricePerMonth: 1150000,
    rating: 4.6,
    reviewCount: 19,
    remainingRooms: 6,
    facilities: ['WiFi Cepat', 'Parkir Mobil', 'Lemari Pakaian'],
    imageAsset: 'assets/images/kost_lounge.jpg',
    description:
        'Kost asri dengan halaman teduh dan akses mudah ke UPN Veteran Jatim, kawasan SIER, serta jalan MERR.',
  ),
  KostModel(
    id: 'k7',
    name: 'Kost Wonokromo Terrace',
    type: KostType.putri,
    area: 'Wonokromo',
    cityRegion: 'Surabaya Selatan',
    address: 'Jl. Diponegoro No. 104, Wonokromo, Surabaya',
    landmarkNote: '6 menit ke St. Wonokromo & KBS',
    latitude: -7.2983,
    longitude: 112.7368,
    pricePerMonth: 1550000,
    rating: 4.8,
    reviewCount: 31,
    remainingRooms: 2,
    facilities: ['WiFi Cepat', 'AC', 'Kasur Queen', 'K. Mandi Dalam'],
    imageAsset: 'assets/images/kost_room.jpg',
    description:
        'Kost nyaman dekat jalur utama Diponegoro–Darmo, hanya beberapa menit menuju Stasiun Wonokromo dan Kebun Binatang Surabaya.',
  ),
  KostModel(
    id: 'k8',
    name: 'Kost Wiyung Minimalis',
    type: KostType.putra,
    area: 'Wiyung',
    cityRegion: 'Surabaya Barat',
    address: 'Jl. Raya Menganti Babatan No. 33, Wiyung, Surabaya',
    landmarkNote: '8 menit ke Pakuwon Mall & Unesa Lidah',
    latitude: -7.3112,
    longitude: 112.6967,
    pricePerMonth: 950000,
    rating: 4.5,
    reviewCount: 15,
    remainingRooms: 4,
    facilities: ['WiFi Cepat', 'Parkir Mobil', 'Lemari Pakaian'],
    imageAsset: 'assets/images/kost_modern.jpg',
    description:
        'Hunian minimalis ekonomis di Surabaya Barat dengan akses cepat ke kawasan perbelanjaan Pakuwon Mall dan Unesa Lidah Wetan.',
  ),
];
