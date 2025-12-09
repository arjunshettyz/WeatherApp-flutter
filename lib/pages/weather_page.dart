import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weatherapp/models/weather_model.dart';
import 'package:weatherapp/service/weather_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {

  //api key 
  final TextEditingController _controller = TextEditingController();
  final _weatherService = WeatherService('3a89c0e76fce04afa2d0736dfdebc933');
  Weather? _weather;
  bool _isLoading = false;
  Set<String> _savedCities = {};

  // favorites
  void _toggleFavorite() {
    if (_weather != null) {
      setState(() {
        if (_savedCities.contains(_weather!.cityName)) {
          _savedCities.remove(_weather!.cityName);
        } else {
          _savedCities.add(_weather!.cityName);
        }
      });
      _saveFavorites();
    }
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedCities = prefs.getStringList('favorites')?.toSet() ?? {};
    });
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _savedCities.toList());
  }

  void _showFavorites() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade900.withOpacity(0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Saved Cities",
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: _savedCities.isEmpty
                  ? const Center(child: Text("No saved cities yet", style: TextStyle(color: Colors.white70)))
                  : ListView(
                      children: _savedCities.map((city) {
                        return ListTile(
                          title: Text(city.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 18)),
                          trailing: IconButton(
                            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white70),
                            onPressed: () {
                              Navigator.pop(context);
                              _fetchWeather(city);
                            },
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }


  //fetch weather
  _fetchWeather([String? city]) async{
    setState(() => _isLoading = true);
    //city
    try {
      if (city == null) {
        final position = await _weatherService.getCurrentPosition();
        final weather = await _weatherService.getWeatherByCoordinates(position.latitude, position.longitude);
        setState(() {
          _weather = weather;
          _isLoading = false;
        });
      } else {
        final weather = await _weatherService.getWeather(city);
        setState(() {
          _weather = weather;
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
    }
  }

  //init state
  @override
  void initState(){
    super.initState();
    _loadFavorites();
    _fetchWeather();
  }
  //weather animations
  String  getWeatherAnimation(String? mainCondition){
    if(mainCondition == null ) return 'assets/sunny.json';

    switch (mainCondition.toLowerCase()){
      case 'cloud':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/cloud.json';
      case 'rain':
      case 'dizzle':
      case 'shower rain':
         return 'assets/rain.json';
      case 'thunderstorm':
        return 'assets/thunder.json';
      case 'clear':
        return 'assets/sunny.json';
      default:
        return 'assets/sunny.json';

      
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple.shade800, Colors.deepPurple.shade300],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
             padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 25.0),
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search City...',
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: IconButton(
                        icon: const Icon(Icons.my_location, color: Colors.white),
                        onPressed: () {
                          _controller.clear();
                          _fetchWeather();
                        },
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () => _fetchWeather(_controller.text),
                      ),
                    ),
                    onSubmitted: (value) => _fetchWeather(value),
                  ),
                ),

                // Actions Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.list, color: Colors.white, size: 30),
                        onPressed: _showFavorites,
                      ),
                      IconButton(
                        icon: Icon(
                          _weather != null && _savedCities.contains(_weather!.cityName)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: _toggleFavorite,
                      ),
                    ],
                  ),
                ),

                // Weather Content
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 100.0),
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                else if (_weather != null)
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 500),
                    opacity: _isLoading ? 0.0 : 1.0,
                    child: Column(
                      children: [
                        //city name
                        const SizedBox(height: 10),
                        Text(
                          _weather!.cityName.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // animation
                        Lottie.asset(getWeatherAnimation(_weather!.mainCondition)),

                        //temp
                        Text(
                          '${_weather!.temperature.round()}°',
                          style: const TextStyle(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        //weather condition
                        Text(
                          _weather!.mainCondition,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Details Grid
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildDetailColumn("Humidity",
                                    "${_weather!.humidity.round()}%", Icons.water_drop),
                                Container(
                                    width: 1, height: 50, color: Colors.white30),
                                _buildDetailColumn("Wind",
                                    "${_weather!.windSpeed} m/s", Icons.air),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.only(top: 50.0),
                    child: Text("Enter a city to get weather", style: TextStyle(color: Colors.white70)),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }
}