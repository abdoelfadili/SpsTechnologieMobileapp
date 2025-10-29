<?php

namespace App\Http\Controllers;
use Carbon\carbon;
use Illuminate\Http\Request;
use App\Models\Bon_Livraison;
use App\Models\Livreur;
use App\Models\Commande;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\Validator;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\Auth;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Exception;

class BonLivraisonController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        try {
            $livraison = Bon_Livraison::with('client','commande')->get();
            $count = Bon_Livraison::count();
            return response()->json(['message' => 'Liste des Bon Livraison récupérée avec succès', 'livraison' =>  $livraison, 'count' => $count], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }


    // public function getbydate($date)
    // {
    //     try {
    //         $userId = Auth::id(); // Get the ID of the currently authenticated user
            
    //         $bl = Bon_Livraison::with('client', 'commande')
    //                            ->where('date', $date)
    //                            ->where('user_id', $userId) // Add the condition for livreur_id
    //                            ->get();
    //         $count = $bl->count();
    
    //         return response()->json([
    //             'message' => 'Liste des Bon Livraison récupérée avec succès',
    //             'livraison' => $bl,
    //             'count' => $count
    //         ], 200);
    //     } catch (\Exception $e) {
    //         return response()->json(['error' => $e->getMessage()], 500);
    //     }
    // }

        public function getbydate($date)
    {
        try {
            $userId = Auth::id(); // Get the ID of the currently authenticated user
            
            // Find the livreur_id associated with the current user
            $livreurId = Livreur::where('user_id', $userId)->value('id');

            if (!$livreurId) {
                return response()->json(['error' => 'No associated delivery person found for the user.'], 404);
            }

            // Retrieve Bon Livraison records associated with the livreur
            $bl = Bon_Livraison::with('client', 'commande')
                ->where('date', $date)
                ->whereHas('commande.chargements', function ($query) use ($livreurId) {
                    $query->where('livreur_id', $livreurId);
                })
                ->get();

            $count = $bl->count();

            return response()->json([
                'message' => 'Liste des Bon Livraison récupérée avec succès',
                'livraison' => $bl,
                'count' => $count
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }

    

    public function AddCurrentdate($id)
{
    try {
        $livraison = Bon_Livraison::findOrFail($id);
        $currentDate = Carbon::now()->format('Y-m-d H:i');
        $livraison->dateLivraisonReelle = $currentDate;
        $livraison->save();

        return response()->json(['livraison' => $livraison], 200);
    } catch (ModelNotFoundException $e) {
        return response()->json(['error' => 'Bon Livraison not found.'], 404);
    } catch (Exception $e) {
        return response()->json(['error' => 'Failed to update livraison.'], 500);
    }
}

    



    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        try {
            // Messages de validation personnalisés
            $messages = [
                'reference.required' => 'Le champ référence est requis.',
                'date.required' => 'Le champ date est requis.',
                'commande_id.required' => 'Le champ commande est requis.',
            ];
    
            // Validation des champs de la requête
            $validator = Validator::make($request->all(), [
                'reference' => 'required|string|max:255',
                'date' => 'required|date',
                'commande_id' => 'required|exists:commandes,id',
            ], $messages);
    
            // Si la validation échoue, retourner les erreurs
            if ($validator->fails()) {
                return response()->json(['error' => $validator->errors()], 400);
            }
    
            // Récupérer la commande correspondante à l'ID envoyé
            $commande = Commande::findOrFail($request->commande_id);
    
            // Créer la livraison en utilisant les données de la requête
            $livraisonData = $request->all();
            $livraisonData['user_id'] = auth()->id(); // Initialisation de user_id avec l'ID de l'utilisateur authentifié
            $livraisonData['client_id'] = $commande->client_id;
    
            $livraison = Bon_Livraison::create($livraisonData);
    
            // Retourner une réponse JSON avec succès
            return response()->json(['message' => 'Livraison ajoutée avec succès', 'bon_livraison' => $livraison], 200);
        } catch (\Exception $e) {
            // En cas d'erreur, retourner un message d'erreur
            return response()->json(['error' => 'Erreur lors de l\'ajout de la livraison : ' . $e->getMessage()], 500);
        }
    }
    
    
    
    
    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $livraison = Bon_Livraison::with('client')->findOrFail($id);
        return response()->json(['livraison' => $livraison]);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Bon_Livraison $bon_Livraison)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        try {
            // Récupérez la livraison à mettre à jour
            $livraison = Bon_Livraison::findOrFail($id);
    
            // Validez les données de la requête
            $validator = Validator::make($request->all(), [
                'reference' => 'required',
                'date' => 'required',
                'commande_id' => 'required',
                'user_id' => 'required',
            ]);
    
            if ($validator->fails()) {
                return response()->json(['error' => $validator->errors()], 400);
            }
    
            // Récupérez la commande associée à l'ID de la commande envoyée dans la requête
            $commande = Commande::findOrFail($request->commande_id);
    
            // Utilisez l'ID du client de la commande pour remplir automatiquement client_id
            $request->merge(['client_id' => $commande->client_id]);
    
            // Mettez à jour la livraison avec les données de la requête
            $livraison->update($request->all());
    
            return response()->json(['message' => 'Livraison mise à jour avec succès', 'bon livraison' => $livraison], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
    

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Bon_Livraison $id)
    {
        try {
            // $this->authorize('delete', Bon_Livraison::class);
            $livraison = Bon_Livraison::findOrFail($id);
            $livraison->delete();

            return response()->json(['message' => 'livraison supprimée avec succès'], 200);
        } catch (AuthorizationException $e) {
            return response()->json(['error' => 'Vous n\'avez pas l\'autorisation de supprimer cette livraison.'], 403);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        } catch (QueryException $e) {
            return response()->json(['error' => 'Impossible de supprimer ce livraison car il a des ligne livraison associées.'], 400);
        }
    }
}