import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'accueil.dart';
import 'OrderDetail.dart';

class OrdersTab extends StatefulWidget {
  @override
  _OrdersTabState createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  List<Order> _orders = [];
  bool _isLoading = true;
  String? token;
  List<Client> _clients = []; // Appel de la méthode pour charger les zones
  int? selectedClient;
  String? _paymentMode;

  @override
  void initState() {
    super.initState();
    loadToken();
    fetchOrders();
  }

  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchOrders();
    await fetchClients();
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
        if (data != null && data['client'] != null) {
          setState(() {
            _clients = (data['client'] as List).map((json) => Client.fromJson(json)).toList();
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

  Future<Object> calculateTTC(int id) async {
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

    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/commandes'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data != null && data['commandes'] != null) {
        final List<Order> orders = [];
        for (final json in data['commandes']) {
          try {
            final montantTTC = await calculateTTC(json['id']);
            final clientData = json['client'];
            final client = Client.fromJson(clientData);
            final address = client.adresse; // Adresse du client
            final order = Order.fromJson(json, address, montantTTC);
            orders.add(order);
          } catch (e) {
            print('Erreur lors du traitement de la commande : $e');
            // En cas d'erreur, ajoutez une commande avec un montant TTC de 0
            final clientData = json['client'];
            final client = Client.fromJson(clientData);
            final address = client.adresse; // Adresse du client
            final order = Order.fromJson(json, address, 0.0);
            orders.add(order);
          }
        }
        return orders;
      } else {
        throw Exception('Aucune donnée de commandes trouvée.');
      }
    } else {
      throw Exception('Échec lors du chargement des commandes : ${response.body}');
    }
  }

  Future<void> deleteOrder(int id) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.delete(
        Uri.parse('http://192.168.137.1:8000/api/commandes/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _orders.removeWhere((order) => order.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Commande supprimée avec succès.')),
        );
      } else {
        print('Échec de suppression de la commande : ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de suppression de la commande.')),
        );
      }
    } catch (e) {
      print('Erreur lors de la suppression de la commande : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression de la commande.')),
      );
    }
  }

  Future<bool?> _confirmDelete(int id) async {
    return await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirmer la suppression'),
          content: Text('Voulez-vous vraiment supprimer cette commande ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await deleteOrder(id);
                Navigator.of(context).pop(true);
              },
              child: Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Commandes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        actions: [
          ElevatedButton(
            onPressed: () {
              _showAddOrderDialog(context);
            },
            child: Text('Passer commande'),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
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
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OrdersDetailsTab(
                                  id: order.id,
                                ),
                              ),
                            );
                          },
                          child: Text('Détails'),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 24,
                          ),
                          onPressed: () async {
                            final confirmed = await _confirmDelete(order.id);
                            if (confirmed == true) {
                              await deleteOrder(order.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddOrderDialog(BuildContext context) async {
    await fetchClients();
    final TextEditingController dateCommandeController = TextEditingController();

    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Ajouter une commande'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    labelText: 'Client',
                    prefixIcon: Icon(Icons.person),
                    border: InputBorder.none, // Supprimer la bordure
                    filled: false,
                    fillColor: const Color.fromARGB(255, 255, 255, 255),
                  ),
                  value: selectedClient,
                  items: _clients.map((client) {
                    return DropdownMenuItem<int>(
                      value: client.id,
                      child: Text(client.raison_sociale),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    setState(() {
                      selectedClient = newValue;
                    });
                  },
                  validator: (value) {
                    if (value == null || value == 0) {
                      return 'Client requis';
                    }
                    return null;
                  },
                ),
              ),
          

              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: TextFormField(
                  controller: dateCommandeController,
                  decoration: InputDecoration(
                    labelText: 'Date de commande',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: InputBorder.none, // Supprimer la bordure
                    filled: false,
                    fillColor: const Color.fromARGB(255, 255, 255, 255),
                  ),
                  onTap: () async {
                    final DateTime? dateCommande = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2015, 8),
                      lastDate: DateTime(2101),
                    );

                    if (dateCommande != null) {
                      setState(() {
                        selectedDate = dateCommande;
                        dateCommandeController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Date de commande requise';
                    }
                    return null;
                  },
                ),
              ),
            
              // Utilisez un Card pour l'élévation et la bordure
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Mode de paiement',
                    prefixIcon: Icon(Icons.payment),
                    border: InputBorder.none, // Supprimer la bordure
                    filled: false,
                    fillColor: const Color.fromARGB(255, 255, 255, 255),
                  ),
                  value: _paymentMode,
                  onChanged: (value) {
                    setState(() {
                      _paymentMode = value;
                    });
                  },
                  items: ['Espèce', 'TPE', 'Chèque']
                      .map((mode) => DropdownMenuItem<String>(
                            value: mode,
                            child: Text(mode),
                          ))
                      .toList(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Mode de paiement requis';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 16),
              // Utilisez un Card pour l'élévation et la bordure

            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Accueil(
                      selectedClient: selectedClient,
                      dateCommande: dateCommandeController.text,
                      paymentMode: _paymentMode ?? '', // Correction ici
                    ),
                  ),
                );
              },
              child: Text('Enregistrer'),
            ),
          ],
        );
      },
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
      modePayement: json['mode_payement'] ?? '', // Correction ici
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
