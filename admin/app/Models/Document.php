<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Document extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'documents';

    protected $fillable = [
        'documentable_type',
        'documentable_id',
        'document_type',
        'document_number',
        'file_path',
        'file_name',
        'mime_type',
        'file_size',
        'status',
        'rejection_reason',
        'expiry_date',
        'verified_by',
        'verified_at'
    ];

    protected $casts = [
        'expiry_date' => 'date',
        'verified_at' => 'datetime',
    ];

    // Morph relationship (Restaurant or DeliveryPartner or User)
    public function documentable()
    {
        return $this->morphTo();
    }

    // Admin who verified
    public function verifier()
    {
        return $this->belongsTo(User::class, 'verified_by');
    }

    // Version & Audit history logs
    public function histories()
    {
        return $this->hasMany(DocumentHistory::class, 'document_id')->orderBy('created_at', 'desc');
    }

    // Helper accessor for full file URL
    public function getFileUrlAttribute()
    {
        if (filter_var($this->file_path, FILTER_VALIDATE_URL)) {
            return $this->file_path;
        }
        return asset('storage/' . $this->file_path);
    }
}
