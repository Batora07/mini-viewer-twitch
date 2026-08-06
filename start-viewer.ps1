param(
    [ValidateRange(0, 65535)]
    [int]$Port = 0,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$indexPath = Join-Path $PSScriptRoot 'index.html'
$server = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, $Port)
$serverStarted = $false

try {
    $server.Start()
    $serverStarted = $true

    $actualPort = ([Net.IPEndPoint]$server.LocalEndpoint).Port
    $viewerUrl = "http://localhost:$actualPort/"
    Write-Host "Twitch Mini Viewer : $viewerUrl"
    Write-Host 'Appuyez sur Ctrl+C pour arrêter.'

    if (-not $NoBrowser) {
        Start-Process $viewerUrl
    }

    while ($true) {
        $client = $server.AcceptTcpClient()
        $stream = $null
        $reader = $null

        try {
            $stream = $client.GetStream()
            $reader = [IO.StreamReader]::new(
                $stream,
                [Text.Encoding]::ASCII,
                $false,
                1024,
                $true
            )
            $requestLine = $reader.ReadLine()
            Write-Host "Requête : $requestLine"

            while ($reader.ReadLine()) {
                # Consomme les en-têtes jusqu'à la ligne vide.
            }

            if ($requestLine -match '^GET /(?:index\.html)?(?:\?[^ ]*)? HTTP/') {
                $body = [IO.File]::ReadAllBytes($indexPath)
                $status = 'HTTP/1.1 200 OK'
                $contentType = 'text/html; charset=utf-8'
            }
            else {
                $body = [Text.Encoding]::UTF8.GetBytes('Page introuvable')
                $status = 'HTTP/1.1 404 Not Found'
                $contentType = 'text/plain; charset=utf-8'
            }

            $headers = "$status`r`nContent-Type: $contentType`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
            $headerBytes = [Text.Encoding]::ASCII.GetBytes($headers)
            $stream.Write($headerBytes, 0, $headerBytes.Length)
            $stream.Write($body, 0, $body.Length)
            $stream.Flush()
        }
        finally {
            if ($null -ne $reader) { $reader.Dispose() }
            if ($null -ne $stream) { $stream.Dispose() }
            $client.Dispose()
        }
    }
}
catch [Net.Sockets.SocketException] {
    $requestedPort = if ($Port -eq 0) { 'un port local disponible' } else { "le port $Port" }
    Write-Error "Impossible d'ouvrir $requestedPort. Détail : $($_.Exception.Message)"
}
finally {
    if ($serverStarted) {
        try {
            $server.Stop()
        }
        catch [ObjectDisposedException] {
            # Le serveur a déjà été fermé, par exemple pendant Ctrl+C.
        }
    }
}
