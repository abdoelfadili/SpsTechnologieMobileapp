import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:typed_data';
import 'package:path/path.dart' as path;
import 'package:http/http.dart';
class ClientsTab extends StatefulWidget {
  @override
  _ClientsTabState createState() => _ClientsTabState();
}

class _ClientsTabState extends State<ClientsTab> {
  List<Client> _clients = [];
  final GlobalKey<FormState> _clientKey = GlobalKey<FormState>();
  bool _isLoading = true;
  String? token;
  List<Zone> _zones = []; // Appel de la méthode pour charger les zones
  int? selectedZone;
  Uint8List? _selectedImagePath;
  Uint8List? _selectedImagePathBytes;

  @override
  void initState() {
    super.initState();
    loadToken();
  }
  Future<void> loadToken() async {
    // Charger le token depuis SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchClientsData();
    await fetchZones(); 

  }

  Future<void> fetchZones() async {
    if (token == null) {
      print('Token non trouvé zone.');
      return;
    }else{
      print('Token trouvé zone.');
    }

    try {
      final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/zones'), // Endpoint pour récupérer les zones
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['zone'] != null) {
          setState(() {
            _zones = (data['zone'] as List).map((json) => Zone.fromJson(json)).toList();
          });
          // Afficher un message de succès
          print('Zones chargées avec succès.');
          print(_zones);
        }
      } else {
        print('Échec lors du chargement des zones : ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des zones : $e');
    }
  }

  
Future<void> fetchClientsData() async {
    if (token == null) {
        print('Token non trouvé clientsdata.');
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
        final List<Client> fetchedClients = await fetchClients();
        setState(() {
            _clients = fetchedClients;
            _isLoading = false;
        });
    } catch (e) {
        print('Erreur lors de la récupération des clients : $e');
        setState(() {
        _isLoading = false;
      });
  
    }
}
// 
Future<List<Client>> fetchClients() async {
    if (token == null) {
        throw Exception('Token non trouvé clients.');
    }

    final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/clients'),
        headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
        },
    );

    print('Received JSON: ${response.body}'); // Imprimez le format JSON dans la console

    if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['client'] != null) {
            // Conversion en liste de clients
            return (data['client'] as List).map((json) => Client.fromJson(json)).toList();
        } else {
            throw Exception('Aucune donnée de clients trouvée.');
        }
    } else {
        throw Exception('Échec lors du chargement des clients : ${response.body}');
    }
}

// 
// Future<void> addClient(String raison_sociale, String tele) async {
//     try {
//         if (token == null) {
//             throw Exception('Token non trouvé addclients.');
//         }

//         final response = await http.post(
//             Uri.parse('http://192.168.137.1:8000/api/clients'),
//             headers: {
//                 'Content-Type': 'application/json',
//                 'Authorization': 'Bearer $token',
//             },
//             body: jsonEncode({
//                 'raison_sociale': raison_sociale,
//                 'tele': tele,
//             }),
//         );

//         if (response.statusCode == 201) {
//             final newClientData = jsonDecode(response.body);
//             setState(() {
//                 _clients.add(Client.fromJson(newClientData));
//             });
//             ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Client ajouté avec succès.')),
//             );
//         } else {
//             print('Échec de l\'ajout du client : ${response.body}');
//             ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Échec de l\'ajout du client.')),
//             );
//         }
//     } catch (e) {
//         print('Erreur lors de l\'ajout du client : $e');
//         ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Erreur lors de l\'ajout du client.')),
//         );
//     }
// }

Future<void> deleteClient(int? id) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé dc.');
        }

        final response = await http.delete(
            Uri.parse('http://192.168.137.1:8000/api/clients/$id'),
            headers: {
                'Authorization': 'Bearer $token',
            },
        );

        if (response.statusCode == 200) {
            setState(() {
                _clients.removeWhere((client) => client.id == id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Client supprimé avec succès.')),
            );
        } else {
       
        }
    } catch (e) {
        print('Erreur lors de la suppression du client : $e');
}
}

Future<void> updateClient(int? id, String raison_sociale, String tele) async {
    try {
        if (token == null) {
            throw Exception('Token non trouvé uc.');
        }

        final response = await http.put(
            Uri.parse('http://192.168.137.1:8000/api/clients/$id'),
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
            final updatedClientData = jsonDecode(response.body);
            setState(() {
                final clientIndex = _clients.indexWhere((client) => client.id == id);
                if (clientIndex != -1) {
                    _clients[clientIndex] = Client.fromJson(updatedClientData);
                }
            });
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Client mis à jour avec succès.')),
            );
        } else {
            print('Échec de la mise à jour du client : ${response.body}');
         
           
        }
    } catch (e) {
        print('Erreur lors de la mise à jour du client : $e');
      
    }
}

void _pickImage() async {
  final picker = ImagePicker();
  final pickedImage = await picker.pickImage(source: ImageSource.gallery);

  if (pickedImage!= null) {
    // Read the image file as bytes
    final bytes = await pickedImage.readAsBytes();
    // Convert the bytes to Uint8List
    _selectedImagePathBytes = bytes;
    // Optionally, you can also convert the Uint8List to a Base64 string if needed
    final base64Image = base64Encode(bytes);
    print("Image picked: ${pickedImage.path}");
  } else {
    print("No image selected.");
  }
}

