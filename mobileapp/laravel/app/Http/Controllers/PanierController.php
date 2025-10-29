<?php

namespace App\Http\Controllers;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use App\Models\Panier;
use App\Models\Produit;
use Auth;

class PanierController extends Controller
{
    public function addToPanier(Request $request, $ProduitId)
    {
        $panier = Panier::findOrNew($request->session()->get('panier_id'));
        $produit = Produit::findOrFail($ProduitId);

        $panier->produits()->attach($produit->id, ['quantity' => $request->quantity]);
        
        $request->session()->put('panier_id', $panier->id);

        return response()->json(['message' => 'Produit ajouté au panier avec succès.'], 201);
    }

    public function showPanier(Request $request)
    {
        $panier = Panier::findOrNew($request->session()->get('panier_id'));

        return response()->json(['panier' => $panier], 200);
    }

    public function removeFromPanier($ProduitId)
    {
        try {
            // Récupérer l'utilisateur authentifié
            $user = Auth::user();
    
            if (!$user) {
                return response()->json(['message' => 'Utilisateur non authentifié.'], 401);
            }
    
            // Récupérer le panier de l'utilisateur
            $panier = $user->panier;
    
            if (!$panier) {
                return response()->json(['message' => 'Panier non trouvé pour cet utilisateur.'], 404);
            }
    
            // Détacher le produit du panier
            $panier->produits()->detach($ProduitId);
    
            return response()->json(['message' => 'Produit retiré du panier avec succès.'], 200);
        } catch (\Exception $e) {
            // Gérer les erreurs
            return response()->json(['message' => 'Erreur lors de la suppression du produit du panier.'], 500);
        }
    }


   

    public function destroy()
    {
        try {
            // Récupérer l'utilisateur authentifié
            $user = Auth::user();
    
            if (!$user) {
                return response()->json(['message' => 'Utilisateur non authentifié.'], 401);
            }
    
            // Rechercher le panier de l'utilisateur
            $panier = $user->panier;
    
            // Vérifier si l'utilisateur a un panier
            if (!$panier) {
                return response()->json(['message' => 'L\'utilisateur n\'a pas de panier.'], 404);
            }
    
            // Supprimer le panier
            $panier->delete();
    
            return response()->json(['message' => 'Panier supprimé avec succès'], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
    
}
