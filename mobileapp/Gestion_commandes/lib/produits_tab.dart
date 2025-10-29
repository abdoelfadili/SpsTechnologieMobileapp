import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';
import 'dart:typed_data';
import 'package:http/http.dart';
import 'package:permission_handler/permission_handler.dart';

class ProductsTab extends StatefulWidget {
  @override
  _ProductsTabState createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  List<Product> _products = [];
  final GlobalKey<FormState> _productKey = GlobalKey<FormState>();
  bool _isLoading = true;
  String? token;
  int? selectedCategory;
  int? selectedCalibre;
  List<Category> _categories = [];
  List<Calibre> _calibres= [];
  File _selectedImage = File('path/to/your/file.txt');

  Uint8List? _selectedImagePath;
  Uint8List? _selectedImagePathBytes;

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  Future<void> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    token = prefs.getString('authToken');
    await fetchProducts();
    await fetchCategories();
    await fetchCalibre();
  }

  Future<void> fetchCategories() async {
    if (token == null) {
      print('Token non trouvé.');
      return;
    }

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
          });
          print('Catégories chargées avec succès.');
        }
      } else {
        print('Échec lors du chargement des catégories : ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des catégories : $e');
    }
  }

  Future<void> fetchCalibre() async {
    if (token == null) {
      print('Token non trouvé.');
      return;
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
            _calibres = (data['calibre'] as List)
                .map((json) => Calibre.fromJson(json))
                .toList();
          });
          print('Catégories chargées avec succès.');
        }
      } else {
        print('Échec lors du chargement des catégories : ${response.body}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des catégories : $e');
    }
  }


  Future<void> fetchProducts() async {
    if (token == null) {
      print('Token non trouvé.');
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
      final List<Product> fetchedProducts = await fetchProductsFromApi();
      setState(() {
        _products = fetchedProducts;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur lors de la récupération des produits : $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la récupération des produits.')),
      );
    }
  }

  Future<List<Product>> fetchProductsFromApi() async {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final response = await http.get(
      Uri.parse('http://192.168.137.1:8000/api/produits'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data != null && data['produit'] != null) {
        return (data['produit'] as List).map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Aucune donnée de produits trouvée.');
      }
    } else {
      throw Exception('Échec lors du chargement des produits : ${response.body}');
    }
  }



Future<void> addProduct(String Code_produit, String designation, String type_quantite, double? prix_vente, int? categoryId, int calibreId, Uint8List? imageBytes) async {
  try {
    if (token == null) {
      throw Exception('Token non trouvé.');
    }

    final uri = Uri.parse('http://192.168.137.1:8000/api/produits');
    final request = http.MultipartRequest('POST', uri)
     ..headers['Authorization'] = 'Bearer $token'
     ..fields['Code_produit'] = Code_produit
     ..fields['designation'] = designation
     ..fields['type_quantite'] = type_quantite
     ..fields['prix_vente'] = prix_vente.toString()
     ..fields['categorie_id'] = categoryId.toString()
     ..fields['calibre_id'] = calibreId.toString();

    if (imageBytes!= null) {
      request.files.add(await MultipartFile.fromBytes('image_produit', imageBytes, filename: 'image.jpg'));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final newProductData = jsonDecode(response.body);
      setState(() {
        _products.add(Product.fromJson(newProductData));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produit ajouté avec succès.')),
      );
    } else {
      // print('Erreur lors de l\'ajout du produit : ${response.body}');
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Échec de l\'ajout du produit.')),
      // );
    }
  } catch (e) {
    print('Erreur lors de l\'ajout du produit : $e');
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('Erreur lors de l\'ajout du produit.')),
    // );
  }
}



  Future<void> deleteProduct(int id) async {
    try {
      if (token == null) {
        throw Exception('Token non trouvé.');
      }

      final response = await http.delete(
        Uri.parse('http://192.168.137.1:8000/api/produits/$id'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _products.removeWhere((product) => product.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Produit supprimé avec succès.')),
        );
      } else {
        print('Échec de suppression du produit : ${response.body}');
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text('Échec de suppression du produit.')),
        // );
      }
    } catch (e) {
      print('Erreur lors de la suppression du produit : $e');
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Erreur lors de la suppression du produit.')),
      // );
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









  void _showAddProductDialog(BuildContext context) {
    final codeClientController = TextEditingController();
  final DesignationController = TextEditingController();
  final typeQuantiteController = TextEditingController();
  final prixVenteController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Ajouter un produit'),
        content: Form(
          key: _productKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: codeClientController,
                decoration: InputDecoration(labelText: 'Code produit'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Code produit requis';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: DesignationController,
                decoration: InputDecoration(labelText: 'Designation'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Designation requise';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: typeQuantiteController,
                decoration: InputDecoration(labelText: 'Type quantite'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Type quantite requis';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: prixVenteController,
                decoration: InputDecoration(labelText: 'Prix vente'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Prix vente requis';
                  }
                  return null;
                },
              ),

                         DropdownButtonFormField<int>(
                decoration: InputDecoration(labelText: 'Catégorie'),
                value: selectedCategory,
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
                items: _categories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category.id,
                    child: Text(category.categorie),
                  );
                }).toList(),
                validator: (value) {
                    if (value == null) {
                    return 'Catégorie requise';
                  }
                  return null;
                },
              ),
            
              SizedBox(height: 16, ),

              
              DropdownButtonFormField<int>(
                decoration: InputDecoration(labelText: 'Calibre'),
                value: selectedCalibre,
                onChanged: (value) {
                  setState(() {
                    selectedCalibre = value;
                  });
                },
                items: _calibres.map((calibre) {
                  return DropdownMenuItem<int>(
                    value: calibre.id,
                    child: Text(calibre.calibre),
                  );
                }).toList(),
                validator: (value) {
                    if (value == null) {
                    return 'Calibre requise';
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
      final codeClient = codeClientController.text.trim();
      final Designation = DesignationController.text.trim();
      final typeQuantite = typeQuantiteController.text.trim();
      final prixVente = double.tryParse(prixVenteController.text.trim());
      final categoryId = selectedCategory;
      // Assuming calibreId is available or set to a default value
      final calibreId = 1; // Example value, replace with actual logic

      // Pass the Uint8List for the image
     // Inside _showAddProductDialog method, when calling addProduct
await addProduct(
  codeClient,
  Designation,
  typeQuantite,
  prixVente,
  categoryId?? 0, // Provide a default value of 0 if categoryId is null
  calibreId?? 0, // Provide a default value of 0 if calibreId is null
  _selectedImagePathBytes,
);
fetchProducts();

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
          content: Text('Voulez-vous vraiment supprimer ce produit ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await deleteProduct(id);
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
        'Produits',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue,
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, color: Colors.white),
          onPressed: fetchProducts,
        ),
      ],
    ),
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: _products.length,
            itemBuilder: (context, index) {
              final product = _products[index];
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
                      Icons.shopping_bag,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    product.Code_produit,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    product.designation,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
         
                      IconButton(
                        icon: Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 24,
                        ),
                        onPressed: () async {
                          final confirmed = await _confirmDelete(product.id);
                          if (confirmed == true) {
                            await deleteProduct(product.id);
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
        _showAddProductDialog(context);
      },
      child: Icon(Icons.add, size: 30),
      backgroundColor: Colors.blue,
      shape: CircleBorder(), 
    ),
  );
}
  }


class Product {
  final int id;
  final String Code_produit;
  final String designation;
  final String type_quantite;
  final double prix_vente;
  final Category category;
  final Calibre calibre;

  Product({
    required this.id,
    required this.Code_produit,
    required this.designation,
    required this.type_quantite,
    required this.prix_vente,
    required this.category,
    required this.calibre,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      Code_produit: json['Code_produit'] ?? '',
      designation: json['designation'] ?? '',
      type_quantite: json['type_quantite'] ?? '',
      prix_vente: json['prix_vente'] != null ? double.tryParse(json['prix_vente'].toString()) ?? 0.0 : 0.0,
      category: json['category'] != null ? Category.fromJson(json['category']) : Category(id: 0, categorie: ''),
      calibre: json['calibre'] != null ? Calibre.fromJson(json['calibre']) : Calibre(id: 0, calibre: ''),
    );
  }
}

class Category {
  final int id;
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
      calibre: json['calibre'],
    );
  }
}
