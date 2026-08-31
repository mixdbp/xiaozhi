import 'package:flutter/material.dart';
import 'package:opus_dart/opus_dart.dart';
import 'package:opus_flutter/opus_flutter.dart' as opus_flutter;
import 'screens/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initOpus(await opus_flutter.load());
  runApp(const LilyXiaozhiApp());
}

class LilyXiaozhiApp extends StatelessWidget {
  const LilyXiaozhiApp({super.key});
  @override Widget build(BuildContext context){
    const seed=Color(0xFF7C5CFF);
    return MaterialApp(debugShowCheckedModeBanner:false,title:'Lily Xiaozhi',themeMode:ThemeMode.dark,
      darkTheme:ThemeData(useMaterial3:true,brightness:Brightness.dark,scaffoldBackgroundColor:const Color(0xFF090B12),colorScheme:ColorScheme.fromSeed(seedColor:seed,brightness:Brightness.dark,surface:const Color(0xFF111522)),cardTheme:const CardThemeData(color:Color(0xE0131827),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.all(Radius.circular(24)))),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:const Color(0xFF151A29),border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none))),
      home:const HomeShell());
  }
}
