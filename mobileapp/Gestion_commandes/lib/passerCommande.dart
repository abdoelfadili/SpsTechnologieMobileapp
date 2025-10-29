
import 'dart:async';
import 'dart:convert';
  import 'dart:ui';
  import 'package:flutter/material.dart';
import 'package:frontend/accueil.dart';
  import 'package:http/http.dart' as http;
  import 'package:shared_preferences/shared_preferences.dart';
  import 'package:intl/intl.dart';
  import 'panier_tab.dart';
  import 'package:frontend/accueil.dart';
  import 'package:frontend/accueilInfo.dart';

  class Order {
    final int id;
    final String reference;
    final String dateCommande;
    final String dateSaisis;
    final String paymentMode;
    final String status;
    final Client client;

    Order({
      required this.id,
      required this.reference,
      required this.dateCommande,
      required this.dateSaisis,
      required this.paymentMode,
      required this.status,
      required this.client,
    });

    factory Order.fromJson(Map<String, dynamic> json) {
      return Order(
        id: json['id'] ?? 0,
        reference: json['reference'] ?? '',
        dateCommande: json['dateCommande'] ?? '',
        dateSaisis: json['dateSaisis'] ?? '',
        paymentMode: json['paymentMode'] ?? '',
        status: json['status'] ?? '',
        client: Client.fromJson(json['client'] ?? {}),
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'reference': reference,
        'dateCommande': dateCommande,
        'dateSaisis': dateSaisis,
        'paymentMode': paymentMode,
        'status': status,
        'client': client.toJson(),
      };
    }
  }

  class Client {
    final int id;
    final String raison_sociale;

    Client({
      required this.id,
      required this.raison_sociale,
    });

    factory Client.fromJson(Map<String, dynamic> json) {
      return Client(
        id: json['id'] ?? 0,
        raison_sociale: json['raison_sociale'] ?? '',
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'raison_sociale': raison_sociale,
      };
    }
  }

  class Product {
    final int id;
    final String codeProduit;
    final String designation;
    int quantite;
    String? prixVente;
    final String produitUrl;
    final Category category;
    final Calibre calibre;

    Product({
      required this.id,
      required this.codeProduit,
      required this.designation,
      required this.quantite,
      required this.prixVente,
      required this.category,
      required this.calibre,
      required this.produitUrl
    });

    factory Product.fromJson(Map<String, dynamic> json) {
      return Product(
        id: json['id'] ?? 0,
        codeProduit: json['codeProduit'] ?? '',
        designation: json['designation'] ?? '',
        quantite: json['quantite'] ?? 0,
        produitUrl: json['image_produit'] ?? '',
        prixVente: (json['prix_vente']),
        category: Category.fromJson(json['category'] ?? {}),
        calibre: Calibre.fromJson(json['calibre'] ?? {}),
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'codeProduit': codeProduit,
        'designation': designation,
        'image_produit': produitUrl,
        'quantite': quantite,
        'prix_vente': prixVente,
        'category': category.toJson(),
        'calibre': calibre.toJson(),
      };
    }
  }

  class Category {
    final int id;
    final String categorie;
    final String image_categorie;

    Category({
      required this.id,
      required this.categorie,
      required this.image_categorie,
  });

    factory Category.fromJson(Map<String, dynamic> json) {
      return Category(
        id: json['id'] ?? 0,
        categorie: json['categorie'] ?? '',
        image_categorie: json['image_categorie'] ?? '',
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'categorie': categorie,
        'image_categorie': image_categorie,
      };
    }
  }

  class Calibre {
    final int id;
    final String calibre;

    Calibre({
      required this.id,
      required this.calibre,
    });

    factory Calibre.fromJson(Map<String, dynamic> json) {
      return Calibre(
        id: json['id'] ?? 0,
        calibre: json['calibre'] ?? '',
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'calibre': calibre,
      };
    }
  }

  class OrderLigne {
    final int id;
    final Product produit;
    final Order commande;
    final int quantite;
    final int prix_unitaire;

    OrderLigne({
      required this.id,
      required this.produit,
      required this.commande,
      required this.quantite,
      required this.prix_unitaire,
    });

    factory OrderLigne.fromJson(Map<String, dynamic> json) {
      return OrderLigne(
        id: json['id'] ?? 0,
        produit: Product.fromJson(json['produit'] ?? {}),
        commande: Order.fromJson(json['commande'] ?? {}),
        quantite: json['quantite'] ?? 0,
        prix_unitaire: json['prixUnitaire'] ?? 0,
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'produit': produit.toJson(),
        'commande': commande.toJson(),
        'quantite': quantite,
        'prix-unitaire': prix_unitaire,
      };
    }
  }

  class PasserCommande extends StatelessWidget {

    final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Define _formKey here
    final GlobalKey<_PlaceOrderFormState> _placeOrderFormKey = GlobalKey<_PlaceOrderFormState>();
     int? _selectedClient;
     String? dateCommande;
     String? paymentMode;

    Widget _bannerImage(String url, double height) {
      return Container(
          constraints: BoxConstraints.tightFor(height: height),
          child: Image.network(url, fit: BoxFit.fitWidth));
    }
    
    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            leading: BackButton(
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text(
          'Passer commande',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
 
          ),
           body: PlaceOrderForm(
          formKey: _formKey, 
          selectedClient: _selectedClient, // Pass selectedClient to form
          dateCommande: dateCommande, // Pass dateCommande to form
          paymentMode: paymentMode, // Pass paymentMode to form
        ),
        ),
      
      );
    }
  }
