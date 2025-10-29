
import 'package:frontend/BonLivraison_tab.dart';
import 'package:frontend/ChargementCommandes.dart';
import 'package:frontend/Vehicule_tab.dart';
import 'package:frontend/Zone_tab.dart';
import 'package:frontend/calibre_tab.dart';
import 'package:frontend/connexion.dart';
import 'package:frontend/fournisseur_tab.dart';
import 'Profile.dart';
import 'clients_tab.dart';
import 'categorie_tab.dart';
import 'package:flutter/material.dart';
import 'orders_tab.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'produits_tab.dart';
import 'passerCommande.dart';
class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String? token;
  int _currentIndex = 0;
  int _clientsCount = 0;
  int _ordersCount = 0;
  int _livraisonsCount = 0;
  int _productsCount = 0;
  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await _getApiData();
    // signOut();
  }

  @override
  void initState() {
    super.initState();
    loadToken();
  }
 Future<void> signOut() async {
    try {
      // Supposons que vous ayez une route '/api/logout' pour gérer la déconnexion
      final response = await http.post(Uri.parse('http://192.168.137.1:8000/api/logout'),
        headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      );

      if (response.statusCode == 200) {
        // La déconnexion a réussi, vous pouvez maintenant supprimer les données d'utilisateur stockées localement
        // Par exemple, si vous utilisez SharedPreferences pour stocker les tokens JWT
         SharedPreferences prefs = await SharedPreferences.getInstance();
         prefs.remove('jwt_token');
        print('Déconnexion réussie');
      } else {
        // Gérer l'échec de la déconnexion
        print('Erreur lors de la déconnexion');
      }
    } catch (error) {
      print('Erreur lors de la déconnexion: $error');
    }
  }

  Future<void> _getApiData() async {
    final responseClients = await http.get(Uri.parse('http://192.168.137.1:8000/api/clients'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
     final responseProducts = await http.get(Uri.parse('http://192.168.137.1:8000/api/produits'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
   
    final responseOrders = await http.get(Uri.parse('http://192.168.137.1:8000/api/commandes'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
final responseLivraisons = await http.get(Uri.parse('http://192.168.137.1:8000/api/livraisons'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (responseClients.statusCode == 200 && responseOrders.statusCode == 200) {
      final clientsData = jsonDecode(responseClients.body);
      final ordersData = jsonDecode(responseOrders.body);
      final productData = jsonDecode(responseProducts.body);
      final livraisonData = jsonDecode(responseLivraisons.body);
      final clientsCount = clientsData['count'];
      final ordersCount = ordersData['count'];
      final productCount = productData['count'];
      final livraisonsCount = livraisonData['count'];

      setState(() {
        _clientsCount = clientsCount ?? 0;
        _ordersCount = ordersCount ?? 0;
        _productsCount = productCount ?? 0;
        _livraisonsCount = livraisonsCount ?? 0;
      });
    } else {
      throw Exception('Failed to load data from API');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _getApiData,
          ),
        ],
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCard(
                  icon: Icons.people,
                  title: 'Nombre des Clients:',
                  value: _clientsCount.toString(),
                ),
                SizedBox(height: 16),
                _buildCard(
                  icon: Icons.shopping_cart,
                  title: 'Nombre des Commandes:',
                  value: _ordersCount.toString(),
                ),
       SizedBox(height: 16),       
                            _buildCard(
                  icon: Icons.shopping_bag,
                  title: 'Nombre des Produits:',
                  value: _productsCount.toString(),
                ),SizedBox(height: 16),
                             _buildCard(
                  icon: Icons.fire_truck,
                  title: 'Nombre des Livraisons:',
                  value: _livraisonsCount.toString(),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: 

      Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: 60, // reduced the height of the header
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                    ),
                  ),
                  Center(
                    child: Text(
                      'Menu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18, // reduced the font size
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
),

            ListTile(
              leading: Icon(Icons.people, color: Colors.blue),
              title: Text('clients'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ClientsTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
                      ListTile(
              leading: Icon(Icons.car_rental, color: Colors.blue),
              title: Text('Vehicules'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VehiculesTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
                                                  
                                                      ListTile(
              leading: Icon(Icons.fire_truck_sharp, color: Colors.blue),
              title: Text('Chargement Commandes'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BonChargementsCommandesTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
                         
                                  
                                  ListTile(
              leading: Icon(Icons.people, color: Colors.blue),
              title: Text('Fournisseurs'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FournisseursTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
                    
                       
                       ListTile(
              leading: Icon(Icons.fire_truck_sharp, color: Colors.blue),
              title: Text('Bon Livraisons'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BonLivraisonsTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          
            ListTile(
              leading: Icon(Icons.shopping_cart, color: Colors.blue),
              title: Text('commandes'),
              onTap: () {
                // Navigate to the orders page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrdersTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            ListTile(
              leading: Icon(Icons.shopping_bag, color: Colors.blue),
              title: Text('produits'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductsTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),      
                ListTile(
              leading: Icon(Icons.format_list_numbered, color: Colors.blue),
              title: Text('Calibres'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CalibreTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),      
                    ListTile(
              leading: Icon(Icons.map, color: Colors.blue),
              title: Text('Zones'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ZoneTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),      
                        ListTile(
              leading: Icon(Icons.category, color: Colors.blue),
              title: Text('Categorie'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoriesTab(),
                  ),
                );
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),      
    
               ListTile(
              leading: Icon(Icons.person, color: Colors.blue),
              title: Text('profile'),
              onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserProfilePage(
                                  
                                ),
                              ),
                            );
                          },
              
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),      
    
ListTile(
        
        leading: Icon(Icons.logout_sharp, color: Colors.redAccent),
        title: Text('Déconnexion'),
        onTap: () {
          // Action à effectuer lorsque la bouton est pressée
          signOut();
          Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Connexion(),
                  ),
                );
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
         
          ],
        ),
        
      ),
    
    
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
            
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

}