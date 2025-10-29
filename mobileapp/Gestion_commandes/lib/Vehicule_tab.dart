import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class VehiculesTab extends StatefulWidget {
  @override
  _VehiculesTabState createState() => _VehiculesTabState();
}

class _VehiculesTabState extends State<VehiculesTab> {
  List<Vehicule> _vehicules = [];
  final GlobalKey<FormState> _vehiculeKey = GlobalKey<FormState>();
  bool _isLoading = true;
  String? token;

  @override
  void initState() {
    super.initState();
    loadToken();
  }
  Future<void> loadToken() async {
    // Charger le token depuis SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchVehiculesData();

  }


  
Future<void> fetchVehiculesData() async {
    if (token == null) {
        print('Token non trouvé vehiculesdata.');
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
        final List<Vehicule> fetchedVehicules = await fetchVehicules();
        setState(() {
            _vehicules = fetchedVehicules;
            _isLoading = false;
        });
    } catch (e) {
        print('Erreur lors de la récupération des vehicules : $e');
        setState(() {
        _isLoading = false;
      });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la récupération des vehicules.')),
        );
    }
}
// 
Future<List<Vehicule>> fetchVehicules() async {
    if (token == null) {
        throw Exception('Token non trouvé vehicules.');
    }

    final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/vehicules'),
        headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
        },
    );

    print('Received JSON: ${response.body}'); // Print the JSON response for debugging

    if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['vehicules'] != null) {
            // Conversion en liste de vehicules
            return (data['vehicules'] as List).map((json) => Vehicule.fromJson(json)).toList();
        } else {
            throw Exception('Aucune donnée de vehicules trouvée.');
        }
    } else {
        throw Exception('Échec lors du chargement des vehicules : ${response.body}');
    }
}


Future<void> deleteVehicule(int? id) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé dc.');
        }

        final response = await http.delete(
            Uri.parse('http://192.168.137.1:8000/api/vehicules/$id'),
            headers: {
                'Authorization': 'Bearer $token',
            },
        );

        if (response.statusCode == 200) {
            setState(() {
                _vehicules.removeWhere((vehicule) => vehicule.id == id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Vehicule supprimé avec succès.')),
            );
        } else {
            print('Échec de suppression du vehicule : ${response.body}');
            ScaffoldMessenger.of(context).showSnackBar(                SnackBar(content: Text('Échec de suppression du vehicule.')),
            );
        }
    } catch (e) {
        print('Erreur lors de la suppression du vehicule : $e');
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la suppression du vehicule.')),
        );
    }
}

Future<void> updateVehicule(int? id, String matricule, String capacite) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé uc.');
        }

        final response = await http.put(
            Uri.parse('http://192.168.137.1:8000/api/vehicules/$id'),
            headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
                'matricule': matricule,
                'capacite': capacite,
            }),
        );

        if (response.statusCode == 200) {
            final updatedVehiculeData = jsonDecode(response.body);
            setState(() {
                final vehiculeIndex = _vehicules.indexWhere((vehicule) => vehicule.id == id);
                if (vehiculeIndex != -1) {
                    _vehicules[vehiculeIndex] = Vehicule.fromJson(updatedVehiculeData);
                }
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Vehicule mis à jour avec succès.')),
            );
        } else {
            print('Échec de la mise à jour du vehicule : ${response.body}');
            // ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text('Échec de la mise à jour du vehicule.')),
            // );
        }
    } catch (e) {
        print('Erreur lors de la mise à jour du vehicule : $e');
        // ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(content: Text('Erreur lors de la mise à jour du vehicule.')),
        // );
    }
}



Future<void> addVehiculeWithAllFields(String marque, String matricule, String modele, String capacite) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé acaf.');
        }

        final response = await http.post(
            Uri.parse('http://192.168.137.1:8000/api/vehicules'),
            headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
                'marque': marque,
                'matricule': matricule,
                'model': modele,
                'capacite': capacite,

                
            }),
        );

        if (response.statusCode == 200) {
            final newVehiculeData = jsonDecode(response.body);
            setState(() {
                _vehicules.add(Vehicule.fromJson(newVehiculeData));
            });
            // ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text('Vehicule ajouté avec succès.')),
            // );
        } else {
            print('Échec de l\'ajout du vehicule : ${response.body}');
            // ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text('Échec de l\'ajout du vehicule.')),
            // );
        }
    } catch (e) {
        print('Erreur lors de l\'ajout du vehicule : $e');
        // ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(content: Text('Erreur lors de l\'ajout du vehicule.')),
        // );
    }
}


