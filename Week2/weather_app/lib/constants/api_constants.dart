class ApiConstants {
  static const String apiKey = 'c5d03a881b1a7ac21729c3e77fc6064d';
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  static String weatherUrl(double lat, double lon) {
    return '$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=vi';
  }

  static String forecastUrl(double lat, double lon) {
    return '$baseUrl/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=vi';
  }
}
