    import 'package:flutter/material.dart';
    import 'package:http/http.dart' as http;
    import 'dart:convert';
    import 'package:shared_preferences/shared_preferences.dart';
    import 'package:intl/intl.dart';

    class BonLivraisonsTab extends StatefulWidget {
      @override
      _BonLivraisonsTabState createState() => _BonLivraisonsTabState();
    }

    class _BonLivraisonsTabState extends State<BonLivraisonsTab> {
      DateTime selectedDate = DateTime.now();
      List<Livraison> _livraisons = [];
      List<Client> _clients = [];
      // List<User> _filteredUsers = [];
      List<Order> _orders = [];
      bool _isLoading = true;
      String? token;
      int? selectedClient;
      Order? selectedOrder;
      int? selectedLivreur;

      @override
      void initState() {
        super.initState();
        loadToken();
        //  selectedLivreur = 0;
      }

      Future<void> loadToken() async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        token = prefs.getString('authToken');
        if (token != null) {
          await Future.wait([
            fetchLivraisons(),
            fetchClients(),
            fetchOrders(),
            // fetchLivreurs(),
          ]);
        } else {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur d\'authentification. Veuillez vous connecter.')),
          );
        }
      }

      Future<void> fetchClients() async {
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
            setState(() {
              _clients = (data['client'] as List)
                  .map((json) => Client.fromJson(json))
                  .toList();
            });
          } else {
            print('Échec lors du chargement des clients : ${response.body}');
          }
        } catch (e) {
          print('Erreur lors de la récupération des clients : $e');
        }
      }


// Future<void> fetchLivreurs() async {
//   try {
//     final response = await http.get(
//       Uri.parse('http://192.168.137.1:8000/api/users'),
//       headers: {
//         'Accept': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//     );

//     if (response.statusCode == 200) {
//       var data = jsonDecode(response.body);
//       if (data['status'] == 1) {
//         List<dynamic> usersData = data['user'];
//         setState(() {
//           _filteredUsers = usersData.map((userData) => User.fromJson(userData)).toList();
//         });
//       } else {
//         print('Status is not 1 in the response');
//       }
//     } else {
//       print('Échec lors du chargement des livreurs : ${response.body}');
//     }
//   } catch (e) {
//     print('Erreur lors de la récupération des livreurs : $e');
//   }
// }



Future<void> fetchOrders() async {
  try {
    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/commandes'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<Order> orders = (data['commandes'] as List)
          .map((json) => Order.fromJson(json))
          .toList();
      setState(() {
        _orders = orders;
      });
    } else {
      print('Échec lors du chargement des commandes : ${response.body}');
    }
  } catch (e) {
    print('Erreur lors de la récupération des commandes : $e');
  }
}



      Future<void> fetchLivraisons() async {
        setState(() {
          _isLoading = true;
        });

        try {
          final List<Livraison> fetchedLivraisons = await fetchLivraisonsFromApi();
          setState(() {
            _livraisons = fetchedLivraisons;
            _isLoading = false;
          });
        } catch (e) {
          print('Erreur lors de la récupération : $e');
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la récupération des livraisons.')),
          );
        }
      }

Future<List<Livraison>> fetchLivraisonsFromApi() async {
  final response = await http.get(
    Uri.parse('http://192.168.137.1:8000/api/livraisons'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200) {
    final dynamic data = jsonDecode(response.body);
    if (data != null && data['livraison'] != null) {
      final List<Livraison> livraisons = (data['livraison'] as List)
          .map((json) => Livraison.fromJson(json))
          .toList();
      return livraisons;
    } else {
      // Handle case where data is null or empty
      print('Réponse vide ou invalide');
      throw Exception('Réponse vide ou invalide');
    }
  } else {
    throw Exception('Échec lors du chargement des livraisons : ${response.body}');
  }
}


      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Commandes à livrer'),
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
                        itemCount: _livraisons.length,
                        itemBuilder: (context, index) {
                          final Livraison livraison = _livraisons[index];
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
                                'Numéro BL: ${livraison.reference}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              subtitle: Text(
                                'Client: ${livraison.client.raisonSociale}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              _showAddBonLivraisonDialog(context);
            },
            child: Icon(Icons.add, size: 30),
            backgroundColor: Colors.blue,
            shape: CircleBorder(), 
          ),
        );
      }

      void _showAddBonLivraisonDialog(BuildContext context) async {
        await fetchOrders();
        final TextEditingController dateCommandeController = TextEditingController();
        final TextEditingController referenceController = TextEditingController();

        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Ajouter une commande'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: TextFormField(
                        controller: referenceController,
                        decoration: InputDecoration(
                          labelText: 'Référence',
                          prefixIcon: Icon(Icons.vpn_key),
                          border: InputBorder.none,
                          filled: false,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Référence requise';
                          }
                          return null;
                        },
                      ),
                    ),

                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: DropdownButtonFormField<Order>(
                        decoration: InputDecoration(
                          labelText: 'Commandes',
                          prefixIcon: Icon(Icons.shopping_cart),
                          border: InputBorder.none,
                          filled: false,
                          fillColor: Colors.white,
                        ),
                        value: selectedOrder,
                        items: _orders.map((order) {
                          return DropdownMenuItem<Order>(
                            value: order,
                            child: Text(order.reference),
                          );
                        }).toList(),
                        onChanged: (Order? newValue) {
                          setState(() {
                            selectedOrder = newValue;
                          });
                        },
                        validator: (value) {
                          if (value == null || value == 0) {
                            return 'Commande requise';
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
                            border: InputBorder.none,
                            filled: false,
                            fillColor: Colors.white,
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
                    ],
                  ),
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
                      if (
                          selectedOrder != null) {
                        addLivraisons(
                          referenceController.text,
                          dateCommandeController.text,
                          selectedOrder!.id,
                          selectedOrder!.client.id,

                        );
                        print(selectedLivreur);
                        fetchLivraisons();
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Veuillez remplir tous les champs requis.')),
                        );
                      }
                    },
                    child: Text('Enregistrer'),
                  ),
                ],
              );
            },
          );
        }



