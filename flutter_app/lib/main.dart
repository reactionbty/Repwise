import 'package:flutter/material.dart';
import 'theme.dart';
import 'dashboard.dart';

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
    home: Builder(builder: (context) => Dashboard(onSettings: () => showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const ListTile(title: Text('Appearance')),
        for (final option in ThemeMode.values)
          ListTile(title: Text(option.name), trailing: mode == option ? const Icon(Icons.check) : null,
            onTap: () {setState(() => mode = option); Navigator.pop(context);}),
      ])),
    ))),
  );
}
