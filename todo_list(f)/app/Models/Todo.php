<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class todo extends Model
{
    protected $table = 'todo';
    protected $primaryKey = 'id_todo';
    protected $fillable = [
        'id_todo',
        'title',
        'done'
    ];

    public $timestamps = false;
}
