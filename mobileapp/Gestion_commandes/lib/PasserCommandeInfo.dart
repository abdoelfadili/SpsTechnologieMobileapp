//   import 'dart:async';
//   import 'dart:convert';
// import 'dart:js_interop';
//   import 'dart:ui';
//   import 'package:flutter/material.dart';
// import 'package:frontend/accueil.dart';
//   import 'package:http/http.dart' as http;
//   import 'package:shared_preferences/shared_preferences.dart';
//   import 'package:intl/intl.dart';
//   import 'panier_tab.dart';
//   class Order {
//     final int id;
//     final String reference;
//     final String dateCommande;
//     final String dateSaisis;
//     final String paymentMode;
//     final String status;
//     final Client client;

//     Order({
//       required this.id,
//       required this.reference,
//       required this.dateCommande,
//       required this.dateSaisis,
//       required this.paymentMode,
//       required this.status,
//       required this.client,
//     });

//     factory Order.fromJson(Map<String, dynamic> json) {
//       return Order(
//         id: json['id'] ?? 0,
//         reference: json['reference'] ?? '',
//         dateCommande: json['dateCommande'] ?? '',
//         dateSaisis: json['dateSaisis'] ?? '',
//         paymentMode: json['paymentMode'] ?? '',
//         status: json['status'] ?? '',
//         client: Client.fromJson(json['client'] ?? {}),
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'reference': reference,
//         'dateCommande': dateCommande,
//         'dateSaisis': dateSaisis,
//         'paymentMode': paymentMode,
//         'status': status,
//         'client': client.toJson(),
//       };
//     }
//   }

//   class Client {
//     final int id;
//     final String raison_sociale;

//     Client({
//       required this.id,
//       required this.raison_sociale,
//     });

//     factory Client.fromJson(Map<String, dynamic> json) {
//       return Client(
//         id: json['id'] ?? 0,
//         raison_sociale: json['raison_sociale'] ?? '',
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'raison_sociale': raison_sociale,
//       };
//     }
//   }

//   class Product {
//     final int id;
//     final String codeProduit;
//     final String designation;
//     int quantite;
//     String? prixVente;
//     final String produitUrl;
//     final Category category;
//     final Calibre calibre;

//     Product({
//       required this.id,
//       required this.codeProduit,
//       required this.designation,
//       required this.quantite,
//       required this.prixVente,
//       required this.category,
//       required this.calibre,
//       required this.produitUrl
//     });

//     factory Product.fromJson(Map<String, dynamic> json) {
//       return Product(
//         id: json['id'] ?? 0,
//         codeProduit: json['codeProduit'] ?? '',
//         designation: json['designation'] ?? '',
//         quantite: json['quantite'] ?? 0,
//         produitUrl: json['image_produit'] ?? '',
//         prixVente: (json['prix_vente']),
//         category: Category.fromJson(json['category'] ?? {}),
//         calibre: Calibre.fromJson(json['calibre'] ?? {}),
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'codeProduit': codeProduit,
//         'designation': designation,
//         'image_produit': produitUrl,
//         'quantite': quantite,
//         'prix_vente': prixVente,
//         'category': category.toJson(),
//         'calibre': calibre.toJson(),
//       };
//     }
//   }

//   class Category {
//     final int id;
//     final String categorie;
//     final String image_categorie;

//     Category({
//       required this.id,
//       required this.categorie,
//       required this.image_categorie,
//   });

//     factory Category.fromJson(Map<String, dynamic> json) {
//       return Category(
//         id: json['id'] ?? 0,
//         categorie: json['categorie'] ?? '',
//         image_categorie: json['image_categorie'] ?? '',
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'categorie': categorie,
//         'image_categorie': image_categorie,
//       };
//     }
//   }

//   class Calibre {
//     final int id;
//     final String calibre;

//     Calibre({
//       required this.id,
//       required this.calibre,
//     });

//     factory Calibre.fromJson(Map<String, dynamic> json) {
//       return Calibre(
//         id: json['id'] ?? 0,
//         calibre: json['calibre'] ?? '',
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'calibre': calibre,
//       };
//     }
//   }

//   class OrderLigne {
//     final int id;
//     final Product produit;
//     final Order commande;
//     final int quantite;
//     final int prix_unitaire;

