import 'dart:math';

class WeatherModel {
  final String cityName;
  final double temperature;
  final String condition;
  final String description;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final int visibility;
  final String icon;
  final String? country; // Thêm quốc gia
  final double? lat; // Thêm latitude
  final double? lon; // Thêm longitude

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.description,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibility,
    required this.icon,
    this.country,
    this.lat,
    this.lon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    // Lấy tên thành phố, nếu là tên lạ thì thử lấy từ sys.country
    String cityName = json['name'];
    String? country = json['sys']['country'];

    // Nếu tên thành phố là tên lạ (ấp, xã...) và là VN, đổi thành tên tỉnh/thành
    if (country == 'VN' && cityName.length < 8) {
      // Map các tọa độ gần với tên thành phố lớn
      double lat = json['coord']['lat'];
      double lon = json['coord']['lon'];
      cityName = _getVietnameseCityName(lat, lon) ?? cityName;
    }

    return WeatherModel(
      cityName: cityName,
      temperature: json['main']['temp'].toDouble(),
      condition: json['weather'][0]['main'],
      description: json['weather'][0]['description'],
      feelsLike: json['main']['feels_like'].toDouble(),
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
      pressure: json['main']['pressure'],
      visibility: json['visibility'],
      icon: json['weather'][0]['icon'],
      country: country,
      lat: json['coord']['lat'],
      lon: json['coord']['lon'],
    );
  }

  // Hàm map tọa độ sang tên thành phố Việt Nam
  static String? _getVietnameseCityName(double lat, double lon) {
    // Danh sách các thành phố lớn VN với tọa độ xấp xỉ
    final cities = [
      {'name': 'Hà Nội', 'lat': 21.0285, 'lon': 105.8542},
      {'name': 'Hồ Chí Minh', 'lat': 10.8231, 'lon': 106.6297},
      {'name': 'Đà Nẵng', 'lat': 16.0544, 'lon': 108.2022},
      {'name': 'Hải Phòng', 'lat': 20.8449, 'lon': 106.6881},
      {'name': 'Cần Thơ', 'lat': 10.0452, 'lon': 105.7469},
      {'name': 'Huế', 'lat': 16.4637, 'lon': 107.5909},
      {'name': 'Nha Trang', 'lat': 12.2388, 'lon': 109.1967},
      {'name': 'Vũng Tàu', 'lat': 10.3460, 'lon': 107.0843},
      {'name': 'Đà Lạt', 'lat': 11.9404, 'lon': 108.4583},
      {'name': 'Quy Nhơn', 'lat': 13.7830, 'lon': 109.2194},
    ];

    // Tìm thành phố gần nhất (trong bán kính 50km)
    double minDistance = double.infinity;
    String? nearestCity;

    for (var city in cities) {
      double distance = _calculateDistance(
        lat,
        lon,
        city['lat'] as double,
        city['lon'] as double,
      );

      if (distance < minDistance && distance < 50) {
        minDistance = distance;
        nearestCity = city['name'] as String;
      }
    }

    return nearestCity;
  }

  // Tính khoảng cách giữa 2 điểm (công thức Haversine đơn giản)

  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km
    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a =
        pow(sin(dLat / 2), 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * pow(sin(dLon / 2), 2);

    double c = 2 * asin(sqrt(a));
    return earthRadius * c;
  }

  static double _toRadians(double degree) {
    return degree * pi / 180;
  }

  String getIconUrl() {
    return 'https://openweathermap.org/img/wn/$icon@2x.png';
  }
}