class PlaceOrderForm extends StatefulWidget {
    final GlobalKey<FormState> formKey;
  final int? selectedClient; // Receive selectedClient
  final String? dateCommande; // Receive dateCommande
  final String? paymentMode; // Receive paymentMode

  PlaceOrderForm({
    required this.formKey,
    this.selectedClient,
    this.dateCommande,
    this.paymentMode,
  });

  @override
  _PlaceOrderFormState createState() => _PlaceOrderFormState();
}
  class _PlaceOrderFormState extends State<PlaceOrderForm> {
    
    final _formKey = GlobalKey<FormState>();
     DateTime? _dateCommande;
    String? _paymentMode;
    int? _client;
    Category? _category;
    int? selectedClient;
    List<Product> _products = [];
    String? token;
    List<Client> _clients = [];
    int? selectedCategory;
    List<Category> _categories = [];
    List<Order> _orders = [];
    int commande_id = 0;
    Product? selectedProduct; // Add selectedProduct variable
    DateTime selectedDate = DateTime.now();
    int _currentIndex =0 ;
     static GlobalKey<FormState> formKey = GlobalKey<FormState>();
    int? _selectedClient; // Define _selectedClient here
    String? dateCommande; // Define dateCommande here
    String? paymentMode; 


  late TextEditingController dateCommandeController = TextEditingController();




    @override
    void initState() {
      super.initState();
         _selectedClient = widget.selectedClient; // Initialize selectedClient from widget
         dateCommande = widget.dateCommande; // Initialize dateCommande from widget
         paymentMode = widget.paymentMode; 
      loadToken();
       
    }




    Future<void> loadToken() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      token = prefs.getString('authToken');
      fetchCategories();
      fetchClients();
      _loadProductsByCategory(null);
      // addToCart(null);
    }


    Future<void> fetchCategories() async {
      if (token == null) {
        print('Token non trouvé.');
        return;
      }

      try {
        final response = await http.get(
          Uri.parse('http://192.168.137.1:8000/api/categories'),
            headers: {
              'Authorization': 'Bearer $token',   
              'content-type': 'multipart/form-data',
            },

        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data!= null && data['categorie']!= null) {
            setState(() {
              _categories = (data['categorie'] as List).map((json) => Category.fromJson(json)).toList();
            });
            print('Catégories chargées avec succès.');
          }
        } else {
          print('Échec lors du chargement des catégories : ${response.body}');
        }
      } catch (e) {
        print('Erreur lors de la récupération des catégories : $e');
      }
    }

    Future<void> fetchClients() async {
      if (token == null) {
        print('Token non trouvé client.');
        return;
      } else {
        print('Token trouvé client.');
      }

      try {
        final response = await http.get(
          Uri.parse('http://192.168.137.1:8000/api/clients'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['client'] != null) {
            setState(() {
              _clients = (data['client'] as List).map((json) => Client.fromJson(json)).toList();
            });
            print('Clients chargées avec succès.');
            print(_clients);
          }
        } else {
          print('Échec lors du chargement des clients : ${response.body}');
        }
      } catch (e) {
        print('Erreur lors de la récupération des clients : $e');
      }
    }

    Future<void> _loadProductsByCategory(int? category_id) async {
      if (category_id != null) {
        final response = await http.get(
          Uri.parse('http://192.168.137.1:8000/api/produits/categorie_id/$category_id'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['produit'] != null) {
            setState(() {
              _products = (data['produit'] as List).map((json) => Product.fromJson(json)).toList();
            });
            print('Produits chargés avec succès.');
          } else {
            throw Exception('Aucune donnée de produits trouvée.');
          }
        } else {
          throw Exception('Échec lors du chargement des produits : ${response.body}');
        }
      }
    }

  Future<void> addToCart(int? productId) async {
    try {
      final response = await http.post(
        Uri.parse('http://192.168.137.1:8000/api/produit/panier/add/$productId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to add product to cart');
      }
    } catch (e) {
      print('Erreur lors de l\'ajout de produit au panier : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'ajout de produit au panier.')),
      );
      rethrow;
    }
  }


