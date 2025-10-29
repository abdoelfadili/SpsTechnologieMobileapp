import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'passerCommande.dart';
import 'package:data_table_2/data_table_2.dart';
class Panier{

  int id;

  Panier({required this.id});
}
class PanierScreen extends StatefulWidget {
  PanierScreen({
  this.selectedClient,
   this.dateCommande,
   this.paymentMode,
});

final int? selectedClient;
final String? dateCommande;
final String? paymentMode;

  @override
  _PanierScreenState createState() => _PanierScreenState();
}

class _PanierScreenState extends State<PanierScreen> {
  List<Order> _orders = [];
  int commandeId = 0;
  String? token;
  Map<String, dynamic>? cartData;
  Inputs? _inputs;  
  int _currentIndex=0;



  @override
  void initState() {
    super.initState();
    loadToken();
  }

  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      token = prefs.getString('authToken');
    });
    fetchCart();
    
  }

Future<void> removeFromCart(int productId) async {
  try {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final response = await http.delete(
      Uri.parse('http://192.168.137.1:8000/api/panier/produits/$productId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        if (cartData != null && cartData!['produits'] != null) {
          // Supprimez le produit de la liste des produits du panier
          cartData!['produits'].removeWhere((product) => product['id'] == productId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produit retiré du panier avec succès.')),
      );
    } else {
      print('Échec de suppression  : ${response.body}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de suppression du produit du panier.')),
      );
    }
  } catch (e) {
    print('Erreur lors de la suppression du produit du panier : $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Erreur lors de la suppression du produit du panier.')),
    );
  }
}





  Future<void> fetchCart() async {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    setState(() {
      cartData = null;
    });

    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/produit/panier'),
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

  Future<void> updateProductQuantity(int productId, int newQuantity) async {
    try {
      final response = await http.put(
        Uri.parse('http://192.168.137.1:8000/api/produit/panier/updatequantity/$productId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'quantity': newQuantity}),
      );

      if (response.statusCode == 200) {
        setState(() {
          var productIndex = cartData!['produits'].indexWhere((element) => element['id'] == productId);
          if (productIndex != -1) {
            cartData!['produits'][productIndex]['pivot']['quantity'] = newQuantity;
          }
        });
      } else {
        throw Exception('Échec de la mise à jour de la quantité du produit');
      }
    } catch (e) {
      print('Erreur lors de la mise à jour de la quantité du produit: $e');
    }
  }
        Future<void> ViderPanier() async {
        try {
          if (token == null) {
            throw Exception('Token non trouvé.');
          }

          final response = await http.delete(
      Uri.parse('http://192.168.137.1:8000/api/panier/produits'), // Assurez-vous que l'ID est correctement inséré dans l'URL
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

          if (response.statusCode == 200) {
            setState(() {
           
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(' avec succès.')),
            );
          } else {
            print('Échec de suppression  : ${response.body}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Échec de suppression .')),
            );
          }
        } catch (e) {
          print('Erreur lors de la suppression : $e');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la suppression .')),
          );
        }
        fetchCart();
      }


  Future<void> addOrder(int? clientId, String? dateCommande, String? modePayement) async {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final response = await http.post(
      Uri.parse('http://192.168.137.1:8000/api/commandes'),
      headers: {
        'Content-Type':'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'client_id': clientId,
        'dateCommande': dateCommande,
        'mode_payement': modePayement,
      }),
    );

    if (response.statusCode == 200) {
      final newOrderData = jsonDecode(response.body);
      final newOrderId = newOrderData['commande']['id'];
      setState(() {
        _orders.add(Order.fromJson(newOrderData['commande']));
        commandeId = newOrderId;
      });

      if (cartData != null && cartData!['produits'] != null) {
        for (var product in cartData!['produits']) {
          await addLineOrder(commandeId, product);
        }
      }
    } else {
      throw Exception('Échec de l\'ajout de la commande');
    }
    ViderPanier();
  }

  Future<void> addLineOrder(int commandeId, Map<String, dynamic> product) async {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }
    var pivot = product['pivot'];

    final response = await http.post(
      Uri.parse('http://192.168.137.1:8000/api/ligneCommande'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'produit_id': product['id'],
        'commande_id': commandeId,
        'prix_unitaire': product['prix_vente'],
        'quantite': pivot['quantity'],
      }),
    );

    if (response.statusCode == 200) {
      final newLigneCommandeData = jsonDecode(response.body);
      setState(() {
        _orders.add(Order.fromJson(newLigneCommandeData['ligneCommande']));
      });
    } else {
      throw Exception('Échec de l\'ajout de la ligne de commande');
    }
     
  }

  @override
Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panier'),
        backgroundColor: Colors.blue,
         actions: [
          ElevatedButton(
            onPressed: () async {
              await ViderPanier();
            },
            child: Text('vider panier'),
          ),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: _buildBody(context),
);
  }


  Widget _buildBody(BuildContext context) {
    if (cartData == null) {
      return Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        _buildCartList(),
        _buildCheckoutButton(),
        SizedBox(height: 16),
      ],
    );
  }
