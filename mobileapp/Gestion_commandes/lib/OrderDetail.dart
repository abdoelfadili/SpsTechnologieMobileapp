    import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
    import 'package:http/http.dart' as http;
    import 'dart:convert';
    import 'package:shared_preferences/shared_preferences.dart';
    import 'package:intl/intl.dart';
    import 'accueil.dart';
    import 'package:frontend/PasserCommandeInfo.dart';
    import 'OrderDetail.dart';
    class OrdersDetailsTab extends StatefulWidget {
      OrdersDetailsTab({required this.id});
      final int? id;
      @override
      _OrdersDetailsTabState createState() => _OrdersDetailsTabState();
    }

    class _OrdersDetailsTabState extends State<OrdersDetailsTab> {
      List<Order> _orders = [];
      final GlobalKey<FormState> _orderKey = GlobalKey<FormState>();
      bool _isLoading = true;
      String? token;
      String? selectedPaymentMode;
      List<Client> _clients = []; // Appel de la méthode pour charger les zones
      int? selectedClient;
      Map<String, dynamic>? cartData;

      @override
      void initState() {
        super.initState();
        loadToken();
      }
      
        Future<void> fetchCart() async {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    setState(() {
      cartData = null;
    });
  final int? id = widget.id;
    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/commande/produits/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        cartData = json.decode(response.body);
      });
    } else {
      throw Exception('Échec du chargement du panier');
    }
  }


      Future<void> loadToken() async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        token = prefs.getString('authToken');
        await fetchOrders();
        await fetchClients();
        await fetchCart();
      }

      Future<void> fetchClients() async {
        if (token == null) {
          print('Token non trouvé client.');
          return;
        }else{
          print('Token trouvé client.');
        }

        try {
          final response = await http.get(
            Uri.parse('http://192.168.137.1:8000/api/clients'), // Endpoint pour récupérer les zones
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data != null && data['clients'] != null) {
              setState(() {
                _clients = (data['clients'] as List).map((json) => Client.fromJson(json)).toList();
              });
              // Afficher un message de succès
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

      Future<void> fetchOrders() async {
    if (token == null) {
      print('Token non trouvé.');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur d\'authentification. Veuillez vous connecter.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      int id=0;
      final List<Order> fetchedOrders = await fetchOrdersFromApi();
      setState(() {
        _orders = fetchedOrders;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur lors de la récupération des commandes : $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la récupération des commandes.')),
      );
    }
  }
Future<Object> CalculerMontantTTC(int id) async {
  if (token == null) {
    throw Exception('Token non trouvé.');
  }

  final response = await http.get(
    Uri.parse('http://192.168.137.1:8000/api/commandes/ttc/$id'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  // print('Received JSON: ${response.body}');

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data != null && data['montantTTC'] != null) {
      print(data['montantTTC']);
      return data['montantTTC'];
    } else {
      // Si les données de la commande ne sont pas disponibles, renvoyer 0
      return 0;
    }
  } else {
    throw Exception('Échec lors du calcul du montant TTC : ${response.body}');
  }
}

Future<List<Order>> fetchOrdersFromApi() async {
  if (token == null) {
    throw Exception('Token non trouvé.');
  }

  final int? id = widget.id;
  final response = await http.get(
    Uri.parse('http://192.168.137.1:8000/api/commande/details/$id'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    print(data);
    print('-------------------------------------------------------');
    print('Response from API: ${response.body}');

    if (data != null && data['commandes'] != null) {
      final commandesData = data['commandes'];
      if (commandesData is Map<String, dynamic>) {
        final clientData = commandesData['client'];
        final client = Client.fromJson(clientData);
        final clientAddress = client.adresse;
        final montantTTC = await CalculerMontantTTC(commandesData['id']);
        final order = Order.fromJson(commandesData, clientAddress, montantTTC);
        return [order];
      } else if (commandesData is List<dynamic>) {
        final List<Order> orders = [];
        for (final json in commandesData) {
          final clientData = json['client'];
          final client = Client.fromJson(clientData);
          final clientAddress = client.adresse;
          final montantTTC = await CalculerMontantTTC(json['id']);
          final order = Order.fromJson(json, clientAddress, montantTTC);
          orders.add(order);
        }
        return orders;
      } else {
        throw Exception('Format de données de commandes invalide.');
      }
    } else {
      throw Exception('Aucune donnée de commandes trouvée.');
    }
  } else {
    throw Exception('Échec lors du chargement des commandes : ${response.body}');
  }
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text(
        'Détails du commandes',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
    ),
    body: _isLoading
    ? Center(child: CircularProgressIndicator())
    : SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _orders.length,
            itemBuilder: (context, index) {
              final order = _orders[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(
                      Icons.receipt,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    'Référence: ${order.reference}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date de commande: ${order.dateCommande}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Adresse de livraison: ${order.clientAddress}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Mode de paiement: ${order.modePayement}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Status: ${order.status}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Raison Sociale: ${order.client.raison_sociale}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Montant ttc: ${order.montantTTC}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [],
                  ),
                ),
              );
            },
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: cartData != null && cartData?['ligneCommande'] != null ? cartData!['ligneCommande'].length : 0,
            separatorBuilder: (context, index) => Divider(),
            itemBuilder: (context, index) {
              var ligneCommande = cartData!['ligneCommande'][index];
              var produit = ligneCommande['produit'];
              if (ligneCommande != null && produit != null) {
                return Card(
                  child: ListTile(
                    leading: Image.network(produit['image_produit']),
                    title: Text(produit['designation'] ?? ''),
                    subtitle: Text('Prix unitaire: ${ligneCommande['prix_unitaire']} dhs'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Quantité: ${ligneCommande['quantite']}'),
                      ],
                    ),
                  ),
                );
              } else {
                return Text('Données manquantes');
              }
            },
          ),
        ],
      ),
    ),
  );
}


    }

class Order {
  final int id;
  final String reference;
  final String dateCommande;
  final String dateSaisis;
  final String modePayement;
  final String status;
  final Client client;
  final String clientAddress; // Adresse du client
  final Object montantTTC; // Montant TTC de la commande

  Order({
    required this.id,
    required this.reference,
    required this.dateCommande,
    required this.dateSaisis,
    required this.modePayement,
    required this.status,
    required this.client,
    required this.clientAddress,
    required this.montantTTC,
  });

  factory Order.fromJson(Map<String, dynamic> json, String clientAddress, Object montantTTC) {
    return Order(
      id: json['id'],
      reference: json['reference'] ?? '',
      dateCommande: json['dateCommande'] ?? '',
      dateSaisis: json['dateSaisis'] ?? '',
      modePayement: json['mode_payement'] ?? '',
      status: json['status'] ?? '',
      client: Client.fromJson(json['client']),
      clientAddress: clientAddress,
      montantTTC: montantTTC,
    );
  }
}



    class Client {
      final int id;
      final String raison_sociale;
      final String adresse;

      Client({
        required this.id,
        required this.raison_sociale,
        required this.adresse,
      });

      factory Client.fromJson(Map<String, dynamic> json) {
        return Client(
          id: json['id'],
          raison_sociale: json['raison_sociale'],
          adresse: json['adresse'],

        );
      }
    }
