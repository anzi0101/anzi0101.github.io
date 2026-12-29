<#
.SYNOPSIS
    只读批量主机与端口存活巡检脚本（输出 CSV 与 HTML 报表）。
.DESCRIPTION
    无破坏性操作：仅执行 ICMP Ping 与 TCP 端口连通性测试，适合日常机房/局域网快速体检。
.PARAMETER Targets
    要巡检的主机名或 IP 列表。
.PARAMETER Ports
    要检测的 TCP 端口列表（默认 22, 80, 443, 3389）。
.PARAMETER TimeoutMs
    单个端口 TCP 连接超时毫秒数（默认 1200）。
.PARAMETER CsvOut
    CSV 报表输出路径（默认当前目录 net-healthcheck.csv）。
.PARAMETER HtmlOut
    HTML 报表输出路径（默认当前目录 net-healthcheck.html）。
.EXAMPLE
    .\net-healthcheck.ps1 -Targets "127.0.0.1","192.168.1.1" -Ports 80,443,445
#>
param(
    [string[]]$Targets = @("127.0.0.1"),
    [int[]]$Ports = @(22, 80, 443, 3389),
    [int]$TimeoutMs = 1200,
    [string]$CsvOut = ".\net-healthcheck.csv",
    [string]$HtmlOut = ".\net-healthcheck.html"
)

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$results = [System.Collections.Generic.List[object]]::new()

function Test-TcpPort {
    param([string]$HostName, [int]$Port, [int]$Timeout)
    $client = [System.Net.Sockets.TcpClient]::new()
    try {
        $iar = $client.BeginConnect($HostName, $Port, $null, $null)
        if (-not $iar.AsyncWaitHandle.WaitOne($Timeout, $false)) {
            return $false
        }
        $client.EndConnect($iar)
        return $true
    } catch {
        return $false
    } finally {
        $client.Close()
    }
}

foreach ($hostItem in $Targets) {
    $pingOk = $false
    $rttMs = $null
    try {
        $ping = Test-Connection -ComputerName $hostItem -Count 1 -ErrorAction Stop
        $pingOk = $true
        if ($null -ne $ping.ResponseTime) {
            $rttMs = $ping.ResponseTime
        } elseif ($null -ne $ping.Latency) {
            $rttMs = $ping.Latency
        }
    } catch {
        $pingOk = $false
    }

    foreach ($p in $Ports) {
        $portOk = Test-TcpPort -HostName $hostItem -Port $p -Timeout $TimeoutMs
        $results.Add([PSCustomObject]@{
            CheckedAt = $timestamp
            Target    = $hostItem
            PingOk    = $pingOk
            RttMs     = if ($null -ne $rttMs) { $rttMs } else { "-" }
            Port      = $p
            TcpOk     = $portOk
            Status    = if ($portOk) { "OPEN" } elseif ($pingOk) { "CLOSED_OR_FILTERED" } else { "UNREACHABLE" }
        })
    }
}

$results | Export-Csv -Path $CsvOut -NoTypeInformation -Encoding UTF8

$rowsHtml = foreach ($r in $results) {
    $color = if ($r.TcpOk) { "#37d5c3" } elseif ($r.PingOk) { "#ffcc66" } else { "#ff8c8c" }
    "<tr><td>$($r.Target)</td><td>$($r.PingOk)</td><td>$($r.RttMs)</td><td>$($r.Port)</td><td style='color:$color;font-weight:600'>$($r.Status)</td></tr>"
}

$html = @"
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8" />
<title>网络巡检报表 ($timestamp)</title>
<style>
  body{background:#0a1020;color:#e8eefb;font-family:"Microsoft YaHei",Consolas,sans-serif;padding:28px}
  h1{font-size:22px;margin-bottom:6px}
  .meta{color:#93a4c2;font-size:13px;margin-bottom:18px}
  table{border-collapse:collapse;width:100%;max-width:860px;background:#101a2e;border:1px solid rgba(120,160,220,.2)}
  th,td{padding:10px 14px;border-bottom:1px solid rgba(120,160,220,.15);text-align:left;font-size:13.5px}
  th{color:#93a4c2;font-weight:500}
</style>
</head>
<body>
  <h1>局域网主机与端口巡检报表</h1>
  <div class="meta">生成时间：$timestamp ｜ 目标数：$($Targets.Count) ｜ 端口：$($Ports -join ', ')</div>
  <table>
    <tr><th>目标主机</th><th>Ping</th><th>延迟(ms)</th><th>TCP 端口</th><th>状态</th></tr>
    $($rowsHtml -join "`n    ")
  </table>
</body>
</html>
"@

[System.IO.File]::WriteAllText((Resolve-Path -LiteralPath (Split-Path -Parent $HtmlOut) -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_ (Split-Path -Leaf $HtmlOut) }), $html, [System.Text.Encoding]::UTF8)

Write-Host "巡检完成：共 $($results.Count) 条记录"
Write-Host "CSV  : $CsvOut"
Write-Host "HTML : $HtmlOut"
$results | Format-Table Target, PingOk, RttMs, Port, Status -AutoSize
