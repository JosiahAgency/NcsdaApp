<?php

namespace App\Http\Controllers;

use App\Models\ProgramEvent;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProgramEventController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'from' => ['nullable', 'date'],
            'to' => ['nullable', 'date'],
            'ministry' => ['nullable', 'string', 'max:120'],
            'updated_since' => ['nullable', 'date'],
        ]);

        $tz = 'Africa/Nairobi';
        $query = ProgramEvent::query()
            ->ministry($validated['ministry'] ?? null)
            ->orderBy('start_at');

        if (!empty($validated['from'])) {
            $fromUtc = CarbonImmutable::parse($validated['from'], $tz)->startOfDay()->utc();
            $query->where('start_at', '>=', $fromUtc);
        }

        if (!empty($validated['to'])) {
            $toUtc = CarbonImmutable::parse($validated['to'], $tz)->endOfDay()->utc();
            $query->where('start_at', '<=', $toUtc);
        }

        if (!empty($validated['updated_since'])) {
            $sinceUtc = CarbonImmutable::parse($validated['updated_since'])->utc();
            $query->where('updated_at', '>=', $sinceUtc);
        }

        $events = $query->get()->map(fn(ProgramEvent $e) => [
            'id' => (string)$e->id,
            'title' => $e->title,
            'description' => $e->description,
            'start' => $e->start_at?->toIso8601String(),
            'end' => $e->end_at?->toIso8601String(),
            'place' => $e->place,
            'ministry' => $e->ministry,
            'is_recurring' => $e->is_recurring,
            'recurrence_rule' => $e->recurrence_rule,
        ]);

        $ministries = ProgramEvent::query()
            ->select('ministry')
            ->distinct()
            ->orderBy('ministry')
            ->pluck('ministry');

        return response()->json([
            'events' => $events,
            'ministries' => $ministries,
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }
}
