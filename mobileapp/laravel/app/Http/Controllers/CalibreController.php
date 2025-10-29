<?php

namespace App\Http\Controllers;

use App\Models\Calibre;
use Illuminate\Http\Request;

class CalibreController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        try {
            $calibre = Calibre::all();
            $count = Calibre::count();

            return response()->json([
                'message' => 'Liste des calibre récupérée avec succès', 'calibre' => $calibre,
                'count' => $count
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }

    }
    public function show($id)
    {
        $calibre = Calibre::find($id);
        return response()->json($calibre);
    }

    public function store(Request $request)
    {
        $calibre = Calibre::create($request->all());
        return response()->json($calibre, 200);
    }

    public function update(Request $request, $id)
    {
        $calibre = Calibre::findOrFail($id);
        $calibre->update($request->all());
        return response()->json($calibre, 200);
    }

    public function destroy($id)
    {
        Calibre::findOrFail($id)->delete();
        return response()->json(null, 204);
    }
}