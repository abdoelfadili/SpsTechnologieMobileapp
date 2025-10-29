import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FournisseursTab extends StatefulWidget {
  @override
  _FournisseursTabState createState() => _FournisseursTabState();
}

class _FournisseursTabState extends State<FournisseursTab> {
  List<Fournisseur> _fournisseurs = [];
  final GlobalKey<FormState> _fournisseurKey = GlobalKey<FormState>();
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
    await fetchFournisseursData();

  }


  
Future<void> fetchFournisseursData() async {
    if (token == null) {
        print('Token non trouvé fournisseursdata.');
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
        final List<Fournisseur> fetchedFournisseurs = await fetchFournisseurs();
        setState(() {
            _fournisseurs = fetchedFournisseurs;
            _isLoading = false;
        });
    } catch (e) {
        print('Erreur lors de la récupération des fournisseurs : $e');
        setState(() {
        _isLoading = false;
      });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la récupération des fournisseurs.')),
        );
    }
}
// 
Future<List<Fournisseur>> fetchFournisseurs() async {
    if (token == null) {
        throw Exception('Token non trouvé fournisseurs.');
    }

    final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/fournisseurs'),
        headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
        },
    );

    print('Received JSON: ${response.body}'); 
    if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['fournisseurs'] != null) {
            // Conversion en liste de fournisseurs
            return (data['fournisseurs'] as List).map((json) => Fournisseur.fromJson(json)).toList();
        } else {
            throw Exception('Aucune donnée de fournisseurs trouvée.');
        }
    } else {
        throw Exception('Échec lors du chargement des fournisseurs : ${response.body}');
    }
}


Future<void> deleteFournisseur(int? id) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé dc.');
        }

        final response = await http.delete(
            Uri.parse('http://192.168.137.1:8000/api/fournisseurs/$id'),
            headers: {
                'Authorization': 'Bearer $token',
            },
        );

        if (response.statusCode == 200) {
            setState(() {
                _fournisseurs.removeWhere((fournisseur) => fournisseur.id == id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fournisseur supprimé avec succès.')),
            );
        } else {
            print('Échec de suppression du fournisseur : ${response.body}');
            ScaffoldMessenger.of(context).showSnackBar(                SnackBar(content: Text('Échec de suppression du fournisseur.')),
            );
        }
    } catch (e) {
        print('Erreur lors de la suppression du fournisseur : $e');
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la suppression du fournisseur.')),
        );
    }
}

Future<void> updateFournisseur(int? id, String raison_sociale, String tele) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé uc.');
        }

        final response = await http.put(
            Uri.parse('http://192.168.137.1:8000/api/fournisseurs/$id'),
            headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
                'raison_sociale': raison_sociale,
                'tele': tele,
            }),
        );

        if (response.statusCode == 200) {
            final updatedFournisseurData = jsonDecode(response.body);
            setState(() {
                final fournisseurIndex = _fournisseurs.indexWhere((fournisseur) => fournisseur.id == id);
                if (fournisseurIndex != -1) {
                    _fournisseurs[fournisseurIndex] = Fournisseur.fromJson(updatedFournisseurData);
                }
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fournisseur mis à jour avec succès.')),
            );
        } else {
            print('Échec de la mise à jour du fournisseur : ${response.body}');
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Échec de la mise à jour du fournisseur.')),
            );
        }
    } catch (e) {
        print('Erreur lors de la mise à jour du fournisseur : $e');
        // ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(content: Text('Erreur lors de la mise à jour du fournisseur.')),
        // );
    }
}



Future<void> addFournisseurWithAllFields(String codeFournisseur, String raison_sociale, String adresse, String tele, String ville, String abreviation, String ice, String codePostal) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé acaf.');
        }

        final response = await http.post(
            Uri.parse('http://192.168.137.1:8000/api/fournisseurs'),
            headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
                'CodeFournisseur': codeFournisseur,
                'raison_sociale': raison_sociale,
                'adresse': adresse,
                'tele': tele,
                'ville': ville,
                'abreviation': abreviation,
                'ice': ice,
                'code_postal': codePostal,
                
            }),
        );

        if (response.statusCode == 200) {
            final newFournisseurData = jsonDecode(response.body);
            setState(() {
                _fournisseurs.add(Fournisseur.fromJson(newFournisseurData));
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fournisseur ajouté avec succès.')),
            );
        } else {
            print('Échec de l\'ajout du fournisseur : ${response.body}');
            // ScaffoldMessenger.of(context).showSnackBar(
            //     SnackBar(content: Text('Échec de l\'ajout du fournisseur.')),
            // );
        }
    } catch (e) {
        print('Erreur lors de l\'ajout du fournisseur : $e');
        // ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(content: Text('Erreur lors de l\'ajout du fournisseur.')),
        // );
    }
}