//     OrderLigne({
//       required this.id,
//       required this.produit,
//       required this.commande,
//       required this.quantite,
//       required this.prix_unitaire,
//     });

//     factory OrderLigne.fromJson(Map<String, dynamic> json) {
//       return OrderLigne(
//         id: json['id'] ?? 0,
//         produit: Product.fromJson(json['produit'] ?? {}),
//         commande: Order.fromJson(json['commande'] ?? {}),
//         quantite: json['quantite'] ?? 0,
//         prix_unitaire: json['prixUnitaire'] ?? 0,
//       );
//     }

//     Map<String, dynamic> toJson() {
//       return {
//         'id': id,
//         'produit': produit.toJson(),
//         'commande': commande.toJson(),
//         'quantite': quantite,
//         'prix-unitaire': prix_unitaire,
//       };
//     }
//   }
//   class PasserCommandeInfo extends StatelessWidget {
 
//     @override
//     Widget build(BuildContext context) {
//       return MaterialApp(
//         home: Scaffold(
//           appBar: AppBar(
//             leading: BackButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//             ),
//             title: Text(
//           'Passer commande',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//         ),

//         backgroundColor: Colors.blue,
//           ),
  
//           body: PlaceOrderInfoForm(),
          

//         ),
      
//       );
//     }
  
//   }

//   class PlaceOrderInfoForm extends StatefulWidget {
//     @override
//     _PlaceOrderInfoFormState createState() => _PlaceOrderInfoFormState();
//   }

//   class _PlaceOrderInfoFormState extends State<PlaceOrderInfoForm> {
    
//     final _formKey = GlobalKey<FormState>();
//      DateTime? _dateCommande;
//     String? _paymentMode;
//     int? _client;
//     Category? _category;
//     int? selectedClient;
//     List<Product> _products = [];
//     String? token;
//     List<Client> _clients = [];
//     int? selectedCategory;
//     List<Category> _categories = [];
//     List<Order> _orders = [];
//     int commande_id = 0;
//     Product? selectedProduct; // Add selectedProduct variable
// DateTime selectedDate = DateTime.now();




//     @override
//     void initState() {
//       super.initState();
//       loadToken();
//     }

//     Future<void> loadToken() async {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       token = prefs.getString('authToken');
//       fetchCategories();
//       fetchClients();
//       _loadProductsByCategory(null);
//       // addToCart(null);
//     }

//     Future<void> fetchCategories() async {
//       if (token == null) {
//         print('Token non trouvé.');
//         return;
//       }

//       try {
//         final response = await http.get(
//           Uri.parse('http://192.168.137.1:8000/api/categories'),
//             headers: {
//               'Authorization': 'Bearer $token',   
//               'content-type': 'multipart/form-data',
//             },

//         );

//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           if (data!= null && data['categorie']!= null) {
//             setState(() {
//               _categories = (data['categorie'] as List).map((json) => Category.fromJson(json)).toList();
//             });
//             print('Catégories chargées avec succès.');
//           }
//         } else {
//           print('Échec lors du chargement des catégories : ${response.body}');
//         }
//       } catch (e) {
//         print('Erreur lors de la récupération des catégories : $e');
//       }
//     }

//     Future<void> fetchClients() async {
//       if (token == null) {
//         print('Token non trouvé client.');
//         return;
//       } else {
//         print('Token trouvé client.');
//       }

//       try {
//         final response = await http.get(
//           Uri.parse('http://192.168.137.1:8000/api/clients'),
//           headers: {
//             'Accept': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//         );

//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           if (data['client'] != null) {
//             setState(() {
//               _clients = (data['client'] as List).map((json) => Client.fromJson(json)).toList();
//             });
//             print('Clients chargées avec succès.');
//             print(_clients);
//           }
//         } else {
//           print('Échec lors du chargement des clients : ${response.body}');
//         }
//       } catch (e) {
//         print('Erreur lors de la récupération des clients : $e');
//       }
//     }

//     Future<void> _loadProductsByCategory(int? category_id) async {
//       if (category_id != null) {
//         final response = await http.get(
//           Uri.parse('http://192.168.137.1:8000/api/produits/categorie_id/$category_id'),
//           headers: {
//             'Accept': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//         );

