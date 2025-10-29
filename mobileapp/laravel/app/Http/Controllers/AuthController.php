<?php
namespace App\Http\Controllers;

use App\Models\Livreur;
use App\Models\Permission;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cookie;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Hash; // Import Hash facade
use App\Models\User;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Gate;

class AuthController extends Controller
{
    public function user()
    {
        $user = Auth::user();
        $userDetails = User::where('id', $user->id)->first();

        if ($userDetails) {
            return response()->json([
                'status' => 1,
                'user' => [
                    'email' =>  $userDetails->email,
                    'nom' =>  $userDetails->nom,
                    'prenom' =>  $userDetails->prenom,
                    'cin' => $userDetails->cin,
                    'tele' =>  $userDetails->tele,
                    'adresse' => $userDetails->adresse,
                    'photo' =>  $userDetails->photo,
                    'usertype' => $userDetails->usertype,
                ],
            ]);
        } else {
            return response()->json(['status' => 0, 'message' => 'User not found'], 404);
        }
    }

    public function users()
    {
        $users = User::where('usertype', 'L')->get();

        if ($users->isNotEmpty()) {
            $usersArray = $users->toArray();

            return response()->json([
                'status' => 1,
                'user' => $usersArray,
            ]);
        } else {
            return response()->json(['status' => 0, 'message' => 'No users found'], 404);
        }
    }

    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'email' => 'required|string|email|unique:users|max:255',
            'password' => 'required|string|min:8',
            'nom' => 'required|string|max:255',
            'prenom' => 'required|string|max:255',
            'cin' => 'required|string|unique:users|max:255',
            'tele' => 'required|string|max:255',
            'adresse' => 'required|string|max:255',
            'photo' => 'nullable|file|mimes:jpeg,png,jpg,gif|max:2048',
            'usertype' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 0,
                'message' => 'Erreur de validation',
                'errors' => $validator->errors(),
            ], 422);
        }

        $user = new User([
            'nom' => $request->nom,
            'prenom' => $request->prenom,
            'cin' => $request->cin,
            'tele' => $request->tele,
            'adresse' => $request->adresse,
            'email' => $request->email,
            'password' => Hash::make($request->password), 
            'usertype' => $request->usertype,
        ]);

        $user->save();

        if ($request->usertype === 'L') {
            $livreur = new Livreur([
                'id' => $user->id,
                'user_id' => $user->id,
                'nom' => $request->nom,
                'prenom' => $request->prenom,
                'cin' => $request->cin,
                'tele' => $request->tele,
                'adresse' => $request->adresse,
            ]);

            $livreur->save();
        }

        return response()->json([
            'status' => 1,
            'message' => 'Utilisateur enregistré avec rôle et permissions',
            'user' => $user,
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user) {
            return response()->json([
                'status'  => 0,
                'message' => 'Email pas trouvé',
            ], 400);
        }

        if ($user && !Hash::check($request->password, $user->password)) {
            return response()->json([
                'status'  => 0,
                'message' => 'mot de passe incorrecte',
            ], 400);
        }

        Auth::login($user);

        $token = $user->createToken('API_TOKEN')->plainTextToken;

        $cookie = Cookie::make('jwt', $token, 60, null, null, false, true);

        return response()->json([
            'status'    => 1,
            'message'   => 'Utilisateur connecté',
            'user'      => $user,
            'photo'     => $user->photo,
            'token'     => $token,
        ], 200)->withCookie($cookie);
    }

    public function logout()
    {
        if (Auth::check()) {
            $cookie = Cookie::forget('jwt');

            $user_id = Auth::user()->id;
            $user = User::where('id', $user_id)->first();

            if ($user) {
                $user->tokens()->delete();
            }

            return response()->json([
                'status'    => 1,
                'message'   => "User déconnecte",
            ])->withCookie($cookie);
        }

        return response()->json([
            'status'    => 0,
            'message'   => "User non authentifié",
        ]);
    }

    public function update(Request $request, $id)
    {
        $user = User::findOrFail($id);

        $validator = Validator::make($request->all(), [
            'name' => 'string|max:255',
            'email' => 'string|email|max:255',
            'photo' => 'file|mimes:jpeg,png,jpg,gif|max:2048',
            'password' => 'string|min:8',
            'role' => 'string',
            'permissions' => 'array',
            'permissions.*' => 'string|exists:permissions,name',
        ], [
            'password.min' => 'Le mot de passe doit contenir au moins 8 caractères.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 0,
                'message' => 'Erreur de validation',
                'errors' => $validator->errors(),
            ], 422);
        }

        $user->name = $request->input('name', $user->name);
        $user->email = $request->input('email', $user->email);

        if ($request->has('password')) {
            $user->password = Hash::make($request->input('password')); // Hash the password
        }

        if ($request->hasFile('photo')) {
            try {
                $photoPath = $request->file('photo')->store('public/photos');
                $user->photo = Storage::url($photoPath);
            } catch (\Exception $e) {
                return response()->json([
                    'status' => 0,
                    'message' => 'Erreur lors du stockage de la photo.',
                    'error' => $e->getMessage(),
                ], 500);
            }
        }

        $user->save();

        return response()->json([
            'status' => 1,
            'message' => 'Utilisateur mis à jour avec succès',
            'user' => $user,
        ]);
    }

    public function destroy($id)
    {
        $user = User::findOrFail($id);

        $user->delete();

        return response()->json([
            'status' => 1,
            'message' => 'Utilisateur supprimé avec succès',
        ]);
    }

    public function index()
    {
        $users = User::whereHas('roles', function ($query) {
            $query->where('name', '<>', 'admin');
        })->with('roles.permissions')->get();

        return response()->json($users, 200);
    }

    public function edit($id)
    {
        $user = User::with('roles.permissions')->findOrFail($id);

        return response()->json([
            'status' => 1,
            'user' => $user,
        ]);
    }
}
