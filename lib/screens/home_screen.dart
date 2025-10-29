import 'package:flutter/material.dart';
import 'package:flutter_weely_goal/widgets/weather_card.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';
import 'package:lottie/lottie.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: themeProvider.toggleTheme,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                hintText: 'Enter city name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (_cityController.text.isNotEmpty) {
                  weatherProvider.fetchWeather(_cityController.text);
                }
              },
              child: const Text('Get Weather'),
            ),
            Consumer<WeatherProvider>(
              builder: (context, provider, child) {
                if (provider.recentCities.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      'Recent Searches:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: provider.recentCities
                          .map(
                            (city) => ActionChip(
                              label: Text(city),
                              onPressed: () {
                                _cityController.text = city;
                                provider.fetchWeather(city);
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: provider.clearHistory,
                        icon: const Icon(Icons.delete_forever, size: 18),
                        label: const Text('Clear'),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (_cityController.text.isNotEmpty) {
                    await weatherProvider.fetchWeather(_cityController.text);
                  }
                },
                child: Center(
                  child: weatherProvider.isLoading
                      ? Lottie.asset('assets/lottie/loading.json', height: 150)
                      : weatherProvider.error != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/lottie/error.json',
                              height: 150,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              weatherProvider.error!,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                          ],
                        )
                      : weatherProvider.weather != null
                      ? WeatherCard(weather: weatherProvider.weather!)
                      : const Text(
                          'Search for a city to see weather 🌤️',
                          textAlign: TextAlign.center,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
