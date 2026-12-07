<?php

namespace App\Http\Controllers;

use App\Models\FaqCategory;
use Illuminate\Http\JsonResponse;

/** docs/api/faq-v1.md: the published FAQ, public. */
class FaqController extends Controller
{
    public function __invoke(): JsonResponse
    {
        $categories = FaqCategory::query()
            ->whereHas('entries', fn ($e) => $e->where('is_published', true))
            ->with(['entries' => fn ($e) => $e->where('is_published', true)])
            ->orderBy('position')->orderBy('id')->get();

        return response()->json(['data' => $categories->map(fn (FaqCategory $c) => [
            'id' => $c->id,
            'name' => $c->name,
            'entries' => $c->entries->map(fn ($e) => ['id' => $e->id, 'question' => $e->question, 'answer' => $e->answer])->all(),
        ])->all()])->header('Cache-Control', 'public, max-age=300');
    }
}
