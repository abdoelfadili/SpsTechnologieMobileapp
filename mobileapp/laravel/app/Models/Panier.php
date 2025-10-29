<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Panier extends Model
{
    use HasFactory;
        protected $fillable = [
        'produit_id',
        'quantity',
    ];
    
    
    public function user()
    {
        return $this->hasOne(User::class);
    }

    public function produits()
    {
        return $this->belongsToMany(Produit::class)->withPivot('quantity');
    }

    // protected static function boot()
    // {
    //     parent::boot();

    //     // Define a deleting event to delete related records
    //     static::deleting(function ($commande) {
    //         $commande->ligneCommandes()->delete();

    //     });
    // }
}

