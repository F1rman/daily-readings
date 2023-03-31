import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:babstrap_settings_screen/babstrap_settings_screen.dart';

class FontsSettingsScreen extends StatefulWidget {
  const FontsSettingsScreen({Key? key}) : super(key: key);

  @override
  State<FontsSettingsScreen> createState() => _FontsSettingsScreenState();
}

class _FontsSettingsScreenState extends State<FontsSettingsScreen> {
  double _fontSize = 20;
  String _fontFamily = 'Roboto';

  List<String> fontFamilies = [
    'Roboto',
    'Montserrat',
    'Open Sans',
    'Lato',
    'Source Sans Pro',
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Font Selector',
      home: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.font_settings),
          centerTitle: true,
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 100,
              child: Center(
                child: Text(
                  'Change font size',
                  style: TextStyle(fontSize: _fontSize, fontFamily: _fontFamily),
                ),
              ),
            ),
            SliderTheme(
              data: const SliderThemeData(
                valueIndicatorColor: Colors.blue,
                valueIndicatorTextStyle: TextStyle(color: Colors.white),
                valueIndicatorShape: RoundSliderThumbShape(enabledThumbRadius: 10),
              ),
              child: Slider(
                value: _fontSize,
                min: 10,
                max: 50,
                onChanged: (double value) {
                  setState(() {
                    _fontSize = value;
                  });
                },
                label: 'Font Size: ${_fontSize.toInt()}',
                divisions: 40,

              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Font Size: ${_fontSize.toInt()}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            const Text('Change font type'),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: _fontFamily,
              onChanged: (String? value) {
                setState(() {
                  _fontFamily = value!;
                });
              },
              items: fontFamilies.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}