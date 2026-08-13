<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class GzipCompression
{
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        if ($response->headers->has('Content-Encoding')) {
            return $response;
        }

        if ($response instanceof \Symfony\Component\HttpFoundation\BinaryFileResponse || 
            $response instanceof \Symfony\Component\HttpFoundation\StreamedResponse) {
            return $response;
        }

        $encodings = $request->getEncodings();
        if (in_array('gzip', $encodings) && function_exists('gzencode')) {
            $content = $response->getContent();
            $compressed = gzencode($content, 9);
            
            $response->setContent($compressed);
            $response->headers->set('Content-Encoding', 'gzip');
            $response->headers->set('Content-Length', strlen($compressed));
        }

        return $response;
    }
}
