class WeatherForecastDay {
  final String day;
  final String condition;
  final int high;
  final int low;
  final String icon;

  const WeatherForecastDay({
    required this.day,
    required this.condition,
    required this.high,
    required this.low,
    required this.icon,
  });
}

class WeatherAlert {
  final String title;
  final String level;
  final String message;

  const WeatherAlert({
    required this.title,
    required this.level,
    required this.message,
  });
}

class WeatherAdvisory {
  final String title;
  final String detail;

  const WeatherAdvisory({
    required this.title,
    required this.detail,
  });
}

class WeatherDemoData {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double rainfall;
  final int rainProbability;
  final double windSpeed;
  final String windDirection;
  final String sunrise;
  final String sunset;
  final String condition;
  final List<WeatherForecastDay> forecast;
  final List<WeatherAlert> alerts;

  const WeatherDemoData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.rainfall,
    required this.rainProbability,
    required this.windSpeed,
    required this.windDirection,
    required this.sunrise,
    required this.sunset,
    required this.condition,
    required this.forecast,
    required this.alerts,
  });
}

class WeatherService {
  static WeatherDemoData demoWeather() {
    return const WeatherDemoData(
      temperature: 31.2,
      feelsLike: 34.1,
      humidity: 68,
      rainfall: 12.4,
      rainProbability: 68,
      windSpeed: 18.5,
      windDirection: 'SW',
      sunrise: '05:58 AM',
      sunset: '06:52 PM',
      condition: 'Partly cloudy',
      forecast: [
        WeatherForecastDay(
          day: 'Mon',
          condition: 'Sunny',
          high: 34,
          low: 26,
          icon: '☀️',
        ),
        WeatherForecastDay(
          day: 'Tue',
          condition: 'Rain',
          high: 29,
          low: 24,
          icon: '🌧️',
        ),
        WeatherForecastDay(
          day: 'Wed',
          condition: 'Cloudy',
          high: 30,
          low: 25,
          icon: '⛅',
        ),
        WeatherForecastDay(
          day: 'Thu',
          condition: 'Windy',
          high: 33,
          low: 25,
          icon: '💨',
        ),
        WeatherForecastDay(
          day: 'Fri',
          condition: 'Storm',
          high: 28,
          low: 23,
          icon: '⛈️',
        ),
        WeatherForecastDay(
          day: 'Sat',
          condition: 'Sunny',
          high: 35,
          low: 27,
          icon: '☀️',
        ),
        WeatherForecastDay(
          day: 'Sun',
          condition: 'Clear',
          high: 36,
          low: 28,
          icon: '🌤️',
        ),
      ],
      alerts: [
        WeatherAlert(
          title: 'Rain warning',
          level: 'Moderate',
          message: 'Heavy rainfall expected in the next 12 hours. Delay irrigation if field soil is already saturated.',
        ),
        WeatherAlert(
          title: 'Heat stress',
          level: 'Watch',
          message: 'High day temperatures may affect young crops. Use mulching and schedule watering in cooler hours.',
        ),
      ],
    );
  }

  static List<WeatherAdvisory> demoAdvisories() {
    return const [
      WeatherAdvisory(
        title: 'Irrigation suggestion',
        detail: 'Provide early morning watering for wheat and paddy fields to reduce evapotranspiration stress.',
      ),
      WeatherAdvisory(
        title: 'Rain warning',
        detail: 'Avoid spraying pesticides before rainfall as runoff may reduce effectiveness and affect nearby crops.',
      ),
      WeatherAdvisory(
        title: 'Extreme heat warning',
        detail: 'Protect seedlings and young saplings with shade nets and maintain soil moisture during the hottest hours.',
      ),
      WeatherAdvisory(
        title: 'Suitable farming activity',
        detail: 'This is a good window for transplanting hardy crops and checking drainage in low-lying fields.',
      ),
    ];
  }
}
