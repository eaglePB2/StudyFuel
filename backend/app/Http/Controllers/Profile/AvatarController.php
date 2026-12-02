<?php

namespace App\Http\Controllers\Profile;

use App\Http\Controllers\Controller;
use App\Http\Requests\Profile\AvatarRequest;
use App\Http\Resources\UserResource;
use App\Services\ImageService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class AvatarController extends Controller
{
    private const SIZE = 512;

    public function store(AvatarRequest $request): JsonResponse
    {
        $user = $request->user();
        $path = 'avatars/'.Str::uuid().'.jpg';

        Storage::disk('local')->put($path, ImageService::squareJpeg($request->file('avatar')->getContent(), self::SIZE, 'avatar'));
        $old = $user->avatar_path;
        $user->forceFill(['avatar_path' => $path])->save();
        $old && Storage::disk('local')->delete($old);

        return response()->json(['user' => new UserResource($user)]);
    }

    public function destroy(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->avatar_path) {
            Storage::disk('local')->delete($user->avatar_path);
            $user->forceFill(['avatar_path' => null])->save();
        }

        return response()->json(['user' => new UserResource($user)]);
    }

    public function show(string $file): Response
    {
        $disk = Storage::disk('local');
        abort_unless($disk->exists("avatars/$file"), 404);

        return response($disk->get("avatars/$file"), 200, [
            'Content-Type' => 'image/jpeg',
            'Cache-Control' => 'public, max-age=31536000, immutable',
        ]);
    }
}
