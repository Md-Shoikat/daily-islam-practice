/// Offline list of Bangladesh division cities for prayer-time calculation.
/// Coordinates are city centres (decimal degrees).
class City {
  const City(this.id, this.name, this.latitude, this.longitude);

  final String id;
  final String name;
  final double latitude;
  final double longitude;
}

const String defaultCityId = 'dhaka';

const List<City> cities = [
  City('dhaka', 'ঢাকা', 23.8103, 90.4125),
  City('chattogram', 'চট্টগ্রাম', 22.3569, 91.7832),
  City('rajshahi', 'রাজশাহী', 24.3745, 88.6042),
  City('khulna', 'খুলনা', 22.8456, 89.5403),
  City('barishal', 'বরিশাল', 22.7010, 90.3535),
  City('sylhet', 'সিলেট', 24.8949, 91.8687),
  City('rangpur', 'রংপুর', 25.7439, 89.2752),
  City('mymensingh', 'ময়মনসিংহ', 24.7471, 90.4203),
];

City cityById(String? id) =>
    cities.firstWhere((c) => c.id == id, orElse: () => cities.first);

/// All cities are in Bangladesh, so one fixed time zone is correct.
const String appTimeZone = 'Asia/Dhaka';
