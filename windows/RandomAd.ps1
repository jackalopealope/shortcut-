# RandomAd for Windows (Lenovo): fetch a random designed image/video ad
# and auto-send it by email to a contact you add. No caption.
# First run: choose Setup email (Gmail + app password, stored encrypted
# for your Windows user via DPAPI), then Add contact, then Send.
# Contacts live in contacts.json next to this script - never uploaded.

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
if (-not $Root) { $Root = (Get-Location).Path }
$ContactsFile = Join-Path $Root "contacts.json"
$ConfigFile = Join-Path $Root "config.json"

$Advertisers = @(
"aa.com",
 "adidas.com",
 "airbnb.com",
 "alaskaair.com",
 "allstate.com",
 "amazon.com",
 "amex.com",
 "anytimefitness.com",
 "apple.com",
 "arbys.com",
 "asus.com",
 "att.com",
 "audiusa.com",
 "autozone.com",
 "bankofamerica.com",
 "bathandbodyworks.com",
 "bestbuy.com",
 "bmwusa.com",
 "booking.com",
 "bose.com",
 "burgerking.com",
 "capitalone.com",
 "carmax.com",
 "carvana.com",
 "cashapp.com",
 "chase.com",
 "chevrolet.com",
 "chewy.com",
 "chipotle.com",
 "choicehotels.com",
 "citi.com",
 "coca-cola.com",
 "costco.com",
 "cox.com",
 "cvs.com",
 "dairyqueen.com",
 "dell.com",
 "delta.com",
 "disney.com",
 "disneyplus.com",
 "dollargeneral.com",
 "dollartree.com",
 "dominos.com",
 "doordash.com",
 "dunkindonuts.com",
 "dyson.com",
 "ea.com",
 "ebay.com",
 "epicgames.com",
 "etsy.com",
 "expedia.com",
 "fitbit.com",
 "footlocker.com",
 "ford.com",
 "gap.com",
 "garmin.com",
 "gatorade.com",
 "geico.com",
 "generalmills.com",
 "google.com",
 "gopro.com",
 "grubhub.com",
 "hbo.com",
 "hersheys.com",
 "hilton.com",
 "hm.com",
 "homedepot.com",
 "honda.com",
 "hp.com",
 "hrblock.com",
 "hulu.com",
 "hyatt.com",
 "hyundaiusa.com",
 "ihg.com",
 "ikea.com",
 "instacart.com",
 "jbl.com",
 "jeep.com",
 "jetblue.com",
 "kelloggs.com",
 "kfc.com",
 "kia.com",
 "kohls.com",
 "kraftheinzcompany.com",
 "kroger.com",
 "lego.com",
 "lenovo.com",
 "lg.com",
 "libertymutual.com",
 "lowes.com",
 "lululemon.com",
 "lyft.com",
 "macys.com",
 "marriott.com",
 "mazdausa.com",
 "mcdonalds.com",
 "mercedes-benz.com",
 "meta.com",
 "microsoft.com",
 "minecraft.net",
 "monsterenergy.com",
 "nestle.com",
 "netflix.com",
 "newbalance.com",
 "nike.com",
 "nintendo.com",
 "nissanusa.com",
 "nordstrom.com",
 "oldnavy.com",
 "oreillyauto.com",
 "overstock.com",
 "paramountplus.com",
 "paypal.com",
 "peacocktv.com",
 "peloton.com",
 "pepsi.com",
 "petco.com",
 "petsmart.com",
 "pizzahut.com",
 "planetfitness.com",
 "playstation.com",
 "popeyes.com",
 "primevideo.com",
 "progressive.com",
 "puma.com",
 "redbull.com",
 "riteaid.com",
 "rivian.com",
 "roblox.com",
 "samsung.com",
 "sephora.com",
 "sharkninja.com",
 "shopify.com",
 "sonicdrivein.com",
 "sony.com",
 "southwest.com",
 "spectrum.com",
 "spotify.com",
 "starbucks.com",
 "statefarm.com",
 "steam.com",
 "subaru.com",
 "subway.com",
 "t-mobile.com",
 "tacobell.com",
 "target.com",
 "tesla.com",
 "tiktok.com",
 "toyota.com",
 "turbotax.com",
 "twitch.tv",
 "uber.com",
 "ubereats.com",
 "ubisoft.com",
 "ulta.com",
 "underarmour.com",
 "united.com",
 "usaa.com",
 "venmo.com",
 "verizon.com",
 "volkswagen.com",
 "walgreens.com",
 "walmart.com",
 "wayfair.com",
 "wellsfargo.com",
 "wendys.com",
 "wyndhamhotels.com",
 "xbox.com",
 "xfinity.com",
 "youtube.com",
 "zara.com"
)

