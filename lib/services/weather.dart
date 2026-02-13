import 'package:clima/services/location.dart';
import 'package:clima/services/networking.dart';

const openMeteoForecastUrl = 'https://api.open-meteo.com/v1/forecast';
const openMeteoGeocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
const openMeteoReverseGeocodingUrl =
  'https://geocoding-api.open-meteo.com/v1/reverse';

class WeatherModel {
  Future<Map<String, dynamic>?> getCityWeather(String cityName) async {
    String encodedName = Uri.encodeComponent(cityName);
    NetworkHelper geocodingHelper = NetworkHelper(
      '$openMeteoGeocodingUrl?name=$encodedName&count=1&language=en&format=json',
    );

    var geoData = await geocodingHelper.getData();
    var results = geoData?['results'];
    if (results == null || results.isEmpty) {
      return null;
    }

    var firstResult = results[0];
    double latitude = (firstResult['latitude'] as num).toDouble();
    double longitude = (firstResult['longitude'] as num).toDouble();
    String resolvedName = firstResult['name'] ?? cityName;

    return _getWeatherByCoordinates(
      latitude: latitude,
      longitude: longitude,
      fallbackName: resolvedName,
    );
  }

  Future<Map<String, dynamic>?> getLocationWeather() async {
    Location location = Location();
    await location.getCurrentLocation();

    return _getWeatherByCoordinates(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  Future<Map<String, dynamic>?> _getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    String? fallbackName,
  }) async {
    NetworkHelper forecastHelper = NetworkHelper(
      '$openMeteoForecastUrl?latitude=$latitude&longitude=$longitude'
      '&current=temperature_2m,weathercode&temperature_unit=celsius',
    );

    var forecastData = await forecastHelper.getData();
    var current = forecastData?['current'];
    if (current == null) {
      return null;
    }

    String cityName = fallbackName ?? '';
    if (cityName.isEmpty) {
      NetworkHelper reverseHelper = NetworkHelper(
        '$openMeteoReverseGeocodingUrl?latitude=$latitude&longitude=$longitude'
        '&count=1&language=en&format=json',
      );
      var reverseData = await reverseHelper.getData();
      var reverseResults = reverseData?['results'];
      if (reverseResults != null && reverseResults.isNotEmpty) {
        cityName = reverseResults[0]['name'] ?? '';
      }
    }

    return {
      'temperature': current['temperature_2m'],
      'condition': current['weathercode'],
      'cityName': cityName,
    };
  }

  String getWeatherIcon(int condition) {
    if (condition == 0) {
      return '☀️';
    } else if (condition == 1 || condition == 2) {
      return '🌤';
    } else if (condition == 3) {
      return '☁️';
    } else if (condition == 45 || condition == 48) {
      return '🌫';
    } else if (condition >= 51 && condition <= 57) {
      return '🌦';
    } else if (condition >= 61 && condition <= 67) {
      return '🌩';
    } else if (condition >= 71 && condition <= 77) {
      return '☃️';
    } else if (condition >= 80 && condition <= 82) {
      return '☔️';
    } else if (condition == 85 || condition == 86) {
      return '🌨';
    } else if (condition == 95 || condition == 96 || condition == 99) {
      return '🌩';
    } else {
      return '🤷‍';
    }
  }

  String getMessage(int temp) {
    if (temp > 25) {
      return 'It\'s 🍦 time';
    } else if (temp > 20) {
      return 'Time for shorts and 👕';
    } else if (temp < 10) {
      return 'You\'ll need 🧣 and 🧤';
    } else {
      return 'Bring a 🧥 just in case';
    }
  }
}
