<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SabbathSchedule extends Model
{
    protected $fillable = [
        'sabbath_date',
        'occasion',
        'theme',
        'scripture',
        'speaker',
        'bulletin_url',
        'order_of_service',
    ];

    protected function casts(): array
    {
        return [
            'sabbath_date' => 'date:Y-m-d',
            'sunset_start_at' => 'datetime',
            'sunset_end_at' => 'datetime',
            'order_of_service' => 'array',
        ];
    }
}
