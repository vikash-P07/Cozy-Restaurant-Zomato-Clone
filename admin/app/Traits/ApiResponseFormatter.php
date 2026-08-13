<?php

namespace App\Traits;

use Illuminate\Http\JsonResponse;

trait ApiResponseFormatter
{
    /**
     * Format a success JSON response.
     */
    protected function successResponse(mixed $data = null, string $message = 'Success', int $statusCode = 200, array $meta = []): JsonResponse
    {
        $pagination = null;

        if ($data instanceof \Illuminate\Pagination\LengthAwarePaginator) {
            $pagination = [
                'total' => $data->total(),
                'count' => $data->count(),
                'per_page' => $data->perPage(),
                'current_page' => $data->currentPage(),
                'total_pages' => $data->lastPage(),
            ];
            $data = $data->items();
        }

        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $data,
            'errors' => null,
            'meta' => $meta ?: (object)[],
            'pagination' => $pagination,
            'timestamp' => time(),
        ], $statusCode);
    }

    /**
     * Format an error JSON response.
     */
    protected function errorResponse(string $message = 'Error occurred', int $statusCode = 400, mixed $errors = null, array $meta = []): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $message,
            'data' => null,
            'errors' => $errors ?: (object)[],
            'meta' => $meta ?: (object)[],
            'pagination' => null,
            'timestamp' => time(),
        ], $statusCode);
    }
}