function Load-Json($path, $default) {
    if (Test-Path $path) { return (Get-Content $path -Raw | ConvertFrom-Json) }
    return $default
}
function Save-Json($path, $obj) {
    $obj | ConvertTo-Json -Depth 5 | Set-Content $path -Encoding UTF8
}
function Get-Contacts {
    $c = Load-Json $ContactsFile @()
    if ($null -eq $c) { return @() }
    return @($c)
}

function Setup-Email {
    $email = Read-Host "Your Gmail address (sender)"
    Write-Host "Use a Gmail app password (Google Account > Security > App passwords), not your normal password."
    $pw = Read-Host "App password" -AsSecureString
    $enc = ConvertFrom-SecureString $pw
    Save-Json $ConfigFile @{ sender = $email; appPasswordEnc = $enc }
    Write-Host "Saved. Password is DPAPI-encrypted for your Windows user only."
}

function Add-Contact {
    $name = Read-Host "Contact name (Connor, Mom, ...)"
    $addr = Read-Host "Their email address"
    if (-not $name -or -not $addr) { Write-Host "Skipped - both needed."; return }
    $contacts = @(Get-Contacts) + [pscustomobject]@{ name = $name; email = $addr }
    Save-Json $ContactsFile $contacts
    Write-Host "Added $name <$addr>"
}

