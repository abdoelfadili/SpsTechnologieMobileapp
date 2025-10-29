      import 'package:flutter/material.dart';
  import 'package:frontend/Vehicule_tab.dart';
      import 'package:http/http.dart' as http;
      import 'dart:convert';
      import 'package:shared_preferences/shared_preferences.dart';
      import 'package:intl/intl.dart';

      class BonChargementsCommandesTab extends StatefulWidget {
        @override
        _BonChargementsCommandesTabState createState() => _BonChargementsCommandesTabState();
      }

      class _BonChargementsCommandesTabState extends State<BonChargementsCommandesTab> {
        DateTime selectedDate = DateTime.now();
        List<ChargementCommande> _chargementsCommandes = [];
        List<Vehicule> _vehicules = [];
        List<User> _filteredUsers = [];
        List<Order> _orders = [];
        List<ChargementCommande> _cc = [];
        bool _isLoading = true;
        String? token;
        int? selectedVehicule;
        int? selectedOrder;
        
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
              fetchChargementsCommandes(),
              fetchVehicule(),
              fetchOrders(),
              fetchLivreurs(),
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

        Future<void> fetchVehicule() async {
          try {
            final response = await http.get(
              Uri.parse('http://192.168.137.1:8000/api/vehicules'),
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
            );

            if (response.statusCode == 200) {
              final data = jsonDecode(response.body);
              setState(() {
                _vehicules = (data['vehicules'] as List)
                    .map((json) => Vehicule.fromJson(json))
                    .toList();
              });
            } else {
              print('Échec lors du chargement des clients : ${response.body}');
            }
          } catch (e) {
            print('Erreur lors de la récupération des clients : $e');
          }
        }


  Future<void> fetchLivreurs() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/users'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 1) {
          List<dynamic> usersData = data['user'];
          setState(() {
            _filteredUsers = usersData.map((userData) => User.fromJson(userData)).toList();
          });
        } else {
          print('Status is not 1 in the response');
        }
      } else {
        print('Échec lors du chargement des livreurs : ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des livreurs : $e');
    }
  }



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



        Future<void> fetchChargementsCommandes() async {
          setState(() {
            _isLoading = true;
          });

          try {
            final List<ChargementCommande> fetchedChargementsCommandes = await fetchChargementsCommandesFromApi();
            setState(() {
              _chargementsCommandes = fetchedChargementsCommandes;
              print(_chargementsCommandes);
              _isLoading = false;
            });
          } catch (e) {
            print('Erreur lors de la récupération : $e');
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur lors de la récupération des chargementsCommandes.')),
            );
          }
        }
  Future<List<ChargementCommande>> fetchChargementsCommandesFromApi() async {
    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/chargementCommandes'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final dynamic data = jsonDecode(response.body);
      final List<ChargementCommande> chargementsCommandes = (data['chargementCommandes'] as List)
          .map((json) => ChargementCommande.fromJson(json))
          .toList();
          print(chargementsCommandes);
      return chargementsCommandes;
    } else {
      throw Exception('Failed to load chargementsCommandes: ${response.body}');
    }
  }

        @override
        Widget build(BuildContext context) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Charger une commande'),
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
                          itemCount: _chargementsCommandes.length,
                          itemBuilder: (context, index) {
                            final ChargementCommande cc = _chargementsCommandes[index];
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
                                  'Commande: ${cc.commande.reference}',
                                
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                subtitle: Text(
                                  'Livreur: ${cc.livreur.nom}',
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
          final TextEditingController confortController = TextEditingController();
          final TextEditingController remarqueController = TextEditingController();


showDialog(
  context: context,
  builder: (context) {
    return AlertDialog(
      title: Text('Charger une commande'),
      content: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              width: constraints.maxWidth > 400 ? 400 : constraints.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: TextFormField(
                      controller: remarqueController,
                      decoration: InputDecoration(
                        labelText: 'Remarque',
                        prefixIcon: Icon(Icons.report_problem),
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Remarque requise';
                        }
                        return null;
                      },
                    ),
                  ),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: TextFormField(
                      controller: confortController,
                      decoration: InputDecoration(
                        labelText: 'Confort',
                        prefixIcon: Icon(Icons.safety_check),
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Confort requis';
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
              
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Commande',
                        prefixIcon: Icon(Icons.shopping_cart),
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.white,
                      ),
                      value: selectedOrder,
                      items: _orders.map((order) {
                        return DropdownMenuItem<int>(
                          value: order.id,
                          child: Text(order.reference),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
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
                    child: DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Véhicule',
                        prefixIcon: Icon(Icons.car_rental),
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.white,
                      ),
                      value: selectedVehicule,
                      items: _vehicules.map((vehicule) {
                        return DropdownMenuItem<int>(
                          value: vehicule.id,
                          child: Text(vehicule.matricule),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        setState(() {
                          selectedVehicule = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value == 0) {
                          return 'Véhicule requis';
                        }
                        return null;
                      },
                    ),
                  ),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: 'Livreur',
                        prefixIcon: Icon(Icons.delivery_dining),
                        border: InputBorder.none,
                        filled: false,
                        fillColor: Colors.white,
                      ),
                      value: selectedLivreur,
                      items: _filteredUsers.map((livreur) {
                        return DropdownMenuItem<int>(
                          value: livreur.id,
                          child: Text(livreur.nom),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        setState(() {
                          selectedLivreur = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value == 0) {
                          return 'Livreur requis';
                        }
                        return null;
                      },
                    ),
                  ),
   ],
              ),
            );
          },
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
            if (selectedOrder != null &&
                dateCommandeController != null &&
                confortController.text != null &&
                remarqueController.text != null &&
                selectedLivreur != null &&
                selectedVehicule != null) {
              addChargementsCommandes(
                confortController.text,
                remarqueController.text,
                selectedOrder!,
                selectedLivreur!,
                selectedVehicule!,
                dateCommandeController.text,
              );
              fetchChargementsCommandes();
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



  Future<void> addChargementsCommandes(String confort, String remarque, int? commandeId,int? livreurId,int? vehiculeId,String dateLivraisonPrevue) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final Map<String, dynamic> requestData =   {
        'confort': confort,
          'vehicule_id': vehiculeId,
          'remarque': remarque,
          'dateLivraisonPrevue': dateLivraisonPrevue,
          'commande_id': commandeId,
          'livreur_id': livreurId,
      };

      final response = await http.post(
        Uri.parse('http://192.168.137.1:8000/api/chargementCommandes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
        
      );
print("Request Data: $requestData");

      if (response.statusCode == 200) {
        final newLivraisonData = jsonDecode(response.body);
        setState(() {
          _chargementsCommandes.add(ChargementCommande.fromJson(newLivraisonData));
        });
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text('chargement ajoutée avec succès.')),
        // );
      } else {
        print('Échec de l\'ajout du chargement : ${response.body}');
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text('Échec de l\'ajout du chargement.')),
        // );
      }
    } catch (e) {
      print('Erreur lors de l\'ajout du chargement : $e');
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Erreur lors de l\'ajout du chargement.')),
      // );
    }
  }
  }
