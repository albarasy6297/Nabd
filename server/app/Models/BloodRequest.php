<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BloodRequest extends Model
{
    protected $fillable = ['hospital', 'blood_type', 'units', 'urgency', 'closed'];
    protected $casts = ['closed' => 'boolean', 'units' => 'integer'];

    public function pledges(): HasMany
    {
        return $this->hasMany(Pledge::class);
    }
}
