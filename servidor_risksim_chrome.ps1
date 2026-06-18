
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Port = 5500
$Prefix = "http://localhost:$Port/"
$Url = "$($Prefix)app.html#risk3d"

Write-Host ""
Write-Host "=================================================="
Write-Host "  RiskSIM Lab - Servidor local para modelos 3D"
Write-Host "=================================================="
Write-Host ""
Write-Host "No cierres esta ventana mientras uses la pagina."
Write-Host "Abriendo en Chrome: $Url"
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

function Open-InPreferredBrowser($url) {
    $chromePaths = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "$env:ProgramFiles(x86)\Google\Chrome\Application\chrome.exe",
        "$env:LocalAppData\Google\Chrome\Application\chrome.exe"
    )

    foreach ($chrome in $chromePaths) {
        if (Test-Path $chrome) {
            Start-Process $chrome $url
            return
        }
    }

    $edgePaths = @(
        "$env:ProgramFiles (x86)\Microsoft\Edge\Application\msedge.exe",
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
    )

    foreach ($edge in $edgePaths) {
        if (Test-Path $edge) {
            Start-Process $edge $url
            return
        }
    }

    Write-Host "No se encontro Chrome ni Edge. Copia este enlace y pegalo manualmente en Chrome:"
    Write-Host $url
}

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

Open-InPreferredBrowser $Url

Write-Host "Servidor activo."
Write-Host "Si se abre 360 por defecto, abre Chrome y pega este enlace:"
Write-Host $Url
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
