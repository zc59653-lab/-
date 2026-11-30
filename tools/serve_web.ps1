param([int]$Port = 8123)

$ErrorActionPreference = 'Stop'
$webRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\build\web'))
if (-not (Test-Path -LiteralPath (Join-Path $webRoot 'index.html'))) {
    throw "Web export not found at $webRoot. Export the Web preset first."
}

$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
Write-Host "小小快遞員預覽位址：http://127.0.0.1:$Port/"
Write-Host '按 Ctrl+C 停止本機預覽伺服器。'

$mimeTypes = @{
    '.html' = 'text/html; charset=utf-8'
    '.js' = 'text/javascript; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.wasm' = 'application/wasm'
    '.pck' = 'application/octet-stream'
    '.png' = 'image/png'
    '.ico' = 'image/x-icon'
    '.svg' = 'image/svg+xml'
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $context.Response.Headers['Cross-Origin-Opener-Policy'] = 'same-origin'
        $context.Response.Headers['Cross-Origin-Embedder-Policy'] = 'require-corp'
        $context.Response.Headers['Cross-Origin-Resource-Policy'] = 'same-origin'
        $relativePath = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart('/'))
        if ([string]::IsNullOrWhiteSpace($relativePath)) { $relativePath = 'index.html' }
        $filePath = [System.IO.Path]::GetFullPath((Join-Path $webRoot $relativePath))
        $rootPrefix = $webRoot.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
        if (-not $filePath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            $context.Response.StatusCode = 403
            $context.Response.Close()
            continue
        }
        if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
            $context.Response.StatusCode = 404
            $context.Response.Close()
            continue
        }
        $extension = [System.IO.Path]::GetExtension($filePath).ToLowerInvariant()
		$context.Response.ContentType = 'application/octet-stream'
		if ($mimeTypes.ContainsKey($extension)) {
			$context.Response.ContentType = $mimeTypes[$extension]
		}
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $context.Response.ContentLength64 = $bytes.Length
        $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        $context.Response.Close()
    }
}
finally {
    $listener.Stop()
    $listener.Close()
}