Future<void> addClientWithAllFields(String codeClient, String raisonSociale, String adresse, String tele, String ville, String abreviation, String typeClient, String categorie, String ice, String codePostal, int? zoneId,Uint8List? imageBytes) async {
  try {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final uri = Uri.parse('http://192.168.137.1:8000/api/clients');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['CodeClient'] = codeClient
      ..fields['raison_sociale'] = raisonSociale
      ..fields['adresse'] = adresse
      ..fields['tele'] = tele
      ..fields['ville'] = ville
      ..fields['abreviation'] = abreviation
      ..fields['type_client'] = typeClient
      ..fields['categorie'] = categorie
      ..fields['ice'] = ice
      ..fields['code_postal'] = codePostal
      ..fields['zone_id'] = zoneId?.toString() ?? '';

   if (imageBytes!= null) {
      request.files.add(await MultipartFile.fromBytes('logoC', imageBytes, filename: 'image.jpg'));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final newClientData = jsonDecode(response.body);
      setState(() {
        _clients.add(Client.fromJson(newClientData));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Client ajouté avec succès.')),
      );
    } else {
      print('Échec de l\'ajout du client : ${response.body}');
    }
  } catch (e) {
    print('Erreur lors de l\'ajout du client : $e');
  }
}


void _showAddClientDialog(BuildContext context) {
    final TextEditingController codeClientController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    final TextEditingController adresseController = TextEditingController();
    final TextEditingController teleController = TextEditingController();
    final TextEditingController villeController = TextEditingController();
    final TextEditingController abreviationController = TextEditingController();
    final TextEditingController typeClientController = TextEditingController();
    final TextEditingController categorieController = TextEditingController();
    final TextEditingController iceController = TextEditingController();
    final TextEditingController codePostalController = TextEditingController();
 

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Ajouter un client'),
                content: Form(
                    key: _clientKey,
                    child: SingleChildScrollView(
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                              TextFormField(
                                  controller: codeClientController,
                                  decoration: InputDecoration(labelText: 'CodeClient'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'CodeClient requis';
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
                                  controller: typeClientController,
                                  decoration: InputDecoration(labelText: 'Type Client'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Type Client requis';
                                      }
                                      return null;
                                  },
                              ),
                              TextFormField(
                                  controller: categorieController,
                                  decoration: InputDecoration(labelText: 'Catégorie'),
                                  validator: (value) {
                                      if (value == null || value.isEmpty) {
                                          return 'Catégorie requis';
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
                              
DropdownButtonFormField<int>(
  value: selectedZone,
  items: _zones.map((zone) {
    return DropdownMenuItem<int>(
      value: zone.id,
      child: Text(zone.zone),
    );
  }).toList(),
  onChanged: (int? newValue) {
    setState(() {
      selectedZone = newValue;
    });
  },
  decoration: InputDecoration(
    labelText: 'Zone',
  ),
  validator: (value) {
    if (value == null) {
      return 'Zone requise';
    }
    return null;
  },
),

    SizedBox(height: 16, ),
                // Champ pour prendre une image
              IconButton(
                 icon: Icon(Icons.camera_alt_outlined,
                 color: Colors.blue,
                 ),
                onPressed: () async {
                                 _pickImage();
   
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
                            if (_clientKey.currentState!.validate()) {
                                final codeClient = codeClientController.text.trim();
                                final raison_sociale = nameController.text.trim();
                                final adresse = adresseController.text.trim();
                                final tele = teleController.text.trim();
                                final ville = villeController.text.trim();
                                final abreviation = abreviationController.text.trim();
                                final typeClient = typeClientController.text.trim();
                                final categorie = categorieController.text.trim();
                                final ice = iceController.text.trim();
                                final codePostal = codePostalController.text.trim();
                                final zoneId = selectedZone;
                               
                                
                                // Call the method to add client with all the fields
                                await addClientWithAllFields(codeClient, raison_sociale, adresse, tele, ville, abreviation, typeClient, categorie, ice, codePostal, zoneId,_selectedImagePathBytes );
                                fetchClients();
                                Navigator.pop(context);
                                fetchClientsData();
                                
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
                content: Text('Voulez-vous vraiment supprimer ce client ?'),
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
                            fetchClientsData();
                        },
                        child: Text('Oui'),
                    ),
                ],
            );
        },
    );
}

@override
// Widget build(BuildContext context) {
//   return Scaffold(
//     appBar: AppBar(
//       title: Text('Clients'),
//       backgroundColor: Colors.blue,
//        actions: [
//           IconButton(
//             icon: Icon(Icons.refresh),
//             onPressed: fetchClientsData,
//           ),
//         ],
//     ),
//     body: _isLoading
//         ? Center(child: CircularProgressIndicator())
//         : ListView.builder(
//             itemCount: _clients.length,
//             itemBuilder: (context, index) {
//               final client = _clients[index];
//               return Card(
//                 margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
//                 child: ListTile(
//                  leading: Icon(
//                     Icons.person,
//                     color: Colors.blue,
//                   ),
//                   title: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         client.raisonSociale,
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 4.0),
//                       Text(client.zone.zone), // Display the zone name
//                     ],
//                   ),
//                   subtitle: Text(client.tele),
//                   trailing: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         icon: Icon(Icons.edit,
//                         color: Colors.yellow),
//                         onPressed: () {
//                           _showEditClientDialog(context, client);
//                         },
//                       ),
//                       IconButton(
//                         icon: Icon(Icons.delete,
//                         color: Colors.red),
//                         onPressed: () async {
//                           final shouldDelete = await _confirmDelete(client.id);
//                           if (shouldDelete == true) {
//                             await deleteClient(client.id);
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//     floatingActionButton: FloatingActionButton(
//       onPressed: () {
//         _showAddClientDialog(context);
//       },
//       child: Icon(Icons.add),
//     ),
//   );
// }

// Widget build(BuildContext context) {
//   return Scaffold(
//     appBar: AppBar(
//       title: Text(
//         'Clients',
//         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//       ),
//       backgroundColor: Colors.blue,
//       actions: [
//         IconButton(
//           icon: Icon(Icons.refresh, color: Colors.white),
//           onPressed: fetchClientsData,
//         ),
//       ],
//     ),
//     body: _isLoading
//        ? Center(child: CircularProgressIndicator())
//         : ListView.builder(
//             itemCount: _clients.length,
//             itemBuilder: (context, index) {
//               final client = _clients[index];
//               return Card(
//                 margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                 child: ListTile(
//                   leading: Icon(
//                     Icons.person,
//                     color: Colors.blue,
//                     size: 30,
//                   ),
//                   title: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         client.raisonSociale,
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         client.zone.zone,
//                         style: TextStyle(fontSize: 14),
//                       ),
//                     ],
//                   ),
//                   subtitle: Text(
//                     client.tele,
//                     style: TextStyle(fontSize: 14),
//                   ),
//                   trailing: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         icon: Icon(Icons.edit, color: Colors.yellow),
//                         onPressed: () {
//                           _showEditClientDialog(context, client);
//                         },
//                       ),
//                       IconButton(
//                         icon: Icon(Icons.delete, color: Colors.red),
//                         onPressed: () async {
//                           final shouldDelete = await _confirmDelete(client.id);
//                           if (shouldDelete == true) {
//                             await deleteClient(client.id);
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//     floatingActionButton: FloatingActionButton(
//       onPressed: () {
//         _showAddClientDialog(context);
//       },
//       child: Icon(Icons.add, size: 30),
//     ),
//   );
// }

Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text(
        'Clients',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, color: Colors.white),
          onPressed: fetchClientsData,
        ),
      ],
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: _clients.length,
            itemBuilder: (context, index) {
              final client = _clients[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                 leading: CircleAvatar(
                    backgroundImage: NetworkImage(client.imageUrl), // Use the imageUrl here
                    backgroundColor: Colors.blue,
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.raisonSociale,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        client.zone.zone,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    client.tele,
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
                          _showEditClientDialog(context, client);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final shouldDelete = await _confirmDelete(client.id);
                          if (shouldDelete == true) {
                            await deleteClient(client.id);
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
        _showAddClientDialog(context);
      },
      child: Icon(Icons.add, size: 30),
      backgroundColor: Colors.blue,
      shape: CircleBorder(), 
    ),
  
  
  );
  
}


