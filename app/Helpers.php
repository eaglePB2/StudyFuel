<?php

if (!function_exists('resp')) {
    function resp(array $data = null, string $message = '', bool $success = true)
    {
        return response()->json([
            'success' => $success,
            'message' => $message,
            'data' => $data,
        ]);
    }
}