void _showAddVehiculeDialog(BuildContext context) {
    final TextEditingController matriculeController = TextEditingController();
    final TextEditingController modeleController = TextEditingController();
    final TextEditingController marqueController = TextEditingController();
    final TextEditingController capaciteController = TextEditingController();

 

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Ajouter un vehicule'),
                content: Form(
                    key: _vehiculeKey,
                    child: SingleChildScrollView(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                              TextFormField(
                                  controller: marqueController,
                                  decoration: InputDecoration(labelText: 'Marque'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Marque requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: matriculeController,
                                  decoration: InputDecoration(labelText: 'Matricule'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Matricule requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: modeleController,
                                  decoration: InputDecoration(labelText: 'Modele'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Modele requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: capaciteController,
                                  decoration: InputDecoration(labelText: 'Capacite'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Capacite requis';
                                      }
                                      return null;
                                  },
                              ),

                          ],
                      ),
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
                        onPressed: () async {
                            if (_vehiculeKey.currentState!.validate()) {
                                final modele = modeleController.text.trim();
                                final matricule = matriculeController.text.trim();
                                final marque = marqueController.text.trim();
                                final capacite = capaciteController.text.trim();
                        
                               
                                
                                // Call the method to add vehicule with all the fields
                                await addVehiculeWithAllFields(marque, matricule, modele, capacite);
                                fetchVehiculesData();
                                Navigator.pop(context);
                                fetchVehiculesData();
                            }
                        },
                        child: Text('Ajouter'),
                    ),
                ],
           
            );
        },
    );
}

Future<bool?> _confirmDelete(int id) async {
    return await showDialog<bool>(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Confirmer la suppression'),
                content: Text('Voulez-vous vraiment supprimer ce vehicule ?'),
                actions: [
                    TextButton(
                        onPressed: () {
                            Navigator.pop(context, false);
                        },
                        child: Text('Non'),
                    ),
                    TextButton(
                        onPressed: () {
                            Navigator.pop(context, true);
                        },
                        child: Text('Oui'),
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
        'Vehicules',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, color: Colors.white),
          onPressed: fetchVehiculesData,
        ),
      ],
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: _vehicules.length,
            itemBuilder: (context, index) {
              final vehicule = _vehicules[index];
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
                      Icons.car_rental,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicule.marque,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        vehicule.matricule,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    vehicule.capacite.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.yellow),
                        onPressed: () {
                          _showEditVehiculeDialog(context, vehicule);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final shouldDelete = await _confirmDelete(vehicule.id);
                          if (shouldDelete == true) {
                            await deleteVehicule(vehicule.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        _showAddVehiculeDialog(context);
      },
      child: Icon(Icons.add, size: 30),
      backgroundColor: Colors.blue,
      shape: CircleBorder(), 
    ),
  
  
  );
  
}


void _showEditVehiculeDialog(BuildContext context, Vehicule vehicule) {
    final TextEditingController matriculeController = TextEditingController(text: vehicule.matricule);
    final TextEditingController capaciteController = TextEditingController(text: vehicule.capacite.toString());

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Modifier un vehicule'),
                content: Form(
                    key: _vehiculeKey,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            TextFormField(
                                controller: matriculeController,
                                decoration: InputDecoration(labelText: 'Matricule'),
                                validator: (value) {
                                    if (value == null || value.isEmpty) {
                                        return 'Matricule requis';
                                    }
                                    return null;
                                },
                            ),
                            TextFormField(
                                controller: capaciteController,
                                decoration: InputDecoration(labelText: 'Capacité'),
                                validator: (value) {
                                    if (value == null || value.isEmpty) {
                                        return 'Capacité requis';
                                    }
                                    return null;
                                },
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
                        onPressed: () async {
                            if (_vehiculeKey.currentState!.validate()) {
                                final matricule = matriculeController.text.trim();
                                final capacite = capaciteController.text.trim();
                                await updateVehicule(vehicule.id, matricule, capacite);
                                fetchVehiculesData();
                                Navigator.pop(context);
                                fetchVehiculesData();
                            }
                        },
                        child: Text('Mettre à jour'),
                    ),
                ],
            );
        },
    );
}
}

class Vehicule {
  final int id;
  final String marque;
  final String matricule;
  final String model;
  final double capacite;

  Vehicule({
    required this.id,
    required this.marque,
    required this.matricule,
    required this.model,
    required this.capacite,
  });

  factory Vehicule.fromJson(Map<String, dynamic> json) {
    return Vehicule(
      id: json['id'],
      marque: json['marque'] ?? '',
      matricule: json['matricule'] ?? '',
      model: json['model'] ?? '',
      capacite: (json['capacite'] != null ? double.tryParse(json['capacite'].toString()) : 0.0) ?? 0.0,
    );
  }
}


