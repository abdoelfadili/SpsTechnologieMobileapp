// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// // Importez le fichier de la page de connexion où vous définissez la classe de cette page
// import 'connexion.dart'; // Remplacez 'page_connexion.dart' par le chemin correct vers votre fichier de page de connexion

// class Inscription extends StatefulWidget {
//   @override
//   _InscriptionState createState() => _InscriptionState();
// }

// class _InscriptionState extends State<Inscription> {
//   final TextEditingController nomController = TextEditingController();
//   final TextEditingController prenomController = TextEditingController();
//   final TextEditingController cinController = TextEditingController();
//   final TextEditingController teleController = TextEditingController();
//   final TextEditingController adresseController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   bool isChecked = false;

//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

//   Future<void> _register(BuildContext context) async {
//     final Uri url = Uri.parse('http://192.168.137.1:8000/api/register');

//     final Map<String, dynamic> data = {
//       'nom': nomController.text,
//       'prenom': prenomController.text,
//       'cin': cinController.text,
//       'tele': teleController.text,
//       'adresse': adresseController.text,
//       'email': emailController.text,
//       'password': passwordController.text,
//       'usertype': isChecked ? 'L' : 'U', 
//     };

//     try {
//       final response = await http.post(
//         url,
//         headers: <String, String>{
//           'Content-Type': 'application/json; charset=UTF-8',
//         },
//         body: jsonEncode(data),
//       );

//       if (response.statusCode == 201) {
//         // Rediriger vers la page de connexion après une inscription réussie
//         Navigator.pop(context);
//       } else if (response.statusCode == 422) {
//         // Gérer les erreurs de validation des champs
//         final responseData = json.decode(response.body);
//         final errors = responseData['errors'];
//         // Afficher les messages d'erreur au format AlertDialog
//         showDialog(
//           context: context,
//           builder: (BuildContext context) {
//             return AlertDialog(
//               title: Text('Erreur de validation'),
//               content: Text(errors.toString()),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.of(context).pop();
//                   },
//                   child: Text('OK'),
//                 ),
//               ],
//             );
//           },
//         );
//       } else {
//         // Gérer les autres erreurs
//         showDialog(
//           context: context,
//           builder: (BuildContext context) {
//             return AlertDialog(
//               title: Text('Erreur'),
//               content: Text('Une erreur est survenue lors de l\'inscription.'),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.of(context).pop();
//                   },
//                   child: Text('OK'),
//                 ),
//               ],
//             );
//           },
//         );
//       }
//     } catch (error) {
//       // Gérer les erreurs de connexion ou autres exceptions
//       print('Erreur lors de l\'inscription : $error');
//       showDialog(
//         context: context,
//         builder: (BuildContext context) {
//           return AlertDialog(
//             title: Text('Erreur'),
//             content: Text('Une erreur est survenue: $error'),
//             actions: [
//               TextButton(
//                 onPressed: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: Text('OK'),
//               ),
//             ],
//           );
//         },
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Inscription'),
//         backgroundColor: const Color.fromARGB(255, 0, 108, 197),
//       ),
//       body: Stack(
//         children: [
//           // Image d'arrière-plan
//           Container(
//             decoration: BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage('assets/images/back.avif'), // Remplacez par le chemin de votre image de fond
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           // Contenu principal
//           SingleChildScrollView(
//             padding: EdgeInsets.all(16.0),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 70,
//                     backgroundImage: AssetImage('assets/images/register.jpg'), // Remplacez par le chemin de votre image d'avatar
//                   ),
//                   SizedBox(height: 24),
//                   Text(
//                     'Créer un compte',
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'Remplissez les champs ci-dessous pour créer un compte.',
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: Colors.grey[300],
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(height: 32),
//                   TextFormField(
//                     controller: nomController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre Nom';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Nom',
//                       prefixIcon: Icon(Icons.person),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: prenomController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre Prénom';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Prénom',
//                       prefixIcon: Icon(Icons.person),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: teleController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre Téléphone';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Téléphone',
//                       prefixIcon: Icon(Icons.phone),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: emailController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre email';
//                       }
//                       if (!RegExp(
//                         r'^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
//                       ).hasMatch(value)) {
//                         return 'Entrez une adresse e-mail valide';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Email',
//                       prefixIcon: Icon(Icons.email),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: adresseController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre adresse';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Adresse',
//                       prefixIcon: Icon(Icons.place),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: cinController,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre CIN';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'CIN',
//                       prefixIcon: Icon(Icons.credit_card),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   TextFormField(
//                     controller: passwordController,
//                     obscureText: true,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Entrez votre mot de passe';
//                       }
//                       return null;
//                     },
//                     decoration: InputDecoration(
//                       labelText: 'Mot de passe',
//                       prefixIcon: Icon(Icons.lock),
//                       filled: true,
//                       fillColor: Colors.white70,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(8),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   CheckboxListTile(
//                     title: Text("Livreur"),
//                     value: isChecked,
//                     onChanged: (bool? value) {
//                       setState(() {
//                         isChecked = value!;
//                       });
//                     },
//                     checkColor: Colors.white,
//                     activeColor: Colors.blue,
//                     contentPadding: EdgeInsets.symmetric(horizontal: 0),
//                   ),
//                   SizedBox(height: 25),
//                    SizedBox(
//                   width: double.infinity, // Ajuste la largeur du bouton pour qu'il corresponde à celle des inputs
//                   child: ElevatedButton(
//                     onPressed: () => _register(context),
//                     style: ElevatedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                       textStyle: TextStyle(fontSize: 16),
//                     ),
//                     child: Text('S\'inscrire'),
//                   ),
//                 ),
//                   SizedBox(height: 16),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       InkWell(
//                         onTap: () {
//                           // Naviguer vers la page de connexion
//                           Navigator.of(context).pop();
//                         },
//                         child: Text(
//                           'Je suis déjà inscrit',
//                           style: TextStyle(
//                             decoration: TextDecoration.underline,
//                             color: Colors.blue,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Importez le fichier de la page de connexion où vous définissez la classe de cette page
import 'connexion.dart'; // Remplacez 'connexion.dart' par le chemin correct vers votre fichier de page de connexion

