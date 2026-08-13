<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

trait NormalizedResponseTrait
{
    /**
     * Return standard normalized upload response structure.
     */
    protected function uploadSuccessResponse(string $path, string $url, string $message = 'File uploaded successfully', array $extraData = []): JsonResponse
    {
        $fileName = basename($path);
        $data = array_merge([
            'url'       => $url,
            'path'      => $path,
            'file_name' => $fileName,
        ], $extraData);

        return response()->json([
            'status'    => true,
            'success'   => true,
            'message'   => $message,
            'data'      => $data,
            'url'       => $url,
            'path'      => $path,
            'file_name' => $fileName,
        ], 200);
    }

    /**
     * Return standard normalized error response structure.
     */
    protected function errorResponse(string $message = 'An error occurred', int $statusCode = 400, $errors = null): JsonResponse
    {
        return response()->json([
            'status'  => false,
            'success' => false,
            'message' => $message,
            'data'    => null,
            'errors'  => $errors,
        ], $statusCode);
    }
}
