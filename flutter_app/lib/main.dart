import 'package:flutter/material.dart';
import 'theme.dart';

void main() => runApp(const RepwiseApp());

class RepwiseApp extends StatefulWidget {
  const RepwiseApp({super.key});
  @override
  State<RepwiseApp> createState() => _RepwiseAppState();
}

class _RepwiseAppState extends State<RepwiseApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Repwise',
    theme: RepwiseTheme.build(Brightness.light),
    darkTheme: RepwiseTheme.build(Brightness.dark),
    themeMode: mode,
    home: Builder(builder: (context) => Scaffold(
      appBar: AppBar(
        title: const Text('repwise.'),
        actions: [IconButton(
          tooltip: 'Appearance',
          icon: const Icon(Icons.contrast),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            builder: (context) => SafeArea(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ListTile(title: Text('Appearance')),
                for (final option in ThemeMode.values)
                  ListTile(
                    title: Text(option.name),
                    trailing: mode == option ? const Icon(Icons.check) : null,
                    onTap: () {
                      setState(() => mode = option);
                      Navigator.pop(context);
                    },
                  ),
              ],
            )),
          ),
        )],
      ),
      body: const SafeArea(child: Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.fitness_center, size: 48),
          SizedBox(height: 24),
          Text('Your training, simplified.', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Text('Flutter foundation. Workout data and dashboard migration are not yet implemented.', textAlign: TextAlign.center),
        ]),
      ))),
    )),
  );
}