@override
//   Widget build(BuildContext context) {
   
//     return SingleChildScrollView(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Form(
//             key: _formKey,
//             child: Column(
           
//          ),
//          ),

//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: Row(
//               children: _categories.map((category) {
//                 return InkWell(
//                   onTap: () {
//                     setState(() {
//                       _category = category;
//                     });
//                     _loadProductsByCategory(category.id);
//                   },
//                   child: Card(
//                     elevation: 4,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(50),
//                     ),
//                     child: Container(
//                       width: 100,
//                       height: 100,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(50),
//                         image: DecorationImage(
//                           image: NetworkImage(category.image_categorie),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//           if (_products.isNotEmpty)
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 children: _products.map((product) {
//                   return SizedBox(
//                     width: 250,
//                     height: 320,
//                     child: Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Card(
//                         elevation: 4,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: InkWell(
//                           onTap: () {},
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               Container(
//                                 height: 150,
//                                 width: 250,
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.only(
//                                     topLeft: Radius.circular(10),
//                                     topRight: Radius.circular(10),
//                                   ),
//                                   child: Image.network(
//                                     product.produitUrl,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ),
//                               Container(
//                                 padding: EdgeInsets.all(12),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       product.designation,
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 16,
//                                       ),
//                                     ),
//                                     SizedBox(height: 6),
//                                     Text(
//                                       '\$${product.prixVente ?? 0}',
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 14,
//                                         color: Colors.blue,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Align(
//                                 alignment: Alignment.topRight,
//                                 child: Container(
//                                   padding: EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: Colors.white,
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.grey.withOpacity(0.5),
//                                         spreadRadius: 2,
//                                         blurRadius: 5,
//                                         offset: Offset(0, 3),
//                                       ),
//                                     ],
//                                   ),
//                                   child: IconButton(
//                                     icon: Icon(
//                                       Icons.shopping_cart_checkout_outlined,
//                                       color: Colors.blue,
//                                       size: 24,
//                                     ),
//                                     onPressed: () {
//                                       try {
//                                         final panier = addToCart(product.id);
//                                         print(panier);
//                                         ScaffoldMessenger.of(context).showSnackBar(
//                                           SnackBar(content: Text('Produit ajouté au panier.')),
//                                         );
//                                       } catch (e) {
//                                         ScaffoldMessenger.of(context).showSnackBar(
//                                           SnackBar(content: Text('Erreur lors de l\'ajout de produit au panier.')),
//                                         );
//                                       }
//                                     },
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ), 
//                     ),
                   

//                   );
                  
//                 }).toList(),
                
//               ),
              
//             ),
//         ],
//       ),
//     );


// }
//   Future<DateTime?> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2015, 8),
//       lastDate: DateTime(2101),
//     );

//     if (picked != null) {
//       return picked;
//     } else {
//       return null;
//     }
//   }

//   String _formatDate(DateTime date) {
//     return DateFormat('yyyy-MM-dd').format(date);
//   }

Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding:  EdgeInsets.only(left: 8.0),
            child: Text(
              'Catégories',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w100),
            ),
          ),
          Form(
            key: _formKey,
            child: Column(
              // Add form elements here
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                return InkWell(
                  onTap: () {
                    setState(() {
                      _category = category;
                    });
                    _loadProductsByCategory(category.id);
                  },
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        image: DecorationImage(
                          image: NetworkImage(category.image_categorie),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_products.isNotEmpty)
             Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              'Produits',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w100),
            ),
          ),
       
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _products.map((product) {
                  return SizedBox(
                    width: 250,
                    height: 320,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: InkWell(
                          onTap: () {},
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                height: 150,
                                width: 250,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                    topRight: Radius.circular(10),
                                  ),
                                  child: Image.network(
                                    product.produitUrl,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.designation,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      '${product.prixVente?? 0}dhs',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Align(
                                alignment: Alignment.topRight,
                                child: Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.5),
                                        spreadRadius: 2,
                                        blurRadius: 5,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.shopping_cart_checkout_outlined,
                                      color: Colors.blue,
                                      size: 24,
                                    ),
                                    onPressed: () {
                                      try {
                                        final panier = addToCart(product.id);
                                        print(panier);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Produit ajouté au panier.')),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Erreur lors de l\'ajout de produit au panier.')),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    ),
  );
}



  }