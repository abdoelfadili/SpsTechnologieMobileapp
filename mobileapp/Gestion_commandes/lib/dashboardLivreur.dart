
import 'package:frontend/LivraisonCommande.dart';
import 'package:frontend/connexion.dart';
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
class DashboardLivreurPage extends StatefulWidget {
  @override
  _DashboardLivreurPageState createState() => _DashboardLivreurPageState();
}

class _DashboardLivreurPageState extends State<DashboardLivreurPage> {
  String? token;
  int _currentIndex = 0;
  int _livraisonsCount = 0;
  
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
    final responseLivraisons = await http.get(Uri.parse('http://192.168.137.1:8000/api/livraisons'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (responseLivraisons.statusCode == 200) {
      final LivraisonsData = jsonDecode(responseLivraisons.body);
      final LivraisonsCount = LivraisonsData['count'];

      setState(() {
        _livraisonsCount = LivraisonsCount ?? 0;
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
        // automaticallyImplyLeading: false,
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
              leading: Icon(Icons.fire_truck, color: Colors.blue),
              title: Text('Livraisons'),
              onTap: () {
                // Navigate to the clients page
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LivraisonsTab(),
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