void _showEditClientDialog(BuildContext context, Client client) {
    final TextEditingController nameController = TextEditingController(text: client.raisonSociale);
    final TextEditingController teleController = TextEditingController(text: client.tele);

    showDialog(
        context: context,
        builder: (context) {
            return AlertDialog(
                title: Text('Modifier un client'),
                content: Form(
                    key: _clientKey,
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
                            if (_clientKey.currentState!.validate()) {
                                final raison_sociale = nameController.text.trim();
                                final tele = teleController.text.trim();
                                await updateClient(client.id, raison_sociale, tele);
                                fetchClientsData();
                                Navigator.pop(context);
                                fetchClientsData();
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

class Client {
  final int id;
  final String raisonSociale;
  final String tele;
  final Zone zone;
  final String imageUrl;

  Client({
    required this.id,
    required this.raisonSociale,
    required this.tele,
    required this.imageUrl,
    required this.zone,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] ?? 0,
      raisonSociale: json['raison_sociale'],
      tele: json['tele'],
      zone: Zone.fromJson(json['zone']) ,
      imageUrl: json['logoC'] ?? '',
    );
  }
}

class Zone {
  final int id;
  final String zone;

  Zone({
    required this.id,
    required this.zone,
  });

  factory Zone.fromJson(Map<String, dynamic> json) {
    return Zone(
      id: json['id'],
      zone: json['zone'],
    );
  }
}