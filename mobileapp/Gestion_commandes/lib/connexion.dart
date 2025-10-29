// import 'package:flutter/material.dart';
// import 'package:frontend/LivraisonCommande2.dart';
// import 'package:frontend/dashboardLivreur.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dashboard.dart';
// import 'accueil.dart';
// import 'inscription.dart';

// class Connexion extends StatelessWidget {
//   // Définition des contrôleurs de texte pour les champs email et mot de passe
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();

//   // Fonction pour stocker le jeton d'authentification
//   Future<void> storeAuthToken(String token) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     await prefs.setString('authToken', token);
//   }

//   // Fonction pour l'authentification
//   Future<void> authentifier(BuildContext context) async {
//     final url = 'http://192.168.137.1:8000/api/login';

//     final data = {
//       'email': emailController.text,
//       'password': passwordController.text,
//     };

//     final response = await http.post(
//       Uri.parse(url),
//       body: json.encode(data),
//       headers: {
//         'Content-Type': 'application/json',
//       },
//     );

//     if (response.statusCode == 200) {
//       final responseBody = json.decode(response.body);
//       if (responseBody['status'] == 1 && responseBody.containsKey('token')) {
//         final token = responseBody['token'];
//         String usertype = responseBody['user']['usertype'];
//         print(usertype);
//         // Stocke le jeton et redirige vers l'interface appropriée
//         await storeAuthToken(token);

//         if (usertype == 'L') {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => DashboardLivreurPage()),
//           );
//         } else {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => DashboardPage()),
//           );
//         }
//       } else {
//         // Affiche un message d'erreur si la réponse ne contient pas de jeton
//         _showErrorDialog(context, 'Échec de la connexion. Vérifiez vos identifiants.');
//       }
//     } else {
//       // Affiche un message d'erreur si la réponse n'est pas 200
//       _showErrorDialog(context, 'Échec de la connexion. Vérifiez vos identifiants.');
//     }
//   }

//  void _showErrorDialog(BuildContext context, String message) {
//   showGeneralDialog(
//     context: context,
//     pageBuilder: (context, animation, secondaryAnimation) {
//       final theme = Theme.of(context);
//       return AnimatedBuilder(
//         animation: animation,
//         builder: (context, child) {
//           return Opacity(
//             opacity: animation.value,
//             child: child,
//           );
//         },
//         child: AlertDialog(
//           title: Text('Erreur'),
//           content: Text(message),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text('OK'),
//             ),
//           ],
//         ),
//       );
//     },
//     transitionBuilder: (context, animation, secondaryAnimation, child) {
//       final begin = Offset(0.0, 1.0);
//       final end = Offset.zero;
//       final curve = Curves.ease;

//       var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

//       return SlideTransition(
//         position: animation.drive(tween),
//         child: child,
//       );
//     },
//     transitionDuration: Duration(milliseconds: 300),
//   );
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Image d'arrière-plan
         
//           // Contenu principal
//           SingleChildScrollView(
//             padding: EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 SizedBox(height: 50),
//                 CircleAvatar(
//                   radius: 50,
//                   backgroundImage: AssetImage('assets/images/Avatar.png'), // Remplacez par le chemin de votre image d'avatar
//                 ),
//                 SizedBox(height: 24),
//                 Text(
//                   'Bienvenue!',
//                   style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color.fromARGB(218, 0, 0, 0)),
//                 ),
//                 SizedBox(height: 16),
//                 Text(
//                   'Connectez-vous pour accéder à votre compte et profiter de nos services.',
//                   style: TextStyle(fontSize: 16, color: Color.fromARGB(124, 121, 92, 92)),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 32),
//                 TextFormField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email',
//                     prefixIcon: Icon(Icons.email),
//                     filled: true,
//                     fillColor: Colors.grey[200],
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 TextFormField(
//                   controller: passwordController,
//                   obscureText: true,
//                   decoration: InputDecoration(
//                     labelText: 'Mot de passe',
//                     prefixIcon: Icon(Icons.lock),
//                     filled: true,
//                     fillColor: Colors.grey[200],
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 SizedBox(
//                   width: double.infinity, // Ajuste la largeur du bouton pour qu'il corresponde à celle des inputs
//                   child: ElevatedButton(
//                     onPressed: () => authentifier(context),
//                     style: ElevatedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                       textStyle: TextStyle(fontSize: 16),
//                     ),
//                     child: Text('Connexion'),
//                   ),
//                 ),
//                 SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text('Pas encore de compte?', style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0))),
//                     SizedBox(width: 8),
//                     InkWell(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (context) => Inscription()),
//                         );
//                       },
//                       child: Text(
//                         'Inscription',
//                         style: TextStyle(fontSize: 16, color: Colors.blue),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:frontend/LivraisonCommande2.dart';
import 'package:frontend/dashboardLivreur.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard.dart';
import 'accueil.dart';
import 'inscription.dart';

class Connexion extends StatelessWidget {
  // Définition des contrôleurs de texte pour les champs email et mot de passe
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Fonction pour stocker le jeton d'authentification
  Future<void> storeAuthToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('authToken', token);
  }

  // Fonction pour l'authentification
  Future<void> authentifier(BuildContext context) async {
    final url = 'http://192.168.137.1:8000/api/login';

    final data = {
      'email': emailController.text,
      'password': passwordController.text,
    };

    final response = await http.post(
      Uri.parse(url),
      body: json.encode(data),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final responseBody = json.decode(response.body);
      if (responseBody['status'] == 1 && responseBody.containsKey('token')) {
        final token = responseBody['token'];
        String usertype = responseBody['user']['usertype'];
        print(usertype);
        // Stocke le jeton et redirige vers l'interface appropriée
        await storeAuthToken(token);

        if (usertype == 'L') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardLivreurPage()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DashboardPage()),
          );
        }
      } else {
        // Affiche un message d'erreur si la réponse ne contient pas de jeton
        _showErrorDialog(context, 'Échec de la connexion. Vérifiez vos identifiants.');
      }
    } else {
      // Affiche un message d'erreur si la réponse n'est pas 200
      _showErrorDialog(context, 'Échec de la connexion. Vérifiez vos identifiants.');
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showGeneralDialog(
      context: context,
      pageBuilder: (context, animation, secondaryAnimation) {
        final theme = Theme.of(context);
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Opacity(
              opacity: animation.value,
              child: child,
            );
          },
          child: AlertDialog(
            title: Text('Erreur'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final begin = Offset(0.0, 1.0);
        final end = Offset.zero;
        final curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Image d'arrière-plan
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/back.avif'), // Remplacez par le chemin de votre image de fond
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Contenu principal
          SingleChildScrollView(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(height: 80),
                CircleAvatar(
                  radius: 70,
                  backgroundImage: AssetImage('assets/images/Avatar.png'), // Remplacez par le chemin de votre image d'avatar
                ),
                SizedBox(height: 24),
                Text(
                  'Bienvenue!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 16),
                Text(
                  'Connectez-vous pour accéder à votre compte et profiter de nos services.',
                  style: TextStyle(fontSize: 18, color: Colors.grey[300]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 32),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    filled: true,
                    fillColor: Colors.white70,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.white70,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity, // Ajuste la largeur du bouton pour qu'il corresponde à celle des inputs
                  child: ElevatedButton(
                    onPressed: () => authentifier(context),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                    child: Text('Connexion'),
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Pas encore de compte?', style: TextStyle(color: Colors.white)),
                    SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Inscription()),
                        );
                      },
                      child: Text(
                        'Inscription',
                        style: TextStyle(fontSize: 16, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