class ChargementCommande {
  final int id;
  final int vehiculeId;
  final String confort;
  final String remarque;
  final int livreurId;
  final int commandeId;
  final String dateLivraisonPrevue;
  final String? dateLivraisonReelle;
  final User livreur;
  final Vehicule vehicule;
  final Order commande;

  ChargementCommande({
    required this.id,
    required this.vehiculeId,
    required this.confort,
    required this.remarque,
    required this.livreurId,
    required this.commandeId,
    required this.dateLivraisonPrevue,
    required this.dateLivraisonReelle,
    required this.livreur,
    required this.vehicule,
    required this.commande,
  });

  factory ChargementCommande.fromJson(Map<String, dynamic> json) {
    return ChargementCommande(
      id: json['id'],
      vehiculeId: json['vehicule_id'],
      confort: json['confort'],
      remarque: json['remarque'],
      livreurId: json['livreur_id'],
      commandeId: json['commande_id'],
      dateLivraisonPrevue: json['dateLivraisonPrevue'],
      dateLivraisonReelle: json['dateLivraisonReelle'],
      livreur: json['livreur'] != null ? User.fromJson(json['livreur']) : User(id: 0, nom: '', prenom: '', cin: '', tele: '', usertype: '', adresse: '', email: '', password: ''),
      vehicule: json['vehicule'] != null ? Vehicule.fromJson(json['vehicule']) : Vehicule(id: 0, matricule: ''),
      commande: json['commande'] != null ? Order.fromJson(json['commande']) : Order(id: 0, reference: '', dateCommande: '', dateLivraison: '', modePayement: '', status: '', client: Client(id: 0, codeClient: '', raisonSociale: '', adresse: '')),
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

class Vehicule {
  final int id;
  final String matricule;

  Vehicule({
    required this.id,
    required this.matricule,
  });

  factory Vehicule.fromJson(Map<String, dynamic> json) {
    return Vehicule(
      id: json['id'],
      matricule: json['matricule'] ?? '',
    );
  }
}

class User {
  final int id;
  final String nom;
  final String prenom;
  final String cin;
  final String tele;
  final String usertype;
  final String adresse;
  final String email;
  final String password;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.cin,
    required this.tele,
    required this.usertype,
    required this.adresse,
    required this.email,
    required this.password,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      cin: json['cin'] ?? '',
      tele: json['tele'] ?? '',
      usertype: json['usertype'] ?? '',
      adresse: json['adresse'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
    );
  }
}
