<?php


    namespace App\Http\Controllers;

    use App\Models\Produit;
    use App\Models\Panier;

    use Illuminate\Support\Facades\Validator;
    use Illuminate\Support\Facades\Auth;
    use Illuminate\Http\Request;

    class ProduitController extends Controller
    {
        public function index()
        {
            try {
                $produits = Produit::with('categorie', 'calibre', 'user')->get();
                $count = Produit::count();

                return response()->json([
                    'message' => 'Liste des produits récupérée avec succès',
                    'produit' => $produits,
                    'count' => $count
                ], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function store(Request $request)
        {
            try {
                $validator = Validator::make($request->all(), [
                    'Code_produit' => 'required|unique:produits,Code_produit',
                    'designation' => 'required',
                    'type_quantite' => 'required',
                    'categorie_id' => 'nullable',
                    'image_produit' => 'required|image|mimes:jpeg,png,jpg,gif|max:2048',
                ]);

                if ($validator->fails()) {
                    return response()->json(['error' => $validator->errors()], 400);
                }

                $request['user_id'] = 4;
                $request['calibre_id'] = 1;

                $produit = Produit::create($request->all());

                $filename = '';
                if ($request->hasFile('image_produit')) {
                    $extension = $request->image_produit->extension();
                    $allowedExtensions = ['jpeg', 'png', 'jpg', 'gif', 'webp', 'pdf'];
                    if (in_array($extension, $allowedExtensions)) {
                        $filename = 'http://192.168.137.1:8000/storage/imagesProd/' . time() . '.' . $extension;
                        $request->image_produit->move(public_path('storage/imagesProd/'), $filename);
                    } else {
                        return response()->json(['error' => 'Seuls les fichiers JPEG, PNG, JPG, WEBP, GIF et PDF sont autorisés.'], 400);
                    }
                }

                $produit->image_produit = $filename;
                $produit->save();

                return response()->json(['message' => 'Produit ajouté avec succès', 'produit' => $produit], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function show($id)
        {
            try {
                $produit = Produit::findOrFail($id);
                return response()->json(['produit' => $produit]);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function update(Request $request, $id)
        {
            try {
                $validator = Validator::make($request->all(), [
                    'Code_produit' => 'required|unique:produits,Code_produit,' . $id,
                    'designation' => 'required',
                    'calibre_id' => 'required',
                    'type_quantite' => 'required',
                    'produit_id' => 'nullable',
                ]);

                if ($validator->fails()) {
                    return response()->json(['error' => $validator->errors()], 400);
                }

                $produit = Produit::findOrFail($id);
                $produit->update($request->all());

                return response()->json(['message' => 'Produit modifié avec succès', 'produit' => $produit], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function destroy($id)
        {
            try {
                $produit = Produit::findOrFail($id);
                $produit->delete();

                return response()->json(['message' => 'Produit supprimé avec succès'], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function getbyCategorie($category_id)
        {
            try {
                $produits = Produit::with('categorie', 'calibre', 'user')
                                    ->where('categorie_id', $category_id)
                                    ->get();
                $count = $produits->count();
        
                return response()->json([
                    'message' => 'Liste des produits récupérée avec succès',
                    'produit' => $produits,
                    'count' => $count
                ], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function productCart()
        {
            try {
                // Récupérer le panier de l'utilisateur
                $user = Auth::user();
                $panier = Panier::find($user->panier_id);
        
                // Vérifier si le panier existe
                if (!$panier) {
                    return response()->json(['error' => 'Panier non trouvé pour cet utilisateur'], 404);
                }
        
                // Récupérer les produits associés au panier
                $produits = $panier->produits()->with('categorie', 'calibre', 'user')->get();
        
                return response()->json(['panier' => $panier, 'produits' => $produits], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }
        
        public function addProductToCart(Request $request, $produitId)
        {
            try {
                $produit = Produit::find($produitId);
                if (!$produit) {
                    return response()->json(['error' => 'Produit non trouvé'], 404);
                }
        
                // Vérifier si l'utilisateur a un panier
                $user = Auth::user();
                if (!$user->panier_id) {
                    // Créer un panier pour l'utilisateur s'il n'en a pas
                    $panier = new Panier();
                    $panier->save();
                    
                    // Associer le panier à l'utilisateur
                    $user->panier_id = $panier->id;
                   $user->save();
                }
        
                // Récupérer le panier de l'utilisateur
                $panier = Panier::find($user->panier_id);
        
                // Ajouter le produit au panier
                $existingProduct = $panier->produits()->where('produit_id', $produitId)->first();
                if ($existingProduct) {
                    $existingProduct->pivot->quantity += 1;
                    $existingProduct->pivot->save();
                } else {
                    $panier->produits()->attach($produitId, ['quantity' => 1]);
                }
        
                return response()->json(['message' => 'Le produit a été ajouté au panier'], 200);
            } catch (\Exception $e) {
                return response()->json(['error' => $e->getMessage()], 500);
            }
        }

        public function updateCartProductQuantity(Request $request, $productId)
{
    try {
        $user = Auth::user();
        $panier = Panier::find($user->panier_id);

        // Vérifier si le panier existe
        if (!$panier) {
            return response()->json(['error' => 'Panier non trouvé pour cet utilisateur'], 404);
        }

        // Vérifier si le produit est présent dans le panier
        $existingProduct = $panier->produits()->where('produit_id', $productId)->first();
        if (!$existingProduct) {
            return response()->json(['error' => 'Produit non trouvé dans le panier'], 404);
        }

        // Valider la nouvelle quantité
        $validator = Validator::make($request->all(), [
            'quantity' => 'required|integer|min:1',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()], 400);
        }

        // Mettre à jour la quantité du produit dans le panier
        $existingProduct->pivot->quantity = $request->input('quantity');
        $existingProduct->pivot->save();

        return response()->json(['message' => 'Quantité du produit mise à jour avec succès'], 200);
    } catch (\Exception $e) {
        return response()->json(['error' => $e->getMessage()], 500);
    }
}

    }