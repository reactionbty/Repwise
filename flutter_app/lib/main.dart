import 'package:flutter/material.dart';
import 'theme.dart';
import 'dashboard.dart';
import 'storage.dart';

Future<void> main() async {WidgetsFlutterBinding.ensureInitialized();String? saved;try{saved=await LocalStore.prefs.getString('repwise-theme');}catch(_){}runApp(RepwiseApp(initial:ThemeMode.values.firstWhere((m)=>m.name==saved,orElse:()=>ThemeMode.dark)));}
class RepwiseApp extends StatefulWidget {
  const RepwiseApp({super.key,required this.initial});
  final ThemeMode initial;
  @override
  State<RepwiseApp> createState() => _RepwiseAppState();
}
class _RepwiseAppState extends State<RepwiseApp> {
  late ThemeMode mode = widget.initial;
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
            onTap: () async {try{await LocalStore.prefs.setString('repwise-theme',option.name);if(!mounted)return;setState(() => mode = option);if(context.mounted)Navigator.pop(context);}catch(_){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not save theme')));}}),
      ])),
    ))),
  );
}
