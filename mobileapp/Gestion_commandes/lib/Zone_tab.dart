import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ZoneTab extends StatefulWidget {
  @override
  _ZoneTabState createState() => _ZoneTabState();
}

class _ZoneTabState extends State<ZoneTab> {
  List<Zone> _zones = [];
  bool _isLoading = true;
  String? token;

  final GlobalKey<FormState> _zoneKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchZone();
  }

  Future<void> fetchZone() async {
    if (token == null) {
      print('Token non trouvé Zone.');
      return;
    } else {
      print('Token trouvé Zone.');
    }

    try {
      final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/zones'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null) {
          // Extracting the message and zones from the response
          String message = data['message'];
          List<dynamic> zones = data['zone'];

          setState(() {
            // Assuming Zone class has been updated to include other properties like created_at and updated_at
            _zones = zones.map((json) => Zone.fromJson(json)).toList();
            _isLoading = false;  // Set loading to false
          });

          // Displaying the message and zones
          print(message); // Print the message to console
          print(_zones); // Print the zones to console
        } else {
          setState(() {
            _isLoading = false;  // Set loading to false even if data is null
          });
        }
      } else {
        print('Failed to load Zones: ${response.body}');
        setState(() {
          _isLoading = false;  // Set loading to false on failure
        });
      }
    } catch (e) {
      print('Error fetching Zones: $e');
      setState(() {
        _isLoading = false;  // Set loading to false on exception
      });
    }
  }

  Future<void> deleteZone(int id) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.delete(
        Uri.parse('http://192.168.137.1:8000/api/zones/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _zones.removeWhere((Zone) => Zone.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Zone supprimée avec succès.')),
        );
      } else {
        print('Échec de suppression de la zone : ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de suppression de la zone.')),
        );
      }
    } catch (e) {
      print('Erreur lors de la suppression de la zone : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression de la zone.')),
      );
    }
  }

  Future<bool?> _confirmDelete(int id) async {
    return await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirmer la suppression'),
          content: Text('Voulez-vous vraiment supprimer cette zone ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await deleteZone(id);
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
          'Zones',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _zones.length,
              itemBuilder: (context, index) {
                final zone = _zones[index];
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
                        Icons.location_on,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      'Zone: ${zone.zone}',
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
          _showAddZoneDialog(context);
        },
        child: Icon(Icons.add, size: 30),
        backgroundColor: Colors.blue,
        shape: CircleBorder(), 
      ),
    );
  }

  void _showAddZoneDialog(BuildContext context) {
    final TextEditingController zoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Ajouter une zone'),
          content: Form(
            key: _zoneKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: zoneController,
                    decoration: InputDecoration(labelText: 'Zone'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Zone requis';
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
                if (_zoneKey.currentState!.validate()) {
                  final zone = zoneController.text.trim();
                  await addZone(zone);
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

  Future<void> addZone(String zone) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.post(
        Uri.parse('http://192.168.137.1:8000/api/zones'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'zone': zone,
        }),
      );

      if (response.statusCode == 200) {
        final newZoneData = jsonDecode(response.body);
        setState(() {
          _zones.add(Zone.fromJson(newZoneData));
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Zone ajoutée avec succès.')),
        );
      } else {
        print('Échec de l\'ajout de la zone : ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de l\'ajout de la zone.')),
        );
      }
    } catch (e) {
      print('Erreur lors de l\'ajout de la zone : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'ajout de la zone.')),
      );
    }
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
      zone: json['zone'] ?? '',
    );
  }

  @override
  String toString() {
    return 'Zone{id: $id, zone: $zone}';
  }
}
