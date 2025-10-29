<?php

namespace App\Http\Controllers;

use App\Models\Commande;
use App\Models\ligneCommande;
use Illuminate\Http\Request;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\Validator;
use Illuminate\Auth\Access\AuthorizationException;
use Carbon\carbon;


class CommandeController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        try {
        
           
        //  $commandes = Commande::with('ligneCommandes', 'statusCommandes','lignePreparationCommandes','client','chargementCommandes')->get();
         $commandes = Commande::with('ligneCommandes','client','chargements')->get();
         $count = Commande::count();
         return response()->json(['message' => 'Liste des commandes récupérée avec succès', 'commandes' =>  $commandes,
         'count' => $count,
     ],200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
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
            // Validation 
            $validator = Validator::make($request->all(), [
                'client_id' => 'required',
                'dateCommande' => 'required',
                'mode_payement' => 'nullable',
            ]);
    
            if ($validator->fails()) {
                return response()->json(['error' => $validator->errors()], 400);
            }
    
            // Création de la commande
            $reference = 'CMD' . now()->timestamp;
            $dateSaisis = Carbon::now()->format('Y-m-d H:i:s');
    
            $requestData = $request->all();
            $requestData['status'] = 'En cours';
            $requestData['reference'] = $reference;
            $requestData['dateSaisis'] = $dateSaisis;
    
            // Récupérer les lignes de commande pour la commande spécifiée
            // $lignesCommande = LigneCommande::where('commande_id', $request->input('commande_id'))->get();
    
            // // Vérifier si la commande existe
            // if ($lignesCommande->isEmpty()) {
            //     // Si la commande n'est pas trouvée, retourner une erreur
            //     return response()->json(['error' => 'La commande spécifiée n\'existe pas ou n\'a pas de lignes de commande.'], 400);
            // }
    
            // Calculer le montant TTC pour la commande en fonction de ses lignes de commande
            // $montantTTC = 0;
    
            // foreach ($lignesCommande as $ligneCommande) {
            //     // Calculer le montant TTC pour chaque ligne de commande et l'ajouter au montant total TTC de la commande
            //     $montantTTC += $this->calculateTotalTTC($ligneCommande->quantite, $ligneCommande->prix_unitaire);
            // }
    
            // Intégration du montant TTC dans les données de la commande
            // $requestData['montant_ttc'] = $montantTTC;
    
            // Création de la commande avec les données mises à jour
            $commande = Commande::create($requestData);
    
            // Retour de la réponse
            return response()->json([
                'message' => 'Commande ajoutée avec succès',
                'commande' => $commande,
                // 'montantTTC' => $montantTTC,
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
    
    


    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $commande = Commande::with('ligneCommandes','client')->findOrFail($id);
        return response()->json(['message' => 'Liste des commandes récupérée avec succès', 'commandes' =>  $commande,
    ],200);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Commande $commande)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        try {
           // $this->authorize('modify', Commande::class);
            $commande = Commande::findOrFail($id);

            $validator = Validator::make($request->all(), [
                'dateCommande' => 'nullable',
                'client_id' => 'required',
                'dateSaisis' => 'nullable',
                'status' => 'required',
               
            ]);

            if ($validator->fails()) {
                return response()->json(['error' => $validator->errors()], 400);
            }

            $commande->update($request->all());
        // } catch (AuthorizationException $e) {
        //     return response()->json(['error' => 'Vous n\'avez pas l\'autorisation de modifier cette commande.'], 403);
         } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }

  
    public function updateStatuts(Request $request, $id)
    {
        try {
            $commande = Commande::findOrFail($id);
    
            $validator = Validator::make($request->all(), [
                'status' => 'required|in:Livré,Annulé', // Ajoutez les statuts autorisés ici
            ]);
    
            if ($validator->fails()) {
                return response()->json(['error' => $validator->errors()], 400);
            }
    
            $commande->update($request->all());
    
            return response()->json(['message' => 'Statut de la commande mis à jour avec succès'], 200);
        // } catch (ModelNotFoundException $e) {
        //     return response()->json(['error' => 'Commande non trouvée'], 404);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
    

    public function calculateTotalTTC($quantity, $unitPrice)
    {
        // Tva : 20%
        $taxRate = 0.20;
    
        // Calcul du montant hors taxe
        $subtotal = $quantity * $unitPrice;
    
        // Calcul de la taxe
        $taxAmount = $subtotal * $taxRate;
    
        // Calcul du montant TTC
        $totalTTC = $subtotal + $taxAmount;
    
        return $totalTTC;
    }
    
    public function calculateTTCPourCommande($commande_id)
    {
        // Récupérer les lignes de commande pour la commande spécifiée
        $lignesCommande = LigneCommande::where('commande_id', $commande_id)->get();
    
        // Vérifier si la commande existe
        if ($lignesCommande->isEmpty()) {
            // Si la commande n'est pas trouvée, retourner 0
            return response()->json(['commande_id' => $commande_id, 'montantTTC' => 0], 200);
        }
    
        // Calculer le montant TTC pour la commande en fonction de ses lignes de commande
        $montantTTC = 0;
    
        foreach ($lignesCommande as $ligneCommande) {
            // Calculer le montant TTC pour chaque ligne de commande et l'ajouter au montant total TTC de la commande
            $montantTTC += $this->calculateTotalTTC($ligneCommande->quantite, $ligneCommande->prix_unitaire);
        }
    
        // Retourner le montant TTC de la commande
        return response()->json(['commande_id' => $commande_id, 'montantTTC' => $montantTTC], 200);
    }


    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        try {
           // $this->authorize('delete', Commande::class);
            $commande = Commande::findOrFail($id);
            $commande->delete();

            return response()->json(['message' => 'Commande supprimée avec succès'], 200);
        // } catch (AuthorizationException $e) {
        //     return response()->json(['error' => 'Vous n\'avez pas l\'autorisation de supprimer cette commande.'], 403);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        } catch (QueryException $e) {
            // Si une exception est déclenchée, cela signifie que le client a des commandes associées
            return response()->json(['error' => 'Impossible de supprimer ce commande car il a des status ou lignes associées.'], 400);
        }
    }

    public function LoadPrdoducts($commande_id){
        try {
            $ligneCommande = ligneCommande::with('produit')
                                ->where('commande_id', $commande_id)
                                ->get();
            $count = $ligneCommande->count();
    
            return response()->json([
                'message' => 'Liste des produits récupérée avec succès',
                'ligneCommande' => $ligneCommande,
                'count' => $count
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
}