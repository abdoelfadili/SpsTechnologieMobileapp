import 'package:flutter/material.dart';
import 'clients_tab.dart';
import 'orders_tab.dart';
import 'accueil.dart';
import 'connexion.dart';
void main() {
    runApp(MyApp());
}

class MyApp extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          
            title: 'My App',
            theme: ThemeData(
                primarySwatch: Colors.blue,
            ),
            home: Connexion(), // Utilisez Connexion comme page d'accueil
        );
    }
}
