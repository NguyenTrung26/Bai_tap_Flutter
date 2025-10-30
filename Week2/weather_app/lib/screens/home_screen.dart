import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Lấy vị trí hiện tại
      Position? position = await _locationService.getCurrentLocation();

      if (position == null) {
        setState(() {
          _error = 'Không thể lấy vị trí. Vui lòng bật GPS và cấp quyền.';
          _isLoading = false;
        });
        return;
      }

      // Lấy thông tin thời tiết
      WeatherModel? weather = await _weatherService.getWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _weather = weather;
        _isLoading = false;
        if (weather == null) {
          _error = 'Không thể lấy dữ liệu thời tiết';
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Đã xảy ra lỗi: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade400, Colors.blue.shade700],
          ),
        ),
        child: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SpinKitFadingCircle(color: Colors.white, size: 50.0),
            SizedBox(height: 20),
            Text(
              'Đang tải dữ liệu thời tiết...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 60),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchWeather,
              child: Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      );
    }

    if (_weather == null) {
      return Center(
        child: ElevatedButton(
          onPressed: _fetchWeather,
          child: Text('Lấy thời tiết'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchWeather,
      child: ListView(
        padding: EdgeInsets.all(20),
        children: [
          _buildHeader(),
          SizedBox(height: 30),
          _buildMainWeather(),
          SizedBox(height: 30),
          _buildWeatherDetails(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Dự báo thời tiết',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on, color: Colors.white70, size: 20),
            SizedBox(width: 5),
            Text(
              _weather!.cityName,
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMainWeather() {
    return Container(
      padding: EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Image.network(_weather!.getIconUrl(), width: 120, height: 120),
          Text(
            '${_weather!.temperature.round()}°C',
            style: TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _weather!.description,
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          SizedBox(height: 10),
          Text(
            'Cảm giác như ${_weather!.feelsLike.round()}°C',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDetails() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildDetailRow(
            Icons.air,
            'Tốc độ gió',
            '${_weather!.windSpeed} km/h',
          ),
          Divider(color: Colors.white30),
          _buildDetailRow(Icons.water_drop, 'Độ ẩm', '${_weather!.humidity}%'),
          Divider(color: Colors.white30),
          _buildDetailRow(
            Icons.visibility,
            'Tầm nhìn',
            '${(_weather!.visibility / 1000).toStringAsFixed(1)} km',
          ),
          Divider(color: Colors.white30),
          _buildDetailRow(Icons.speed, 'Áp suất', '${_weather!.pressure} mb'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