//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           if (data['produit'] != null) {
//             setState(() {
//               _products = (data['produit'] as List).map((json) => Product.fromJson(json)).toList();
//             });
//             print('Produits chargés avec succès.');
//           } else {
//             throw Exception('Aucune donnée de produits trouvée.');
//           }
//         } else {
//           throw Exception('Échec lors du chargement des produits : ${response.body}');
//         }
//       }
//     }

//   Future<void> addToCart(int? productId) async {
//     try {
//       final response = await http.post(
//         Uri.parse('http://192.168.137.1:8000/api/produit/panier/add/$productId'),
//         headers: {
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );

//       if (response.statusCode != 200) {
//         throw Exception('Failed to add product to cart');
//       }
//     } catch (e) {
//       print('Erreur lors de l\'ajout de produit au panier : $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur lors de l\'ajout de produit au panier.')),
//       );
//       rethrow;
//     }
//   }

//   Future<void> addOrder(int? Clientid, String dateCommande, String modePayement) async {
//     try {
//       if (token == null) {
//         throw Exception('Token non trouvé.');
//       }

//       final response = await http.post(
//         Uri.parse('http://192.168.137.1:8000/api/commandes'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode({
//           'client_id': Clientid,
//           'dateCommande': dateCommande,
//           'mode_payement': modePayement,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final newOrderData = jsonDecode(response.body);
//         final newOrderId = newOrderData['commande']['id'];
//         setState(() {
//           _orders.add(Order.fromJson(newOrderData['commande']));
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Commande ajoutée avec succès.')),
//         );
//         commande_id =newOrderId;

//         if (selectedProduct != null) {
//           final confirm = await _confirmAdd();
//           if (confirm ??false) {
//             // await addToCart(selectedProduct!.id); // Call addToCart with the selectedProduct's id
//             await _addLigneCommande(commande_id, selectedProduct!);
//           }
//         }
//       } else {
//         print('Échec lors du chargement des commandes : ${response.body}');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Échec de l\'ajout de la commande.')),
//         );
//         throw Exception('Échec de l\'ajout de la commande.');
//       }
//     } catch (e) {
//       print('Erreur lors de l\'ajout de la commande : $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur lors de l\'ajout de la commande.')),
//       );
//       rethrow;
//     }
//   }


//     Future<void> _addLigneCommande(int commandeId, Product product) async {
//       try {
//         if (token == null || product == null) {
//           throw Exception('Token or product is missing.');
//         }

//         final response = await http.post(
//           Uri.parse('http://192.168.137.1:8000/api/ligneCommande'),
//           headers: {
//             'Content-Type': 'application/json',
//             'Authorization': 'Bearer $token',
//           },
//           body: jsonEncode({
            
//             'produit_id': product.id,
//             'commande_id': commandeId,
//             'prix_unitaire': product.prixVente,
//           }),
//         );

//         if (response.statusCode == 200) {
//           final newLigneCommandeData = jsonDecode(response.body);
//           setState(() {
//             _orders.add(Order.fromJson(newLigneCommandeData['ligneCommande']));
//           });
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Ligne de commande ajoutée avec succès.')),
//           );
//         } else {
//           print('Échec de l\'ajout de la ligne de commande : ${response.body}');
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Échec de l\'ajout de la ligne de commande.')),
//           );
//           throw Exception('Échec de l\'ajout de la ligne de commande.');
//         }
//       } catch (e) {
//         print('Erreur lors de l\'ajout de la ligne de commande : $e');
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur lors de l\'ajout de la ligne de commande.')),
//         );
//         rethrow;
//       }
//     }

//     Future<bool?> _confirmAdd() async {
//       return await showDialog<bool>(
//         context: context,
//         builder: (context) {
//           return AlertDialog(
//             title: Text('Confirmer l\'ajout '),
//             content: Text('Voulez-vous vraiment ajouter?'),
//             actions: [
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context, false);
//                 },
//                 child: Text('Non'),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(context, true);
//                 },
//                 child: Text('Oui'),
//               ),
//             ],
//           );
//         },
//       );
//     }
//  @override
// Widget build(BuildContext context) {
//   final TextEditingController dateCommandeController = TextEditingController();
//   final TextEditingController modePayementController = TextEditingController();
//   DateTime selectedDate = DateTime.now();
//   String _formatDate(DateTime date) {
//     return DateFormat('yyyy-MM-dd').format(date);
//   }
//   dateCommandeController.text = _formatDate(DateTime.now());

