// import 'package:flutter/material.dart';
// import 'package:frontend/OrderDetail.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:intl/intl.dart';
// import 'package:frontend/Profile.dart';

// class LivraisonsTab extends StatefulWidget {
//   @override
//   _LivraisonsTabState createState() => _LivraisonsTabState();
// }

// class _LivraisonsTabState extends State<LivraisonsTab> {
//   DateTime selectedDate = DateTime.now();
//   List<Livraison> _livraisons = [];
//   List<Order> _commandes = [];
//   bool _isLoading = true;
//   String? token;
//   List<Client> _clients = [];

//   @override
//   void initState() {
//     super.initState();
//     loadToken();
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }

//   Future<void> loadToken() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     token = prefs.getString('authToken');
//     await fetchLivraisons();
//     await fetchClients();
//   }


// Future<void> addCurrentdate(int? id) async {
//   try {
//     if (token == null) {
//       throw Exception('Token non trouvé.');
//     }

//     final response = await http.put(
//       Uri.parse('http://192.168.137.1:8000/api/livraisons/currentdate/$id'),
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//     );

//     print('Response status: ${response.statusCode}');
//     print('Response body: ${response.body}');

//     if (response.statusCode == 200) {
//       if (response.body.isNotEmpty) {
//         final updatedLivraisonData = jsonDecode(response.body);
//         setState(() {
//           final livraisonsIndex = _livraisons.indexWhere((livraison) => livraison.id == id);
//           if (livraisonsIndex != -1) {
//             _livraisons[livraisonsIndex] = Livraison.fromJson(updatedLivraisonData['livraison']);
//           }
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Mis à jour avec succès la date.')),
//         );
//       } else {
//         print('Empty response body');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Mis à jour avec succès la date, mais le corps de la réponse est vide.')),
//         );
//       }
//     } else {
//       print('Échec de la mise à jour : ${response.body}');
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   SnackBar(content: Text('Échec de la mise à jour de la date.')),
//       // );
//     }
//   } catch (e) {
//     print('Erreur lors de la mise à jour de la date: $e');
//     // ScaffoldMessenger.of(context).showSnackBar(
//     //   SnackBar(content: Text('Erreur lors de la mise à jour de la date.')),
//     // );
//   }
// }


// Future<void> updateCommande(int? id, String status) async {
//   try {
//     if (token == null) {
//       throw Exception('Token non trouvé uc.');
//     }

