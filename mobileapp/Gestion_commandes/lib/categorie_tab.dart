import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart';
import 'package:http_parser/http_parser.dart';

class CategoriesTab extends StatefulWidget {
  @override
  _CategoriesTabState createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  List<Category> _categories = [];
  bool _isLoading = true;
  String? token;
  final GlobalKey<FormState> _productKey = GlobalKey<FormState>();
  File? _selectedImageFile;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    _loadTokenAndFetchCategories();
  }

  Future<void> _loadTokenAndFetchCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    if (token == null) {
      _showSnackBar('Erreur d\'authentification. Veuillez vous connecter.');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('http://192.168.137.1:8000/api/categories'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['categorie'] != null) {
          setState(() {
            _categories = (data['categorie'] as List)
                .map((json) => Category.fromJson(json))
                .toList();
            _isLoading = false;
          });
        }
      } else {
        _handleError('Échec lors du chargement des catégories : ${response.body}');
      }
    } catch (e) {
      _handleError('Erreur lors de la récupération des catégories : $e');
    }
  }

  Future<void> _addCategory(String name, Uint8List? imageBytes) async {
    if (token == null) {
      _handleError('Token non trouvé.');
      return;
    }

    final uri = Uri.parse('http://192.168.137.1:8000/api/categories');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['categorie'] = name;

    if (imageBytes != null) {
      request.files.add(await MultipartFile.fromBytes('image_categorie', imageBytes,
          filename: 'image.jpg', contentType: MediaType('image', 'jpeg')));
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final newCategoryData = jsonDecode(response.body);
        setState(() {
          _categories.add(Category.fromJson(newCategoryData));
        });
        _showSnackBar('Catégorie ajoutée avec succès.');
      } else {
        // _handleError('Échec de l\'ajout de la catégorie : ${response.body}');
      }
    } catch (e) {
      // _handleError('Erreur lors de l\'ajout de la catégorie : $e');
    }
  }

  Future<void> _deleteCategory(int id) async {
    if (token == null) {
      _handleError('Token non trouvé.');
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse('http://192.168.137.1:8000/api/categorie/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _categories.removeWhere((category) => category.id == id);
        });
        _showSnackBar('Catégorie supprimée avec succès.');
      } else {
        _handleError('Échec de suppression de la catégorie : ${response.body}');
      }
    } catch (e) {
      _handleError('Erreur lors de la suppression de la catégorie : $e');
    }
  }

  void _handleError(String message) {
    print(message);
    _showSnackBar(message);
    setState(() {
      _isLoading = false;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      final bytes = await pickedImage.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    } else {
      print("No image selected.");
    }
  }

  void _showAddCategoryDialog(BuildContext context) {
    final categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Ajouter une catégorie'),
          content: Form(
            key: _productKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: categoryController,
                  decoration: InputDecoration(labelText: 'Nom de la catégorie'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nom requis';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                IconButton(
                  icon: Icon(Icons.camera_alt_outlined, color: Colors.blue),
                  onPressed: _pickImage,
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
                if (_productKey.currentState!.validate()) {
                  final category = categoryController.text.trim();
                  await _addCategory(category, _selectedImageBytes);
                  _loadTokenAndFetchCategories();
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

  Future<bool?> _confirmDelete(int id) async {
    return await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirmer la suppression'),
          content: Text('Voulez-vous vraiment supprimer cette catégorie ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await _deleteCategory(id);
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
          'Catégories',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchCategories,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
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
                        Icons.category,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      category.categorie,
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
          _showAddCategoryDialog(context);
        },
        child: Icon(Icons.add, size: 30),
        backgroundColor: Colors.blue,
        shape: CircleBorder(), 
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, Category category) {
    final categoryController = TextEditingController(text: category.categorie);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Modifier la catégorie'),
          content: Form(
            key: _productKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: categoryController,
                  decoration: InputDecoration(labelText: 'Nom'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nom requis';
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
                if (_productKey.currentState!.validate()) {
                  final updatedCategory = categoryController.text.trim();
                  // Implement update logic here
                  Navigator.pop(context);
                }
              },
              child: Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }
}

class Category {
  final int? id;
  final String categorie;

  Category({
    required this.id,
    required this.categorie,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      categorie: json['categorie'],
    );
  }
}