void _showAddFournisseurDialog(BuildContext context) {
    final TextEditingController codeFournisseurController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    final TextEditingController adresseController = TextEditingController();
    final TextEditingController teleController = TextEditingController();
    final TextEditingController villeController = TextEditingController();
    final TextEditingController abreviationController = TextEditingController();
    final TextEditingController typeFournisseurController = TextEditingController();
    final TextEditingController categorieController = TextEditingController();
    final TextEditingController iceController = TextEditingController();
    final TextEditingController codePostalController = TextEditingController();
 

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Ajouter un fournisseur'),
                content: Form(
                    key: _fournisseurKey,
                    child: SingleChildScrollView(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                              TextFormField(
                                  controller: codeFournisseurController,
                                  decoration: InputDecoration(labelText: 'CodeFournisseur'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'CodeFournisseur requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: nameController,
                                  decoration: InputDecoration(labelText: 'Raison Sociale'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Nom complet requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: adresseController,
                                  decoration: InputDecoration(labelText: 'Adresse'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Adresse requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: teleController,
                                  decoration: InputDecoration(labelText: 'Téléphone'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Téléphone requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: villeController,
                                  decoration: InputDecoration(labelText: 'Ville'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Ville requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: abreviationController,
                                  decoration: InputDecoration(labelText: 'Abréviation'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Abréviation requis';
                                      }
                                      return null;
                                  },
                              ),
  TextFormField(
                                  controller: iceController,
                                  decoration: InputDecoration(labelText: 'ICE'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'ICE requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: codePostalController,
                                  decoration: InputDecoration(labelText: 'Code Postal'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Code Postal requis';
                                      }
                                      return null;
                                  },
                              ),
                              


                              // TextFormField(
                              //     controller: Controller,
                              //     decoration: InputDecoration(labelText: 'Logo C'),
                              //     validator: (value) {
                              //         if (value == null || value.isEmpty) {
                              //             return 'Logo C requis';
                              //         }
                              //         return null;
                              //     },
                              // ),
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
                            if (_fournisseurKey.currentState!.validate()) {
                                final codeFournisseur = codeFournisseurController.text.trim();
                                final raison_sociale = nameController.text.trim();
                                final adresse = adresseController.text.trim();
                                final tele = teleController.text.trim();
                                final ville = villeController.text.trim();
                                final abreviation = abreviationController.text.trim();
                                final ice = iceController.text.trim();
                                final codePostal = codePostalController.text.trim();
                               
                                
                                // Call the method to add fournisseur with all the fields
                                await addFournisseurWithAllFields(codeFournisseur, raison_sociale, adresse, tele, ville, abreviation, ice, codePostal);
                                fetchFournisseursData();
                                Navigator.pop(context);
                                fetchFournisseursData();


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
                content: Text('Voulez-vous vraiment supprimer ce fournisseur ?'),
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
        'Fournisseurs',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, color: Colors.white),
          onPressed: fetchFournisseursData,
        ),
      ],
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: _fournisseurs.length,
            itemBuilder: (context, index) {
              final fournisseur = _fournisseurs[index];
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
                      Icons.person,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fournisseur.raisonSociale,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        fournisseur.codeFournisseur,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    fournisseur.tele,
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
                          _showEditFournisseurDialog(context, fournisseur);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final shouldDelete = await _confirmDelete(fournisseur.id);
                          if (shouldDelete == true) {
                            await deleteFournisseur(fournisseur.id);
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
        _showAddFournisseurDialog(context);
      },
      child: Icon(Icons.add, size: 30),
      backgroundColor: Colors.blue,
      shape: CircleBorder(), 
    ),
  
  
  );
  
}


void _showEditFournisseurDialog(BuildContext context, Fournisseur fournisseur) {
    final TextEditingController nameController = TextEditingController(text: fournisseur.raisonSociale);
    final TextEditingController teleController = TextEditingController(text: fournisseur.tele);

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Modifier un fournisseur'),
                content: Form(
                    key: _fournisseurKey,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            TextFormField(
                                controller: nameController,
                                decoration: InputDecoration(labelText: 'Raison Sociale'),
                                validator: (value) {
                                    if (value == null || value.isEmpty) {
                                        return 'Raison Sociale requis';
                                    }
                                    return null;
                                },
                            ),
                            TextFormField(
                                controller: teleController,
                                decoration: InputDecoration(labelText: 'Téléphone'),
                                validator: (value) {
                                    if (value == null || value.isEmpty) {
                                        return 'Téléphone requis';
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
                            if (_fournisseurKey.currentState!.validate()) {
                                final raison_sociale = nameController.text.trim();
                                final tele = teleController.text.trim();
                                await updateFournisseur(fournisseur.id, raison_sociale, tele);
                                fetchFournisseursData();
                                Navigator.pop(context);
                                fetchFournisseursData();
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

class Fournisseur {
  final int id;
  final String raisonSociale;
  final String codeFournisseur;
  final String tele;

  Fournisseur({
    required this.id,
    required this.raisonSociale,
    required this.codeFournisseur,
    required this.tele,
  });

  factory Fournisseur.fromJson(Map<String, dynamic> json) {
    return Fournisseur(
      id: json['id'],
      raisonSociale: json['raison_sociale'],
      codeFournisseur: json['CodeFournisseur'],
      tele: json['tele'],
    );
  }
}

