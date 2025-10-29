<?php
use App\Http\Controllers\CalibreController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\CategorieController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DevisController;
use App\Http\Controllers\LigneDevisController;
use App\Http\Controllers\FactureController;
use App\Http\Controllers\BonLivraisonController;
use App\Http\Controllers\ChargementCommandeController;
use App\Http\Controllers\ClientController;
use App\Http\Controllers\CommandeController;
use App\Http\Controllers\FournisseurController;
use App\Http\Controllers\LigneFactureController;
use App\Http\Controllers\ProduitController;
use App\Http\Controllers\LigneCommandeController;
use App\Http\Controllers\LivreurController;
use App\Http\Controllers\PanierController;
use App\Http\Controllers\VehiculeController;
use PharIo\Manifest\AuthorCollectionIterator;
use App\Http\Controllers\ZoneController;
/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Route::middleware('auth:sanctum')->get('/livreur', function (Request $request) {
//     return $request->user();
// });

Route::get('/livreur/dashboard', function (Request $request) {
    return $request->user();
});



Route::post("/login",[AuthController::class,'login']);
Route::post("/register",[AuthController::class,'register']);


    Route::middleware('auth:sanctum')->group(function(){
   
    Route::apiResource('/devises', DevisController::class);
    Route::apiResource('/lignedevis', LigneDevisController::class);
    Route::get('devises/{devisId}/lignedevis', [DevisController::class, 'lignedevis']);
    Route::apiResource('/factures', FactureController::class);
    Route::apiResource('/categories', CategorieController::class);
    Route::apiResource('/produits', ProduitController::class);
    Route::apiResource('/panier', PanierController::class);
    Route::apiResource('/lignefactures', LigneFactureController::class);
    Route::apiResource('/livraisons', BonLivraisonController::class);
    Route::get('/livraisons/date/{date}', [BonLivraisonController::class,'getbydate']);
    Route::put('/livraisons/currentdate/{id}', [BonLivraisonController::class,'AddCurrentdate']);
    Route::post("/logout",[AuthController::class,'logout']);
    Route::get("/user",[AuthController::class,'user']);
    Route::get("/users",[AuthController::class,'users']);
    Route::apiResource('/clients', ClientController ::class);
    Route::apiResource('/fournisseurs', FournisseurController ::class);
    Route::apiResource('/livreurs', LivreurController ::class);
    Route::apiResource('/commandes', CommandeController::class);
    Route::apiResource('/vehicules', VehiculeController::class);
    Route::apiResource('/chargementCommandes', ChargementCommandeController::class);
    Route::put('/commandes/status/{id}', [CommandeController::class,'updateStatuts']);
    Route::get('/commandes/ttc/{id}', [CommandeController::class,'calculateTTCPourCommande']);
    Route::apiResource('/zones', ZoneController::class);
    Route::apiResource('/calibres', CalibreController::class);
    Route::apiResource('/categories', CategorieController::class);
    Route::get('/produits/categorie_id/{category_id}', [ProduitController::class, 'getbyCategorie']);
    Route::apiResource('/ligneCommande', LigneCommandeController::class);
    Route::apiResource('/paniers', PanierController::class);
    Route::delete('/panier/produits/{productId}', [PanierController::class,'removeFromPanier']);
    Route::delete('/panier/produits', [PanierController::class,'destroy']);
    Route::get('/produit/panier', [ProduitController::class, 'productCart']);
    Route::get('/commande/details/{id}', [CommandeController::class,'show']);
    Route::get('/commande/produits/{id}', [CommandeController::class,'LoadPrdoducts']);
    Route::post('/produit/panier/add/{id}', [ProduitController::class, 'addProducttoCart']) ;
    Route::put('/produit/panier/updatequantity/{id}', [ProduitController::class, 'updateCartProductQuantity']) ;
    Route::get("/users",[AuthController::class,'users']);

});
Route::apiResource('/chargementCommandes', ChargementCommandeController::class);
// Route::get('/commande/details/{id}', [CommandeController::class,'show']);
// Route::get('/produits/categorie_id/{category_id}', [ProduitController::class, 'getbyCategorie']);
// Route::apiResource('/produits', ProduitController::class);
// Route::apiResource('/categories', CategorieController::class);







