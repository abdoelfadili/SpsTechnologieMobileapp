<?php

namespace App\Http\Controllers;

use App\Models\Commande;
use App\Models\Panier;
use Illuminate\Support\Facades\Auth;
use Illuminate\Http\Request;
use App\Models\ligneCommande;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\Validator;


class LigneCommandeController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $ligneCommande = ligneCommande::all();
        return response()->json(['ligneCommande' => $ligneCommande]);
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
    }

    // public function store(Request $request)
    // {
    //     // Validation 
    //     $validator = Validator::make(
    //         $request->all(),
    //         [
              
    //             'commande_id' => 'required',
    //             'prix_unitaire' => 'required',
    //         ]
    //     );
    
    //     if ($validator->fails()) {
    //         return response()->json(['error' => $validator->errors()], 400);
    //     }
    
    //     // Récupérer la quantité à partir des données pivot pour chaque produit
    //     $produits = $request->input('produits');
    
    //     // Vérifiez si le tableau produits est vide ou non défini
    //     if (!empty($produits)) {
    //         foreach ($produits as $produit) {
    //             $pivotData = $produit['pivot'];
    //             $quantite = $pivotData['quantity'];
    
    //             // Créer la ligne de commande avec les données requises
    //             $ligneCommande = new ligneCommande();
    //             $ligneCommande->quantite = $quantite;
    //             $ligneCommande->produit_id = $produit['id']; // Utilisez l'ID du produit
    //             $ligneCommande->commande_id = $request->commande_id;
    //             $ligneCommande->prix_unitaire = $request->prix_unitaire;
    
    //             // Enregistrer la ligne de commande dans la base de données
    //             $ligneCommande->save();
    //         }
    //     } else {
    //         return response()->json(['error' => 'Le tableau produits est vide ou non défini'], 400);
    //     }
    
    //     return response()->json(['message' => 'ligneCommande ajoutée avec succès'], 200);
    // }
    
    
    

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        // validation 
        $validator = Validator::make(
            $request->all(),
            [
                'quantite' => 'required',
                'produit_id' => 'required',
                'commande_id' => 'required',
                'prix_unitaire' => 'required',
            ]
        );
        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()], 400);
        } else {
            $ligneCommande = ligneCommande::create($request->all());
            return response()->json(['message' => 'ligneCommande ajouteé avec succès', 'ligneCommande' => $ligneCommande], 200);
        }
    }

 

    /**
     
    * Display the specified resource.
     */
    public function show($commandeId)
    {
        $ligneCommandes = LigneCommande::where('commande_id', $commandeId)->get();
        return response()->json(['ligneCommandes' => $ligneCommandes]);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(ligneCommande $ligneCommande)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $ligneCommande = ligneCommande::findOrFail($id);
        $validator = Validator::make(
            $request->all(),
            [
                'quantite' => 'required',
                'panier_produit_id' => 'required',
                'commande_id' => 'required',
                'prix_unitaire' => 'required',
            ]
        );
        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()], 400);
        } else {
            $ligneCommande = ligneCommande::create($request->all());
            return response()->json(['message' => 'ligneCommande modifié avec succès', 'ligneCommande' => $ligneCommande], 200);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        try {
            $ligneCommande = ligneCommande::findOrFail($id);
            $ligneCommande->delete();

            return response()->json(['message' => 'Le ligneCommande a été supprimé avec succès.'], 200);
        } catch (QueryException $e) {
            // Si une exception est déclenchée, cela signifie que le ligneCommande a des commandes associées
            return response()->json(['error' => 'Impossible de supprimer ce ligneCommande car il a des commandes associées.'], 400);
        }
    }
}