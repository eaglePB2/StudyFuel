<?php

namespace App\Http\Controllers;

use Illuminate\Http\Response;
use Illuminate\Support\Facades\Storage;

/** Public images by random UUID name; the route allowlists `dir` and the file pattern. */
class MediaController extends Controller
{
    public function __invoke(string $dir, string $file): Response
    {
        $disk = Storage::disk('local');
        abort_unless($disk->exists("$dir/$file"), 404);

        return response($disk->get("$dir/$file"), 200, [
            'Content-Type' => 'image/jpeg',
            'Cache-Control' => 'public, max-age=31536000, immutable',
        ]);
    }
}