Widget _buildCartList() {
    return Expanded(
      child: Container(
        color: const Color.fromARGB(255, 255, 250, 250),
        child: ListView.builder(
          itemCount: cartData!['produits'].length,
          itemBuilder: (context, index) {
            var product = cartData!['produits'][index];
            var pivot = product['pivot'];
            return Card(
              child: ListTile(
                leading: Image.network(product['image_produit']),
                title: Text(product['designation']),
                subtitle: Text('Prix: ${product['prix_vente']} dhs'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Quantité: ${pivot['quantity']}'),
                    _buildEditQuantityButton(product, pivot),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
  

Widget _buildEditQuantityButton(Map<String, dynamic> product, Map<String, dynamic> pivot) {
  return SizedBox(
    width: 96,
    height: 32,
    child: Row( // Utilisation de Row pour afficher les boutons horizontalement
      children: [
        IconButton(
          icon: Icon(Icons.edit,
           color: Colors.yellow,
          ),
          onPressed: () {
            _showEditQuantityDialog(context, product, pivot);
          },
        ),
        IconButton(
          icon: Icon(Icons.delete,
           color: Colors.red,
          ),
          onPressed: () {
           removeFromCart(product['id']);
          },
        ),
      ],
    ),
  );
}

  
  void _showEditQuantityDialog(
    BuildContext context,
    Map<String, dynamic> product,
    Map<String, dynamic> pivot,
  ) {
    int updatedQuantity = pivot['quantity'];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier la quantité'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.remove),
                    onPressed: () {
                      setState(() {
                        if (updatedQuantity > 1) {
                          updatedQuantity--; // Décrémenter la valeur
                        }
                      });
                    },
                  ),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      controller: TextEditingController(text: updatedQuantity.toString()), // Définir la valeur par défaut dans le champ de texte
                      onChanged: (value) {
                        setState(() {
                          updatedQuantity = int.tryParse(value) ?? pivot['quantity'];
                        });
                      },
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () {
                      setState(() {
                        updatedQuantity++; // Incrémenter la valeur
                      });
                    },
                  ),
                ],
              );
            },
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
                updateProductQuantity(product['id'], updatedQuantity);
                Navigator.pop(context);
              },
              child: Text('Valider'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCheckoutButton() {
    return ElevatedButton(
      onPressed: () {
        _showCheckoutDialog();
      },
      child: Text('Passer Commande'),
    );
  }

  void _showCheckoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirmer la commande'),
          content: Text('Voulez-vous vraiment valider la commande?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Annuler'),
            ),
           TextButton(
              onPressed: () {
               addOrder(widget.selectedClient,widget.dateCommande, widget.paymentMode); // Appel de la fonction _checkout pour passer la commande
              Navigator.pop(context);
              },
              child: Text('Valider'),
            ),
          ],
        );
      },
    );
  }

final List<Widget> _children = [
    PasserCommande(),
       PanierScreen(
  selectedClient: 0,
  dateCommande: '',
  paymentMode:'',
),
  ];

  // Méthode pour changer l'index de la BottomNavigationBar


  
  @override
  Widget _build(BuildContext context) {
    return Scaffold(
      body: _children[_currentIndex],

    );
  }
}

class Inputs {
  final int? selectedClient;
  final String dateCommande;
  final String paymentMode;

  Inputs(this.selectedClient, this.dateCommande, this.paymentMode);

  // Autre méthode si vous ne voulez pas utiliser de constructeur :
  // void recevoirDonnees(int selectedClient, String dateCommande, String paymentMode) {
  //   // Faire quelque chose avec les données reçues
  // }
}
