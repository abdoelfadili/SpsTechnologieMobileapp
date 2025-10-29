// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';

// class UserData {
//   final String nom;
//   final String prenom;
//   final String email;
//   final String tele;
//   final String cin;
//   final String adresse;
//   final String photo; // Add this line
//   final String usertype; // Add this line

//   UserData({
//     required this.nom,
//     required this.prenom,
//     required this.email,
//     required this.tele,
//     required this.cin,
//     required this.adresse,
//     required this.photo, // Update this line
//     required this.usertype, // Update this line
//   });

//   factory UserData.fromJson(Map<String, dynamic> json) {
//     return UserData(
//       nom: json['nom']?? '',
//       prenom: json['prenom']?? '', // Corrected typo
//       email: json['email']?? '',
//       tele: json['tele']?? '',
//       cin: json['cin']?? '',
//       adresse: json['adresse']?? '',
//       photo: json['photo']?? '', // Initialize with empty string if null
//       usertype: json['usertype']?? '', // Initialize with empty string if null
//     );
//   }
// }

// Future<UserData?> fetchUserData(String token) async {
//   final response = await http.get(
//     Uri.parse('http://192.168.137.1:8000/api/user'),
//     headers: {
//       'Accept': 'application/json',
//       'Authorization': 'Bearer $token',
//     },
//   );

//   if (response.statusCode == 200) {
//     if (response.body.isNotEmpty) {
//       var results = json.decode(response.body);
//       var userData = UserData.fromJson(results['user']); // Adjusted to match the new structure
//       return userData;
//     }
//   } else {
//     throw Exception('Failed to load user data');
//   }
//   return null;
// }

// class UserProfilePage extends StatefulWidget {
//   @override
//   _UserProfilePageState createState() => _UserProfilePageState();
// }

// class _UserProfilePageState extends State<UserProfilePage> {
//   late Future<UserData?> futureUserData;
//   String? token;

//   @override
//   void initState() {
//     super.initState();
//     loadToken();
//   }

//   Future<void> loadToken() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     token = prefs.getString('authToken');
//     setState(() {
//       futureUserData = fetchUserData(token!);
//     });
//   }

//   @override
// Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Profile'),
//         backgroundColor: Colors.blue,
//       ),
//       body: Center(
//         child: FutureBuilder<UserData?>(
//           future: futureUserData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return CircularProgressIndicator();
//             } else if (snapshot.hasError) {
//               return Text('Error: ${snapshot.error}');
//             } else if (snapshot.hasData) {
//               return Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: <Widget>[
//                   buildInfoCard(
//                     icon: Icons.person,
//                     label: 'Nom',
//                     value: '${snapshot.data?.nom ?? ''} ',
//                   ),
//                    buildInfoCard(
//                     icon: Icons.person,
//                     label: 'Prénom',
//                     value: '${snapshot.data?.prenom ?? ''}',
//                   ),
//                   buildInfoCard(
//                     icon: Icons.location_on,
//                     label: 'Address',
//                     value: '${snapshot.data?.adresse ?? ''}',
//                   ),
//                   buildInfoCard(
//                     icon: Icons.credit_card,
//                     label: 'CIN',
//                     value: '${snapshot.data?.cin ?? ''}',
//                   ),
//                   buildInfoCard(
//                     icon: Icons.email,
//                     label: 'Email',
//                     value: '${snapshot.data?.email ?? ''}',
//                   ),
//                   buildInfoCard(
//                     icon: Icons.phone,
//                     label: 'Téléphone',
//                     value: '${snapshot.data?.tele ?? ''}',
//                   ),
//                 ],
//               );
//             }
//             return Text('No data available');
//           },
//         ),
//       ),
//     );
//   }

//   Widget buildInfoCard({required IconData icon, required String label, required String value}) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
//       elevation: 5,
//       child: ListTile(
//         leading: Icon(icon),
//         title: Text(label),
//         subtitle: Text(value),
//       ),
//     );
//   }

// }

// void navigateToUserProfilePage(BuildContext context) {
//   Navigator.push(
//     context,
//     MaterialPageRoute(builder: (context) => UserProfilePage()),
//   );
// }
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Définition de la classe UserData
class UserData {
  final String nom;
  final String prenom;
  final String email;
  final String tele;
  final String cin;
  final String adresse;
  final String photo; // Add this line
  final String usertype; // Add this line

  UserData({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.tele,
    required this.cin,
    required this.adresse,
    required this.photo, // Update this line
    required this.usertype, // Update this line
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      nom: json['nom']?? '',
      prenom: json['prenom']?? '', // Corrected typo
      email: json['email']?? '',
      tele: json['tele']?? '',
      cin: json['cin']?? '',
      adresse: json['adresse']?? '',
      photo: json['photo']?? '', // Initialize with empty string if null
      usertype: json['usertype']?? '', // Initialize with empty string if null
    );
  }
}

// Fonction pour récupérer les données utilisateur
Future<UserData?> fetchUserData(String token) async {
  final response = await http.get(
    Uri.parse('http://192.168.137.1:8000/api/user'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    if (response.body.isNotEmpty) {
      var results = json.decode(response.body);
      var userData = UserData.fromJson(results['user']); // Adjusted to match the new structure
      return userData;
    }
  } else {
    throw Exception('Failed to load user data');
  }
  return null;
}

// Classe pour la page de profil utilisateur
class UserProfilePage extends StatefulWidget {
  @override
  _UserProfilePageState createState() => _UserProfilePageState();
}

// État de la page de profil utilisateur
class _UserProfilePageState extends State<UserProfilePage> {
  late Future<UserData?> futureUserData;
  String? token;

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  // Fonction pour charger le token
  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    setState(() {
      futureUserData = fetchUserData(token!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0), // Réduit l'espace autour du contenu
        child: Center(
          child: FutureBuilder<UserData?>(
            future: futureUserData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else if (snapshot.hasData) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    buildInfoCard(
                      icon: Icons.person,
                      label: 'Nom',
                      value: '${snapshot.data?.nom ?? ''} ',
                    ),
                    buildInfoCard(
                      icon: Icons.person,
                      label: 'Prénom',
                      value: '${snapshot.data?.prenom ?? ''}',
                    ),
                    buildInfoCard(
                      icon: Icons.location_on,
                      label: 'Address',
                      value: '${snapshot.data?.adresse ?? ''}',
                    ),
                    buildInfoCard(
                      icon: Icons.credit_card,
                      label: 'CIN',
                      value: '${snapshot.data?.cin ?? ''}',
                    ),
                    buildInfoCard(
                      icon: Icons.email,
                      label: 'Email',
                      value: '${snapshot.data?.email ?? ''}',
                    ),
                    buildInfoCard(
                      icon: Icons.phone,
                      label: 'Téléphone',
                      value: '${snapshot.data?.tele ?? ''}',
                    ),
                  ],
                );
              }
              return Text('No data available');
            },
          ),
        ),
      ),
    );
  }

  // Fonction pour construire une carte d'information
  Widget buildInfoCard({required IconData icon, required String label, required String value}) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      elevation: 5,
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}

// Fonction pour naviguer vers la page de profil utilisateur
void navigateToUserProfilePage(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => UserProfilePage()),
  );
}