//   Future<DateTime?> _selectDate(BuildContext context, TextEditingController controller) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2015, 8),
//       lastDate: DateTime(2101),
//     );

//     // if (picked != null) {
//     //   return _formatDate(picked);
//     // } else {
//     //   return ''; // Return an empty string if no date is selected
//     // }
//   }

//   return 
// Column(
//   crossAxisAlignment: CrossAxisAlignment.start,
//   children: [
//      SizedBox(height: 16),
//     Text(
//       'Veuillez remplir les informations suivantes :',
//       style: TextStyle(
      
//                   fontSize: 16,
//                   color: Colors.grey[600],
//                 ),
//                 textAlign: TextAlign.center,
//     ),
//     SizedBox(height: 16),
//     Form(
//       key: _formKey,
//       child: Container(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // Utilisez un Card pour l'élévation et la bordure
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               child: TextFormField(
//                 controller: dateCommandeController,
//                 decoration: InputDecoration(
//                   labelText: 'Date de commande',
//                   prefixIcon: Icon(Icons.calendar_today),
//                   border: InputBorder.none, // Supprimer la bordure
//                   filled: true,
//                   fillColor: Colors.blue[50],
//                 ),
//                 onTap: () async {
//                   final DateTime? dateCommande = await _selectDate(context, dateCommandeController);

//                   if (dateCommande != null) {
//                     setState(() {
//                       selectedDate = dateCommande;
//                       dateCommandeController.text = selectedDate.toString();
//                     });
//                   }
//                 },
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Date de commande requise';
//                   }
//                   return null;
//                 },
//               ),
//             ),
//             SizedBox(height: 16),
//             // Utilisez un Card pour l'élévation et la bordure
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               child: DropdownButtonFormField<String>(
//                 decoration: InputDecoration(
//                   labelText: 'Mode de paiement',
//                   prefixIcon: Icon(Icons.payment),
//                   border: InputBorder.none, // Supprimer la bordure
//                   filled: true,
//                   fillColor: Colors.blue[50],
//                 ),
//                 value: _paymentMode,
//                 onChanged: (value) {
//                   setState(() {
//                     _paymentMode = value;
//                   });
//                 },
//                 items: ['Espèce', 'TPE', 'Chèque']
//                     .map((mode) => DropdownMenuItem<String>(
//                           value: mode,
//                           child: Text(mode),
//                         ))
//                     .toList(),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Mode de paiement requis';
//                   }
//                   return null;
//                 },
//               ),
//             ),
//             SizedBox(height: 16),
//             // Utilisez un Card pour l'élévation et la bordure
//             Card(
//               elevation: 4,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               child: DropdownButtonFormField<int>(
//                 decoration: InputDecoration(
//                   labelText: 'Client',
//                   prefixIcon: Icon(Icons.person),
//                   border: InputBorder.none, // Supprimer la bordure
//                   filled: true,
//                   fillColor: Colors.blue[50],
//                 ),
//                 value: selectedClient,
//                 items: _clients.map((client) {
//                   return DropdownMenuItem<int>(
//                     value: client.id,
//                     child: Text(client.raison_sociale),
//                   );
//                 }).toList(),
//                 onChanged: (int? newValue) {
//                   setState(() {
//                     selectedClient = newValue;
//                   });
//                 },
//                 validator: (value) {
//                   if (value == null || value == 0) {
//                     return 'Client requis';
//                   }
//                   return null;
//                 },
//               ),
//             ),
         
//             SizedBox(height: 32),
//             ElevatedButton(
//               onPressed: () {
//                 if (_formKey.currentState!.validate()) {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => Accueil(
//                         selectedClient: selectedClient,
//                         dateCommande: dateCommandeController.text,
//                         paymentMode: _paymentMode ?? '',
//                       ),
//                     ),
//                   );
//                 }
//               },
//               child: Text('Confirmer les données'),
//             ),
//           ],
//         ),
//       ),
//     ),
//   ],
// );

  
// }
 
//   }