class Inscription extends StatefulWidget {
  @override
  _InscriptionState createState() => _InscriptionState();
}

class _InscriptionState extends State<Inscription> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController cinController = TextEditingController();
  final TextEditingController teleController = TextEditingController();
  final TextEditingController adresseController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isChecked = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<void> _register(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Uri url = Uri.parse('http://192.168.137.1:8000/api/register');

    final Map<String, dynamic> data = {
      'nom': nomController.text,
      'prenom': prenomController.text,
      'cin': cinController.text,
      'tele': teleController.text,
      'adresse': adresseController.text,
      'email': emailController.text,
      'password': passwordController.text,
      'usertype': isChecked ? 'L' : 'U',
    };

    try {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 201) {
        // Rediriger vers la page de connexion après une inscription réussie
        Navigator.pop(context);
      } else if (response.statusCode == 422) {
        // Gérer les erreurs de validation des champs
        final responseData = json.decode(response.body);
        final errors = responseData['errors'];
        // Afficher les messages d'erreur au format AlertDialog
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Erreur de validation'),
              content: Text(errors.toString()),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        // Gérer les autres erreurs
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Erreur'),
              content: Text('Une erreur est survenue lors de l\'inscription.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (error) {
      // Gérer les erreurs de connexion ou autres exceptions
      print('Erreur lors de l\'inscription : $error');
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Erreur'),
            content: Text('Une erreur est survenue: $error'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Inscription'),
        backgroundColor: const Color.fromARGB(255, 0, 108, 197),
      ),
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
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 70,
                    backgroundImage: AssetImage('assets/images/register.jpg'), // Remplacez par le chemin de votre image d'avatar
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Créer un compte',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Remplissez les champs ci-dessous pour créer un compte.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[300],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32),
                  TextFormField(
                    controller: nomController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre Nom';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Nom',
                      prefixIcon: Icon(Icons.person),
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
                    controller: prenomController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre Prénom';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Prénom',
                      prefixIcon: Icon(Icons.person),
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
                    controller: teleController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre Téléphone';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Téléphone',
                      prefixIcon: Icon(Icons.phone),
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
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre email';
                      }
                      if (!RegExp(
                        r'^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                      ).hasMatch(value)) {
                        return 'Entrez une adresse e-mail valide';
                      }
                      return null;
                    },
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
                    controller: adresseController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre adresse';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Adresse',
                      prefixIcon: Icon(Icons.place),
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
                    controller: cinController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre CIN';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'CIN',
                      prefixIcon: Icon(Icons.credit_card),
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Entrez votre mot de passe';
                      }
                      return null;
                    },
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
                  CheckboxListTile(
                    title: Text("Livreur"),
                    value: isChecked,
                    onChanged: (bool? value) {
                      setState(() {
                        isChecked = value!;
                      });
                    },
                    checkColor: Colors.white,
                    activeColor: Colors.blue,
                    contentPadding: EdgeInsets.symmetric(horizontal: 0),
                  ),
                  SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity, // Ajuste la largeur du bouton pour qu'il corresponde à celle des inputs
                    child: ElevatedButton(
                      onPressed: () => _register(context),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        textStyle: TextStyle(fontSize: 16),
                      ),
                      child: Text('S\'inscrire'),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          // Naviguer vers la page de connexion
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Je suis déjà inscrit',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
