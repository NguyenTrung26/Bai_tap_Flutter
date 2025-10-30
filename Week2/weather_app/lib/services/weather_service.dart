import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../constants/api_constants.dart';

class WeatherService {
  // Lấy thông tin thời tiết theo tọa độ
  Future<WeatherModel?> getWeatherByCoordinates(double lat, double lon) async {
    try {
      final url = ApiConstants.weatherUrl(lat, lon);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        print('Lỗi API: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Lỗi khi gọi API: $e');
      return null;
    }
  }

  // Lấy thông tin thời tiết theo tên thành phố
  Future<WeatherModel?> getWeatherByCity(String cityName) async {
    try {
      final url =
          '${ApiConstants.baseUrl}/weather?q=$cityName&appid=${ApiConstants.apiKey}&units=metric&lang=vi';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        print('Lỗi API: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Lỗi khi gọi API: $e');
      return null;
    }
  }
}
