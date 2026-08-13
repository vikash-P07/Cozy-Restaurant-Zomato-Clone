<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DocumentHistory extends Model
{
    use HasFactory;

    protected $table = 'document_histories';

    protected $fillable = [
        'document_id',
        'old_file_path',
        'new_file_path',
        'status',
        'action',
        'remarks',
        'action_by_type',
        'action_by_id'
    ];

    public function document()
    {
        return $this->belongsTo(Document::class, 'document_id');
    }

    public function actionBy()
    {
        return $this->belongsTo(User::class, 'action_by_id');
    }
}