function Fetch-Ad {
    $endpoint = "https://adstransparency.google.com/anji/_/rpc/SearchService/SearchCreatives?authuser="
    $imgPat = "(?:https://tpc\.googlesyndication\.com/(?:archive/)?simgad/[0-9]+|https://displayads-formats\.googleusercontent\.com/ads/preview/content\.js[^\x22'\s<]*)"
    $vidPat = "https://displayads-formats\.googleusercontent\.com/ads/preview/content\.js[^\x22'\s<]*"
    $mp4Pat = "https://[^\x22'\s\\]+\.mp4[^\x22'\s\\]*"
    $bundleImgPat = "(?:https://tpc\.googlesyndication\.com/(?:archive/)?simgad/[0-9]+|https://[^\x22'<> ]+\.(?:jpg|jpeg|png|gif)(?:\?[^\x22'<> ]*)?)"

    for ($attempt = 1; $attempt -le 12; $attempt++) {
        $adv = $Advertisers | Get-Random
        $format = @(2, 2, 3) | Get-Random
        $kind = if ($format -eq 2) { "image" } else { "video" }
        Write-Host "Asking Google for $adv $kind... ($attempt/12)"
        $payload = @{ "2" = 40; "3" = @{ "4" = $format; "8" = @(2840);
            "12" = @{ "1" = $adv; "2" = $true } };
            "7" = @{ "1" = 1; "2" = 0; "3" = 2840 } } | ConvertTo-Json -Compress -Depth 5
        try {
            $resp = Invoke-WebRequest -Uri $endpoint -Method Post `
                -ContentType "application/x-www-form-urlencoded" `
                -Body @{ "f.req" = $payload } -UseBasicParsing -TimeoutSec 30
        } catch { continue }
        $urls = @(); $scripts = @()
        try {
            $root = $resp.Content | ConvertFrom-Json
            foreach ($item in @($root.'1')) {
                if ($item.'4' -ne $format) { continue }
                $preview = $item.'3'
                if ($preview.'3'.'2') {
                    $urls += [regex]::Matches($preview.'3'.'2',
                        "https://tpc\.googlesyndication\.com/(?:archive/)?simgad/[0-9]+") |
                        ForEach-Object { $_.Value }
                }
                if ($preview.'1'.'4') { $scripts += ($preview.'1'.'4' -replace '\\u0026', '&') }
            }
        } catch { $urls = @() }
        if ($urls.Count -eq 0) {
            $text = $resp.Content -replace '\\/', '/' -replace '\\u0026', '&' `
                -replace '\\u003c', '<' -replace '\\u003d', '=' -replace '\\"', '"'
            foreach ($pat in @($imgPat, $vidPat)) {
                $urls += [regex]::Matches($text, $pat) | ForEach-Object { $_.Value }
            }
        }
        # Bundles first: preview images are composites / video stills.
        $urls = @($scripts | Sort-Object -Unique | Sort-Object { Get-Random }) +
                @($urls | Sort-Object -Unique | Sort-Object { Get-Random })
        $urls = @($urls | Select-Object -First 8)
        foreach ($url in $urls) {
            try {
                if ($url -match "content\.js") {
                    $bundle = (Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30).Content
                    $bundle = $bundle -replace '\\/', '/'
                    $mp4 = [regex]::Match($bundle, $mp4Pat)
                    if ($mp4.Success) {
                        $data = (Invoke-WebRequest -Uri $mp4.Value -UseBasicParsing -TimeoutSec 60).Content
                        if ($data.Length -gt 20000) {
                            return @{ Data = $data; Name = "ad.mp4"; Advertiser = $adv }
                        }
                    }
                    $best = $null; $bestExt = $null
                    foreach ($m in [regex]::Matches($bundle, $bundleImgPat) | Select-Object -First 6) {
                        try {
                            $data = (Invoke-WebRequest -Uri $m.Value -UseBasicParsing -TimeoutSec 30).Content
                            $ext = Get-ImageExt $data
                            if ($ext -and -not (Test-MostlyWhite $data) -and
                                $data.Length -gt $best.Length) { $best = $data; $bestExt = $ext }
                        } catch { continue }
                    }
                    if ($best) { return @{ Data = $best; Name = "ad.$bestExt"; Advertiser = $adv } }
                    continue
                }
                if ($format -eq 3) { continue }
                $data = (Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30).Content
                $ext = Get-ImageExt $data
                if ($ext -and -not (Test-MostlyWhite $data)) { return @{ Data = $data; Name = "ad.$ext"; Advertiser = $adv } }
            } catch { continue }
        }
    }
    return $null
}

function Test-MostlyWhite($data) {
    try {
        Add-Type -AssemblyName System.Drawing
        $ms = New-Object IO.MemoryStream(,$data)
        $bmp = [Drawing.Image]::FromStream($ms)
        $small = New-Object Drawing.Bitmap($bmp, 32, 32)
        $white = 0; $buckets = @{}
        for ($y = 0; $y -lt 32; $y++) {
            for ($x = 0; $x -lt 32; $x++) {
                $c = $small.GetPixel($x, $y)
                if ($c.R -gt 242 -and $c.G -gt 242 -and $c.B -gt 242) { $white++ }
                $key = (($c.R -shr 4) -shl 8) -bor (($c.G -shr 4) -shl 4) -bor ($c.B -shr 4)
                $buckets[$key] = 1 + [int]$buckets[$key]
            }
        }
        $small.Dispose(); $bmp.Dispose(); $ms.Dispose()
        if (($white / 1024.0) -ge 0.80) { return $true }
        $top = ($buckets.Values | Measure-Object -Maximum).Maximum
        return ($top / 1024.0) -ge 0.65
    } catch { return $false }
}

function Get-ImageExt($data) {
    if ($data.Length -lt 4) { return $null }
    if ($data[0] -eq 0x89 -and $data[1] -eq 0x50) {
        # Reject alpha-channel PNGs (IHDR color type 4/6): logo assets,
        # not designed creatives.
        if ($data.Length -gt 26 -and ($data[25] -eq 4 -or $data[25] -eq 6)) { return $null }
        return "png"
    }
    if ($data[0] -eq 0x47 -and $data[1] -eq 0x49) { return "gif" }
    if ($data[0] -eq 0xFF -and $data[1] -eq 0xD8) { return "jpg" }
    return $null
}

function Send-Ad {
    $config = Load-Json $ConfigFile $null
    if (-not $config) { Write-Host "Run Setup email first."; return }
    $contacts = @(Get-Contacts)
    if ($contacts.Count -eq 0) { Write-Host "Add a contact first."; return }
    for ($i = 0; $i -lt $contacts.Count; $i++) {
        Write-Host ("{0}. {1} <{2}>" -f ($i + 1), $contacts[$i].name, $contacts[$i].email)
    }
    $pick = Read-Host "Send to which number?"
    $idx = 0
    if (-not [int]::TryParse($pick, [ref]$idx) -or $idx -lt 1 -or $idx -gt $contacts.Count) {
        Write-Host "Bad pick."; return
    }
    $to = $contacts[$idx - 1]
    $ad = Fetch-Ad
    if (-not $ad) { Write-Host "No ad found - run it again."; return }
    $tmp = Join-Path $env:TEMP $ad.Name
    [IO.File]::WriteAllBytes($tmp, $ad.Data)
    Write-Host "Preview opening: $($ad.Advertiser) $($ad.Name) ($([math]::Round($ad.Data.Length/1KB)) KB)"
    Start-Process $tmp
    $confirm = Read-Host "Send this to $($to.name) <$($to.email)>? (y = send, r = fetch a different ad, n = cancel)"
    if ($confirm -eq "r") { Remove-Item $tmp -Force -ErrorAction SilentlyContinue; Send-Ad; return }
    if ($confirm -ne "y") { Write-Host "Cancelled, nothing sent."; Remove-Item $tmp -Force -ErrorAction SilentlyContinue; return }
    $secure = ConvertTo-SecureString $config.appPasswordEnc
    $cred = New-Object System.Management.Automation.PSCredential($config.sender, $secure)
    Write-Host "Sending $($ad.Advertiser) ad to $($to.name) <$($to.email)>..."
    Send-MailMessage -From $config.sender -To $to.email -Subject " " -Body " " `
        -Attachments $tmp -SmtpServer "smtp.gmail.com" -Port 587 -UseSsl -Credential $cred
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    Write-Host "Sent."
}

function Remove-Contact {
    $contacts = @(Get-Contacts)
    if ($contacts.Count -eq 0) { Write-Host "No contacts."; return }
    for ($i = 0; $i -lt $contacts.Count; $i++) {
        Write-Host "$($i + 1). $($contacts[$i].name) <$($contacts[$i].email)>"
    }
    $n = Read-Host "Remove which number? (0 = cancel)"
    $idx = 0
    if (-not [int]::TryParse($n, [ref]$idx) -or $idx -lt 1 -or $idx -gt $contacts.Count) {
        Write-Host "Cancelled."; return
    }
    $gone = $contacts[$idx - 1]
    $contacts = @($contacts | Where-Object { $_ -ne $gone })
    Save-Json $ContactsFile $contacts
    Write-Host "Removed $($gone.name) <$($gone.email)>"
}

while ($true) {
    Write-Host ""
    Write-Host "RandomAd (Lenovo)"
    Write-Host "1. Fetch ad and auto-send email"
    Write-Host "2. Add contact"
    Write-Host "3. Setup email (sender)"
    Write-Host "4. Remove contact"
    Write-Host "0. Quit"
    $choice = Read-Host "Pick"
    switch ($choice) {
        "1" { Send-Ad }
        "2" { Add-Contact }
        "3" { Setup-Email }
        "4" { Remove-Contact }
        "0" { break }
        default { Write-Host "Pick 0-4." }
    }
    if ($choice -eq "0") { break }
}
