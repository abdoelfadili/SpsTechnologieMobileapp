<?php

namespace App\Http\Controllers;
use Illuminate\Support\Facades\Storage;
use App\Models\Categorie;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
class CategorieController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        
        try {
        $categorie = Categorie::get();
        $count = Categorie::count();
        return response()->json([
            'message' => 'Liste des categorie récupérée avec succès', 'categorie' =>  $categorie,
            'count' => $count
        ], 200);
  } catch (\Exception $e) {
         return response()->json(['error' => $e->getMessage()], 500);
     }
}


public function store(Request $request)
{
    $allowedExtensions = ['jpeg', 'png', 'jpg', 'gif', 'webp', 'pdf']; // Ajouter 'pdf' aux extensions autorisées 
    $filename = '';
    // Validation
    try {
        $validator = Validator::make($request->all(), [

            'categorie' => 'required',
            'image_categorie' => 'required|image|mimes:jpeg,png,jpg,gif|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()], 400);
        }

        $categorie = new Categorie();
 
        $categorie->categorie = $request->input('categorie');

        if ($request->hasFile('image_categorie')) {
            { $extension = $request->image_categorie->extension();
                if (in_array($extension, $allowedExtensions)) {
                    $filename = 'http://192.168.137.1:8000/storage/imagesCat/' . time() . '.' . $extension;

                    $request->image_categorie->move(public_path('storage/imagesCat/'), $filename); 
                   } else { 
                       return redirect()->back()->withErrors(['Seuls les fichiers JPEG, PNG, JPG, WEBP, GIF et PDF sont autorisés.']); } }
        }

        $categorie->image_categorie = $filename;
        $categorie->save();

        return response()->json(['message' => 'Categorie ajouté avec succès', 'categorie' => $categorie], 200);
    } catch (\Exception $e) {
        return response()->json(['error' => $e->getMessage()], 500);
    }
}




}