<?php

// Standalone script to clear Laravel bootstrap cache files
$files = [
    __DIR__ . '/../bootstrap/cache/packages.php',
    __DIR__ . '/../bootstrap/cache/services.php',
    __DIR__ . '/../bootstrap/cache/config.php',
    __DIR__ . '/../bootstrap/cache/routes-v7.php',
];

echo "<h3>Laravel Cache Clear Script</h3>";

foreach ($files as $file) {
    $realPath = realpath($file);
    if ($realPath && file_exists($realPath)) {
        if (unlink($realPath)) {
            echo "<p style='color: green;'>✓ Successfully deleted: " . htmlspecialchars(basename($realPath)) . "</p>";
        } else {
            echo "<p style='color: red;'>✗ Failed to delete: " . htmlspecialchars(basename($realPath)) . " (Check permissions)</p>";
        }
    } else {
        echo "<p style='color: gray;'>i Not found / Already cleared: " . htmlspecialchars(basename($file)) . "</p>";
    }
}

echo "<br><b>Done! Try refreshing your website now.</b>";