//     final response = await http.put(
//       Uri.parse('http://192.168.137.1:8000/api/commandes/status/$id'),
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode({
//         'status': status,
//       }),
//     );

//     if (response.statusCode == 200) {
//       final updatedcommandeData = jsonDecode(response.body);
//       setState(() {
//         final commandesIndex = _commandes.indexWhere((commandes) => commandes.id == id);
//         if (commandesIndex != -1) {
//           _commandes[commandesIndex] = Order.fromJson(updatedcommandeData['commande']);
//         }
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('mis à jour avec succès.')),
//       );
//     } else {
//       print('Échec de la mise à jour  : ${response.body}');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Échec de la mise à jour .')),
//       );
//     }
//   } catch (e) {
//     print('Erreur lors de la mise à jour du commande : $e');
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Erreur lors de la mise à jour du .')),
//     );
//   }
// }


//   Future<void> fetchClients() async {
//     if (token == null) {
//       print('Token non trouvé client.');
//       return;
//     }

//     try {
//       final response = await http.get(
//         Uri.parse('http://192.168.137.1:8000/api/clients'),
//         headers: {
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         if (data != null && data['client'] != null) {
//           setState(() {
//             _clients = (data['client'] as List).map((json) => Client.fromJson(json)).toList();
//           });
//           print('Clients chargées avec succès.');
//           print(_clients);
//         }
//       } else {
//         print('Échec lors du chargement des clients : ${response.body}');
//       }
//     } catch (e) {
//       print('Erreur lors de la récupération des clients : $e');
//     }
//   }

//   Future<void> fetchLivraisons() async {
//     if (token == null) {
//       print('Token non trouvé.');
//       setState(() {
//         _isLoading = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur d\'authentification. Veuillez vous connecter.')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final List<Livraison> fetchedLivraisons = await fetchLivraisonsFromApi(_formatDate(selectedDate));
//       setState(() {
//         _livraisons = fetchedLivraisons;
//         _isLoading = false;
//       });
//     } catch (e) {
//       print('Erreur lors de la récupération  : $e');
//       setState(() {
//         _isLoading = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur lors de la récupération ')),
//       );
//     }
//   }

//   Future<List<Livraison>> fetchLivraisonsFromApi(String date) async {
//     if (token == null) {
//       throw Exception('Token non trouvé.');
//     }

//     final response = await http.get(
//       Uri.parse('http://192.168.137.1:8000/api/livraisons/date/$date'),
//       headers: {
//         'Accept': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       if (data != null && data['livraison'] != null) {
//         final List<Livraison> livraisons = [];
//         for (final json in data['livraison']) {
//           try {
//             final clientData = json['client'];
//             final client = Client.fromJson(clientData);
            
//             final livraison = Livraison.fromJson(json);
//             livraisons.add(livraison);
//           } catch (e) {
//             print('Erreur lors du traitement de la commande : $e');
//             final clientData = json['client'];
//             final client = Client.fromJson(clientData);
//             final livraison = Livraison.fromJson(json);
//             livraisons.add(livraison);
//           }
//         }
//         return livraisons;
//       } else {
//         throw Exception('Aucune donnée de livraisons trouvée.');
//       }
//     } else {
//       throw Exception('Échec lors du chargement des livraisons : ${response.body}');
//     }
//   }

//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: selectedDate,
//       firstDate: DateTime(2015, 8),
//       lastDate: DateTime(2101),
//     );

//     if (picked != null && picked != selectedDate) {
//       setState(() {
//         selectedDate = picked;
//       });
//       await fetchLivraisons();
//     }
//   }

//   String _formatDate(DateTime date) {
//     return DateFormat('yyyy-MM-dd').format(date);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
// appBar: AppBar(

//         //  leading: null,
//         title: Text('Commandes à livrer'),
//         backgroundColor: Colors.blue, 
//         // automaticallyImplyLeading: false,

//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15),
//                   side: BorderSide(color: Colors.grey.shade300, width: 1), // Ajoutez une bordure si souhaité

//                   ),
                  
//                   child: ListTile(
//                     leading: Icon(Icons.calendar_today,
//                     color: Theme.of(context).primaryColor,
//                     size: 24,
//                     ),
//                     title: Text(
//                       'Date de commande: ${_formatDate(selectedDate)}',
//                       style: TextStyle(fontSize: 16),
//                     ),
//                     onTap: () async {
//                       await _selectDate(context);
//                     },
//                   ),
//                 ),
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: _livraisons.length,
//                     itemBuilder: (context, index) {
//                       final Livraison livraison = _livraisons[index];
//                       return Card(
//                         margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                         elevation: 4,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
                        
//                          color: livraison.commande.getBackgroundColor(),
//                         child: ListTile(
//                           leading: CircleAvatar(
//                             backgroundColor: Colors.blue
//                             ,
//                             child: Icon(
//                               Icons.receipt,
//                               color: Colors.white,
//                               size: 24,
//                             ),
//                           ),
//                           title: Text(
//                             'Client: ${livraison.client.raisonSociale}',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black,
//                             ),
//                           ),
                          
//                           subtitle: 
    
//      Column(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//     Text(
//       'Numéro BL: ${livraison.reference}',
//       style: TextStyle(
//         fontSize: 14,
//         color: Colors.black,
//       ),
//     ),
//     Text(
//       'Status: ${livraison.commande.status}',
//       style: TextStyle(
//         fontSize: 14,
//         color: Colors.black,
//       ),
//     ),
//   ],
// ),
//                      trailing: Row(
//                     mainAxisSize: MainAxisSize.min,

              
// children: [
//                             IconButton(
//                               icon: Icon(Icons.check, color: Colors.green),
//                               onPressed: () {
//                                 setState(() {
//                                   livraison.commande.status = 'Livré';
//                                 });
//                                 updateCommande(livraison.commande.id, 'Livré');
//                                 addCurrentdate(livraison.id);
//                               },
//                             ),
//                             IconButton(
//                               icon: Icon(Icons.close, color: Colors.red),
//                               onPressed: () {
//                                 setState(() {
//                                   livraison.commande.status = 'Annulé';
//                                 });
//                                 updateCommande(livraison.commande.id, 'Annulé');
//                                 addCurrentdate(livraison.id);
//                               },
//                             ),
//                             // IconButton(
//                             //   icon: Icon(Icons.remove_red_eye_outlined),
//                             //   onPressed: () {

//                             //   },
//                             // ),
                          
//                           ],
//                   ),
//                         ),
                        
                        
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }
   
// }



// class Livraison {
//   final int id;
//   final String reference;
//   final DateTime date;
//   final Order commande;
//   final Client client;
//   final String status;
  

//   Livraison({
//     required this.id,
//     required this.reference,
//     required this.date,
//     required this.commande,
//     required this.client,
//     required this.status,
    
//   });

//   factory Livraison.fromJson(Map<String, dynamic> json) {
//     return Livraison(
//       id: json['id'],
//       reference: json['reference'] ?? '',
//       date: DateTime.parse(json['date'] ?? ''),
//       commande: Order.fromJson(json['commande']),
//       client: Client.fromJson(json['client']),
//       status: json['status'] ?? '',
//     );
//   }
// }

// class Order {
//   final int id;
//   final String reference;
//   final String dateCommande;
//   final String datePreparationCommande;
//   final String modePayement;
//    String status;

//   Order({
//     required this.id,
//     required this.reference,
//     required this.dateCommande,
//     required this.datePreparationCommande,
//     required this.modePayement,
//     required this.status,
//   });

//   factory Order.fromJson(Map<String, dynamic> json) {
//     return Order(
//       id: json['id'],
//       reference: json['reference'] ?? '',
//       dateCommande: json['dateCommande'] ?? '',
//       datePreparationCommande: json['datePreparationCommande'] ?? '',
//       modePayement: json['mode_payement'] ?? '',
//       status: json['status'] ?? '',
//     );
//   }
//   Color getBackgroundColor() {
//     switch (status) {
//       case 'Livré':
//         return Colors.green[100]!;
//       case 'Annulé':
//         return Colors.red[100]!;
//       case 'en cours':
//         return Colors.white;
//       default:
//         return Colors.white;
//     }
//   }
// }




// class Client {
//   final int id;
//   final String codeClient;
//   final String raisonSociale;
//   final String adresse;

//   Client({
//     required this.id,
//     required this.codeClient,
//     required this.raisonSociale,
//     required this.adresse,
//   });

//   factory Client.fromJson(Map<String, dynamic> json) {
//     return Client(
//       id: json['id'],
//       codeClient: json['CodeClient'] ?? '',
//       raisonSociale: json['raison_sociale'] ?? '',
//       adresse: json['adresse'] ?? '',
//     );
//   }
// }