Future<void> addLivraisons(String reference, String date, int? commandeId, int? clientId) async {
  try {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final Map<String, dynamic> requestData = {
      'reference': reference,
      'date': date,
      'commande_id': commandeId,
      'client_id': clientId,
    };

    final response = await http.post(
      Uri.parse('http://192.168.137.1:8000/api/livraisons'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(requestData),
    );

    if (response.statusCode == 200) {
      final newLivraisonData = jsonDecode(response.body);
      setState(() {
        _livraisons.add(Livraison.fromJson(newLivraisonData));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Livraison ajoutée avec succès.')),
      );
    } else {
      print('Échec de l\'ajout du livraison : ${response.body}');
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Échec de l\'ajout du livraison.')),
      // );
    }
  } catch (e) {
    print('Erreur lors de l\'ajout du livraison : $e');
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('Erreur lors de l\'ajout du livraison.')),
    // );
  }
}


    }

    class Livraison {
      final int id;
      final String reference;
      final DateTime date;
      final Order commande;
      final Client client;
      // final User livreur;
      final String status;

      Livraison({
        required this.id,
        required this.reference,
        required this.date,
        required this.commande,
        required this.client,
        // required this.livreur,
        required this.status,
      });

      factory Livraison.fromJson(Map<String, dynamic> json) {
        return Livraison(
          id: json['id'],
          reference: json['reference'] ?? '',
          date: DateTime.parse(json['date'] ?? ''),
          commande: Order.fromJson(json['commande']),
          client: Client.fromJson(json['client']),
          // livreur: User.fromJson(json['user']),
          status: json['status'] ?? '',
        );
      }
    }

 class Order {
  final int id;
  final String reference;
  final String dateCommande;
  final String dateLivraison;
  final String modePayement;
  final String status;
  final Client client;

  Order({
    required this.id,
    required this.reference,
    required this.dateCommande,
    required this.dateLivraison,
    required this.modePayement,
    required this.status,
    required this.client,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      reference: json['reference'] ?? '',
      dateCommande: json['dateCommande'] ?? '',
      dateLivraison: json['dateLivraison'] ?? '',
      modePayement: json['mode_payement'] ?? '',
      status: json['status'] ?? '',
      client: json['client'] != null ? Client.fromJson(json['client']) : Client(id: 0, codeClient: '', raisonSociale: '', adresse: ''),
    );
  }
}

class Client {
  final int id;
  final String codeClient;
  final String raisonSociale;
  final String adresse;

  Client({
    required this.id,
    required this.codeClient,
    required this.raisonSociale,
    required this.adresse,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      codeClient: json['CodeClient'] ?? '',
      raisonSociale: json['raison_sociale'] ?? '',
      adresse: json['adresse'] ?? '',
    );
  }
}

 
    // class User {
    //   final int id;
    //   final String nom;
    //   final String prenom;
    //   final String cin;
    //   final String tele;
    //   final String usertype;
    //   final String adresse;
    //   final String email;
    //   final String password;

    //   User({
    //     required this.id,
    //     required this.nom,
    //     required this.prenom,
    //     required this.cin,
    //     required this.tele,
    //     required this.usertype,
    //     required this.adresse,
    //     required this.email,
    //     required this.password,
    //   });

    //   factory User.fromJson(Map<String, dynamic> json) {
    //     return User(
    //       id: json['id'] ?? 0,
    //       nom: json['nom'] ?? '',
    //       prenom: json['prenom'] ?? '',
    //       cin: json['cin'] ?? '',
    //       tele: json['tele'] ?? '',
    //       usertype: json['usertype'] ?? '',
    //       adresse: json['adresse'] ?? '',
    //       email: json['email'] ?? '',
    //       password: json['password'] ?? '',
    //     );
    //   }
    // }

