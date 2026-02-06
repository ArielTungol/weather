import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(CupertinoApp(
    debugShowCheckedModeBanner: false,
    home: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Map<String, dynamic> weatherData = {};
  List<Map<String, dynamic>> forecastData = [];
  String city = "Arayat";
  String temp = "";
  String weatherCondition = "";
  String humidity = "";
  String windSpeed = "";
  IconData weatherIcon = CupertinoIcons.cloud_bolt;
  bool useCelsius = true;

  String gifUrl = "https://i.giphy.com/media/l0HlN8tXWjUvK4uKs/giphy.gif";

  Future<void> getWeatherData() async {
    String link =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=0e141d3690c149747eec8591200d5157";

    final uri = link;
    final response = await http.get(Uri.parse(uri));
    weatherData = jsonDecode(response.body);
    if (weatherData["cod"] == 200) {
      setState(() {
        double tempKelvin = weatherData["main"]["temp"];
        temp = useCelsius
            ? (tempKelvin - 273.15).toStringAsFixed(0)
            : (tempKelvin * 9/5 - 459.67).toStringAsFixed(0);
        humidity = (weatherData["main"]["humidity"]).toString();
        weatherCondition = weatherData["weather"][0]["main"];
        windSpeed = (weatherData["wind"]["speed"]).toString();

        if (weatherCondition == "Clouds") {
          weatherIcon = CupertinoIcons.cloud;
          gifUrl = "https://media0.giphy.com/media/v1.Y2lkPTZjMDliOTUyZGtya2o2Nzh2NnAzbmsxOWV4MXgwMXRxNHhibHkydWQycXczNnU0ZiZlcD12MV9naWZzX3NlYXJjaCZjdT1n/0Styincf6K2tvfjb5Q/200w.gif";
        } else if (weatherCondition == "Rain") {
          weatherIcon = CupertinoIcons.cloud_drizzle;
          gifUrl = "https://media3.giphy.com/media/tnPxFTth7qoDiw1rnm/giphy.gif";
        } else if (weatherCondition == "Clear") {
          weatherIcon = CupertinoIcons.sun_max;
          gifUrl = "https://media.tenor.com/yw1DWqXPXHAAAAAM/what-a-sunny-day.gif";
        } else if (weatherCondition == "Snow") {
          weatherIcon = CupertinoIcons.snow;
          gifUrl = "https://media.tenor.com/3RDSUDifYtQAAAAM/snowing.gif";
        } else if (weatherCondition == "Thunderstorm") {
          weatherIcon = CupertinoIcons.cloud_bolt;
          gifUrl = "https://media.tenor.com/uToSLPDUN44AAAAM/lightning-nature.gif";
        } else if (weatherCondition == "Drizzle") {
          weatherIcon = CupertinoIcons.cloud_drizzle_fill;
          gifUrl = "https://64.media.tumblr.com/8701186168513af2fe1054bf8c230fef/tumblr_nsm2v5xGaq1uckjo7o1_540.gif";
        } else if (weatherCondition == "Mist" ||
            weatherCondition == "Fog" ||
            weatherCondition == "Haze") {
          weatherIcon = CupertinoIcons.cloud_fog;
          gifUrl = "https://www.sandcem.com/uploads/1/4/5/6/14568844/3687085_orig.gif";
        } else {
          weatherIcon = CupertinoIcons.cloud;
          gifUrl = "https://i.giphy.com/media/l0HlN8tXWjUvK4uKs/giphy.gif";
        }
      });

      await getForecastData();

      print("Weather data loaded successfully for $city");
    } else {
      setState(() {
        temp = "";
        forecastData = [];
      });
      showCupertinoDialog(
          context: context,
          builder: (context) {
            return CupertinoAlertDialog(
              title: Text("Error"),
              content: Text("Invalid City"),
              actions: [
                CupertinoButton(
                    child: Text("Close"),
                    onPressed: () {
                      Navigator.pop(context);
                    })
              ],
            );
          });
    }
  }

  Future<void> getForecastData() async {
    try {
      String units = useCelsius ? "metric" : "imperial";
      String link =
          "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=0e141d3690c149747eec8591200d5157&units=$units";

      final response = await http.get(Uri.parse(link));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> forecastList = data['list'] ?? [];

        List<Map<String, dynamic>> dailyForecasts = [];
        Set<String> processedDays = {};

        for (var forecast in forecastList) {
          DateTime date = DateTime.fromMillisecondsSinceEpoch(forecast['dt'] * 1000);
          String dayKey = "${date.year}-${date.month}-${date.day}";

          if (date.hour >= 11 && date.hour <= 13 && !processedDays.contains(dayKey)) {
            dailyForecasts.add({
              'date': date,
              'temp_min': forecast['main']['temp_min'],
              'temp_max': forecast['main']['temp_max'],
              'weather': forecast['weather'][0]['main'],
            });
            processedDays.add(dayKey);

            if (dailyForecasts.length >= 7) break;
          }
        }

        setState(() {
          forecastData = dailyForecasts;
        });
      } else {
        setState(() {
          forecastData = [];
        });
      }
    } catch (e) {
      print("Error fetching forecast: $e");
      setState(() {
        forecastData = [];
      });
    }
  }

  String _convertTemp(double tempValue) {
    if (useCelsius) {
      return tempValue.toStringAsFixed(0);
    } else {
      return tempValue.toStringAsFixed(0);
    }
  }

  String _getTempSymbol() {
    return useCelsius ? '°C' : '°F';
  }

  @override
  void initState() {
    super.initState();
    getWeatherData();
  }

  bool darkMode = true;

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: darkMode ? Brightness.dark : Brightness.light,
        primaryColor: CupertinoColors.systemBlue,
      ),
      home: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(items: [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.settings),
            label: "Settings",
          ),
        ]),
        tabBuilder: (context, index) {
          if (index == 0) {
            return CupertinoPageScaffold(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      gifUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: CupertinoColors.systemGrey,
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: CupertinoColors.systemGrey,
                          child: Center(
                            child: Icon(
                              CupertinoIcons.exclamationmark_triangle,
                              color: CupertinoColors.white,
                              size: 50,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Positioned.fill(
                    child: Container(
                      color: CupertinoColors.black.withOpacity(0.4),
                    ),
                  ),

                  Center(
                    child: (temp == "")
                        ? Center(
                      child: CupertinoActivityIndicator(),
                    )
                        : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 20),
                        Text(
                          '$city',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 28,
                            color: CupertinoColors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          '$temp${_getTempSymbol()}',
                          style: TextStyle(
                            fontWeight: FontWeight.w100,
                            fontSize: 26,
                            color: CupertinoColors.white,
                          ),
                        ),
                        SizedBox(height: 15),
                        Icon(
                          weatherIcon,
                          size: 60,
                          color: CupertinoColors.white,
                        ),
                        SizedBox(height: 10),
                        Text(
                          '$weatherCondition',
                          style: TextStyle(
                            fontWeight: FontWeight.w100,
                            fontSize: 20,
                            color: CupertinoColors.white,
                          ),
                        ),
                        SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              "Humidity: $humidity%",
                              style: TextStyle(
                                fontSize: 12,
                                color: CupertinoColors.white,
                              ),
                            ),
                            Text(
                              "Wind: $windSpeed ${useCelsius ? 'm/s' : 'mph'}",
                              style: TextStyle(
                                fontSize: 12,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 25),

                        Container(
                          width: MediaQuery.of(context).size.width * 0.85,
                          padding: EdgeInsets.all(12),
                          margin: EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: CupertinoColors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: CupertinoColors.white.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "5-DAYS FORECAST",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.white,
                                ),
                              ),
                              SizedBox(height: 12),

                              ..._getForecastRows(),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            return CupertinoPageScaffold(
              child: ListView(
                children: [
                  CupertinoListSection.insetGrouped(
                    children: [
                      CupertinoListTile(
                        leading: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: CupertinoColors.systemBlue,
                          ),
                          child: Icon(
                            CupertinoIcons.moon_fill,
                            size: 20,
                            color: CupertinoColors.white,
                          ),
                        ),
                        title: Text("Dark Mode"),
                        trailing: CupertinoSwitch(
                          value: darkMode,
                          onChanged: (value) {
                            setState(() {
                              darkMode = value;
                            });
                          },
                        ),
                      ),
                      CupertinoListTile(
                        leading: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: CupertinoColors.systemGreen,
                          ),
                          child: Icon(
                            CupertinoIcons.location_fill,
                            size: 20,
                            color: CupertinoColors.white,
                          ),
                        ),
                        title: Text("Location"),
                        trailing: CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: Row(
                            children: [
                              Text("$city"),
                              Icon(CupertinoIcons.chevron_forward),
                            ],
                          ),
                          onPressed: () {
                            showCupertinoDialog(
                              context: context,
                              builder: (context) {
                                TextEditingController _city =
                                TextEditingController(text: city);
                                return CupertinoAlertDialog(
                                  title: Text("City"),
                                  content: CupertinoTextField(
                                    controller: _city,
                                  ),
                                  actions: [
                                    CupertinoButton(
                                      child: Text("Save"),
                                      onPressed: () {
                                        setState(() {
                                          city = _city.text;
                                          temp = "";
                                          forecastData = [];
                                        });
                                        getWeatherData();
                                        Navigator.pop(context);
                                      },
                                    ),
                                    CupertinoButton(
                                      child: Text("Close"),
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                      CupertinoListTile(
                        leading: Container(
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: CupertinoColors.systemPurple,
                          ),
                          child: Icon(
                            CupertinoIcons.thermometer,
                            size: 20,
                            color: CupertinoColors.white,
                          ),
                        ),
                        title: Text("Fahrenheit / Celsius"),
                        trailing: CupertinoSwitch(
                          value: useCelsius,
                          onChanged: (value) {
                            setState(() {
                              useCelsius = value;
                              getWeatherData();
                            });
                          },
                          activeColor: CupertinoColors.systemBlue,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      useCelsius
                          ? "Currently showing temperatures in Celsius (°C)"
                          : "Currently showing temperatures in Fahrenheit (°F)",
                      style: TextStyle(
                        fontSize: 12,
                        color: CupertinoColors.systemGrey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  List<Widget> _getForecastRows() {
    List<Widget> rows = [];

    List<String> dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    if (forecastData != null && forecastData.isNotEmpty) {
      forecastData.sort((a, b) => a['date'].compareTo(b['date']));

      for (int i = 0; i < forecastData.length && i < 7; i++) {
        var forecast = forecastData[i];
        DateTime date = forecast['date'];
        String dayName = dayNames[date.weekday - 1];
        String lowTemp = "${forecast['temp_min'].toStringAsFixed(0)}${_getTempSymbol()}";
        String highTemp = "${forecast['temp_max'].toStringAsFixed(0)}${_getTempSymbol()}";

        bool showBorder = i < forecastData.length - 1 && i < 6;
        rows.add(_buildForecastRow(
          dayName,
          lowTemp,
          highTemp,
          showBorder,
        ));
      }
    } else {
      for (int i = 0; i < 7; i++) {
        String dayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][i];
        bool showBorder = i < 6;
        rows.add(_buildForecastRow(
          dayName,
          '--${_getTempSymbol()}',
          '--${_getTempSymbol()}',
          showBorder,
        ));
      }
    }

    return rows;
  }

  Widget _buildForecastRow(String day, String lowTemp, String highTemp, bool showBorder) {
    String lowTempClean = lowTemp.replaceAll('°C', '').replaceAll('°F', '').replaceAll('--', '0');
    String highTempClean = highTemp.replaceAll('°C', '').replaceAll('°F', '').replaceAll('--', '0');

    int highTempValue = int.tryParse(highTempClean) ?? 0;
    int lowTempValue = int.tryParse(lowTempClean) ?? 0;
    int avgTemp = (highTempValue + lowTempValue) ~/ 2;

    double heatLevel;
    if (useCelsius) {
      heatLevel = ((avgTemp - 15) / 15).clamp(0.0, 1.0);
    } else {
      heatLevel = ((avgTemp - 59) / 27).clamp(0.0, 1.0);
    }

    Color heatColor;
    if (heatLevel < 0.33) {
      heatColor = CupertinoColors.systemBlue;
    } else if (heatLevel < 0.66) {
      heatColor = CupertinoColors.systemYellow;
    } else {
      heatColor = CupertinoColors.systemRed;
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      decoration: showBorder
          ? BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: CupertinoColors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
      )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 80,
            child: Text(
              day,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.white,
              ),
            ),
          ),

          Row(
            children: [
              Container(
                width: 35,
                alignment: Alignment.centerRight,
                child: Text(
                  lowTemp,
                  style: TextStyle(
                    fontSize: 12,
                    color: CupertinoColors.white.withOpacity(0.7),
                  ),
                ),
              ),
              SizedBox(width: 12),

              Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: heatColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              SizedBox(width: 12),

              Text(
                highTemp,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}