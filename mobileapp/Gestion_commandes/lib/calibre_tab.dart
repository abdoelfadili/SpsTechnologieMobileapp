import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CalibreTab extends StatefulWidget {
  @override
  _CalibreTabState createState() => _CalibreTabState();
}

class _CalibreTabState extends State<CalibreTab> {
  List<Calibre> _calibres = [];
  bool _isLoading = true;
  String? token;

  final GlobalKey<FormState> _calibreKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchCalibre();
  }

  Future<void> fetchCalibre() async {
    if (token == null) {
      print('Token non trouvé calibre.');
      return;
    } else {
      print('Token trouvé calibre.');
    }

    try {
      final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/calibres'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['calibre'] != null) {
          setState(() {
            _calibres = (data['calibre'] as List).map((json) => Calibre.fromJson(json)).toList();
            _isLoading = false;
          });
          print('calibres chargées avec succès.');
          print(_calibres);
        }
      } else {
        print('Échec lors du chargement des calibres : ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des calibres : $e');
    }
  }

  Future<void> deleteCalibre(int id) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.delete(
        Uri.parse('http://192.168.137.1:8000/api/calibres/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _calibres.removeWhere((calibre) => calibre.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Calibre supprimé avec succès.')),
        );
      } else {
        print('Échec de suppression du calibre : ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de suppression du calibre.')),
        );
      }
    } catch (e) {
      print('Erreur lors de la suppression du calibre : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression du calibre.')),
      );
    }
  }

  Future<bool?> _confirmDelete(int id) async {
    return await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirmer la suppression'),
          content: Text('Voulez-vous vraiment supprimer ce calibre ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await deleteCalibre(id);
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
          'Calibre',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _calibres.length,
              itemBuilder: (context, index) {
                final calibre = _calibres[index];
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
                        Icons.format_list_numbered,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Calibre: ${calibre.calibre}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddCalibreDialog(context);
        },
        child: Icon(Icons.add, size: 30),
        backgroundColor: Colors.blue,
        shape: CircleBorder(), 
      ),
    );
  }

  void _showAddCalibreDialog(BuildContext context) {
    final TextEditingController calibreController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Ajouter un calibre'),
          content: Form(
            key: _calibreKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: calibreController,
                    decoration: InputDecoration(labelText: 'Calibre'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Calibre requis';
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
                if (_calibreKey.currentState!.validate()) {
                  final calibre = calibreController.text.trim();
                  await addCalibre(calibre);
                  Navigator.pop(context);
                }
              },
              child: Text('Ajouter'),
            ),
          ],
        );
      },
    );
  }

  Future<void> addCalibre(String calibre) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.post(
        Uri.parse('http://192.168.137.1:8000/api/calibres'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'calibre': calibre,
        }),
      );

      if (response.statusCode == 200) {
        final newCalibreData = jsonDecode(response.body);
        setState(() {
          _calibres.add(Calibre.fromJson(newCalibreData));
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Calibre ajouté avec succès.')),
        );
      } else {
        print('Échec de l\'ajout du calibre : ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de l\'ajout du calibre.')),
        );
      }
    } catch (e) {
      print('Erreur lors de l\'ajout du calibre : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'ajout du calibre.')),
      );
    }
  }
}

class Calibre {
  final int id;
  final String calibre;

  Calibre({
    required this.id,
    required this.calibre,
  });

  factory Calibre.fromJson(Map<String, dynamic> json) {
    return Calibre(
      id: json['id'],
      calibre: json['calibre'] ?? '',
    );
  }
}
