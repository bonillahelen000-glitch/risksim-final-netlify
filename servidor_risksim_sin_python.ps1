
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Port = 5500
$Prefix = "http://localhost:$Port/"

Write-Host ""
Write-Host "=================================================="
Write-Host "  RiskSIM Lab - Servidor local SIN Python"
Write-Host "=================================================="
Write-Host ""
Write-Host "No cierres esta ventana mientras uses la pagina."
Write-Host "Abriendo: $($Prefix)app.html#risk3d"
Write-Host ""

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($Prefix)

try {
    $listener.Start()
} catch {
    Write-Host ""
    Write-Host "No se pudo abrir el puerto $Port."
    Write-Host "Cierra otras ventanas de servidor o cambia el puerto."
    Write-Host $_.Exception.Message
    pause
    exit
}

Start-Process "$($Prefix)app.html#risk3d"

function Get-ContentType($path) {
    $ext = [System.IO.Path]::GetExtension($path).ToLowerInvariant()
    switch ($ext) {
        ".html" { return "text/html; charset=utf-8" }
        ".htm"  { return "text/html; charset=utf-8" }
        ".js"   { return "application/javascript; charset=utf-8" }
        ".css"  { return "text/css; charset=utf-8" }
        ".json" { return "application/json; charset=utf-8" }
        ".png"  { return "image/png" }
        ".jpg"  { return "image/jpeg" }
        ".jpeg" { return "image/jpeg" }
        ".gif"  { return "image/gif" }
        ".svg"  { return "image/svg+xml" }
        ".pdf"  { return "application/pdf" }
        ".docx" { return "application/vnd.openxmlformats-officedocument.wordprocessingml.document" }
        ".glb"  { return "model/gltf-binary" }
        ".gltf" { return "model/gltf+json" }
        ".bin"  { return "application/octet-stream" }
        default { return "application/octet-stream" }
    }
}

Write-Host "Servidor activo. Presiona Ctrl + C para cerrar."
Write-Host ""

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        $relativePath = [System.Web.HttpUtility]::UrlDecode($request.Url.AbsolutePath.TrimStart("/"))
        if ([string]::IsNullOrWhiteSpace($relativePath)) {
            $relativePath = "index.html"
        }

        $relativePath = $relativePath -replace "/", "\"
        $fullPath = [System.IO.Path]::GetFullPath((Join-Path $Root $relativePath))
        $rootFull = [System.IO.Path]::GetFullPath($Root)

        if (-not $fullPath.StartsWith($rootFull)) {
            $response.StatusCode = 403
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("Acceso denegado")
        } elseif (Test-Path $fullPath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($fullPath)
            $response.ContentType = Get-ContentType $fullPath
            $response.StatusCode = 200
        } else {
            $response.StatusCode = 404
            $response.ContentType = "text/plain; charset=utf-8"
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("Archivo no encontrado: $relativePath")
        }

        $response.ContentLength64 = $bytes.Length
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
        $response.OutputStream.Close()
    } catch {
        Write-Host "Error atendiendo solicitud:"
        Write-Host $_.Exception.Message
    }
}
