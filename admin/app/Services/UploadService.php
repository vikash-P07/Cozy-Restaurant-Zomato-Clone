<?php

namespace App\Services;

use App\Models\Media;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Exception;

class UploadService
{
    /**
     * Upload and store file.
     */
    public function upload(UploadedFile $file, string $folder = 'uploads', ?object $model = null, string $collection = 'default'): string
    {
        $fileName = time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
        $filePath = $file->storeAs($folder, $fileName, 'public');

        if (!$filePath) {
            throw new Exception('File upload failed');
        }

        $fullPath = '/storage/' . $filePath;

        // Generate polymorphic Media record if model is provided
        if ($model) {
            Media::create([
                'model_type' => get_class($model),
                'model_id' => $model->id,
                'file_path' => $fullPath,
                'file_name' => $fileName,
                'mime_type' => $file->getClientMimeType(),
                'file_size' => $file->getSize(),
                'collection_name' => $collection,
            ]);
        }

        return $fullPath;
    }

    /**
     * Compress image using PHP GD.
     */
    public function compressAndUpload(UploadedFile $file, string $folder = 'uploads', int $quality = 75, ?object $model = null, string $collection = 'default'): string
    {
        $extension = strtolower($file->getClientOriginalExtension());
        $mime = $file->getClientMimeType();

        // If not an image, just do a normal upload
        if (!str_contains($mime, 'image') || in_array($extension, ['gif', 'svg'])) {
            return $this->upload($file, $folder, $model, $collection);
        }

        $fileName = time() . '_' . uniqid() . '.jpg';
        $tempPath = tempnam(sys_get_temp_dir(), 'img');

        // Create GD Image resource
        $image = null;
        if ($extension === 'jpeg' || $extension === 'jpg') {
            $image = @imagecreatefromjpeg($file->getRealPath());
        } elseif ($extension === 'png') {
            $image = @imagecreatefrompng($file->getRealPath());
            if ($image) {
                imagealphablending($image, true);
                imagesavealpha($image, true);
            }
        } elseif ($extension === 'webp') {
            $image = @imagecreatefromwebp($file->getRealPath());
        }

        if (!$image) {
            return $this->upload($file, $folder, $model, $collection);
        }

        // Compress and save as JPEG to temp
        imagejpeg($image, $tempPath, $quality);
        imagedestroy($image);

        // Put to storage
        $storagePath = $folder . '/' . $fileName;
        Storage::disk('public')->put($storagePath, file_get_contents($tempPath));
        @unlink($tempPath);

        $fullPath = '/storage/' . $storagePath;

        if ($model) {
            Media::create([
                'model_type' => get_class($model),
                'model_id' => $model->id,
                'file_path' => $fullPath,
                'file_name' => $fileName,
                'mime_type' => 'image/jpeg',
                'file_size' => Storage::disk('public')->size($storagePath),
                'collection_name' => $collection,
            ]);
        }

        return $fullPath;
    }

    /**
     * Delete old files.
     */
    public function deleteFile(string $url): bool
    {
        $path = str_replace('/storage/', '', $url);
        if (Storage::disk('public')->exists($path)) {
            // Remove Media record if exists
            Media::where('file_path', $url)->delete();
            return Storage::disk('public')->delete($path);
        }
        return false;
    }
}
