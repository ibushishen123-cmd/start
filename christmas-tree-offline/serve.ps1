param([int]$Port = 18765, [switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
$bundleRoot = [IO.Path]::GetFullPath($PSScriptRoot)
$mime = @{'.html'='text/html; charset=utf-8';'.js'='text/javascript; charset=utf-8';'.mjs'='text/javascript; charset=utf-8';'.wasm'='application/wasm';'.task'='application/octet-stream';'.json'='application/json';'.txt'='text/plain; charset=utf-8';'.css'='text/css';'.png'='image/png';'.jpg'='image/jpeg'}
$listener = $null
for ($offset=0; $offset -lt 20; $offset++) {
  $candidate = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, ($Port+$offset))
  try { $candidate.Start(); $listener=$candidate; $activePort=$Port+$offset; break } catch { $candidate.Stop() }
}
if ($null -eq $listener) { throw 'No available localhost port. Close another copy and retry.' }
$baseUrl='http://localhost:'+$activePort+'/'
Write-Host ('Christmas Tree Offline v1.0.0: '+$baseUrl)
Write-Host 'Keep this window open. Close it or press Ctrl+C to stop.'
if (-not $NoBrowser) { Start-Process $baseUrl }
try {
  while ($true) {
    $client=$listener.AcceptTcpClient()
    $stream=$client.GetStream()
    $stream.ReadTimeout=2000
    $stream.WriteTimeout=30000
    $reader=New-Object IO.StreamReader($stream,[Text.Encoding]::ASCII,$false,1024,$true)
    try {
      $line=$reader.ReadLine()
      if (-not $line) { continue }
      $parts=$line.Split(' ')
      if ($parts.Length -lt 2) { continue }
      $headerBytes=0
      do { $header=$reader.ReadLine(); $headerBytes+=$header.Length } while ($header -and $headerBytes -lt 32768)
      $status='200 OK';$type='text/plain';$bytes=[byte[]]@()
      if ($parts[0] -ne 'GET' -and $parts[0] -ne 'HEAD') { $status='405 Method Not Allowed' }
      else {
        $rel=[Uri]::UnescapeDataString(($parts[1] -split '\?')[0])
        if ($rel -eq '/') { $rel='/index.html' }
        $file=[IO.Path]::GetFullPath((Join-Path $bundleRoot $rel.TrimStart('/').Replace('/','\')))
        if (-not $file.StartsWith($bundleRoot+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)) { $status='403 Forbidden' }
        elseif (-not [IO.File]::Exists($file)) { $status='404 Not Found' }
        else {
          $type=$mime[[IO.Path]::GetExtension($file).ToLowerInvariant()]
          if (-not $type) { $type='application/octet-stream' }
          $bytes=[IO.File]::ReadAllBytes($file)
        }
      }
      $response="HTTP/1.1 $status`r`nContent-Type: $type`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n"
      $head=[Text.Encoding]::ASCII.GetBytes($response)
      $stream.Write($head,0,$head.Length)
      if ($parts[0] -ne 'HEAD' -and $bytes.Length) { $stream.Write($bytes,0,$bytes.Length) }
      $stream.Flush()
    } catch { }
    finally { $reader.Dispose();$stream.Dispose();$client.Close() }
  }
} finally { $listener.Stop() }
