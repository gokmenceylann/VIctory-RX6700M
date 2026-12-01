#Requires -Version 7.0
param()
$PwshPath = (Get-Process -Id $PID).Path
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$repo = Split-Path -Parent $PSScriptRoot
$launcher = Join-Path $repo 'scripts/run-rx6700m.ps1'
$form = [Windows.Forms.Form]::new()
$form.Text = 'VIctory RX 6700M | Oyun testi'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = [Drawing.Size]::new(700, 260)
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.AutoScaleMode = 'Dpi'
$form.Font = [Drawing.Font]::new('Segoe UI', 10)

function Add-Label([string]$caption, [int]$x, [int]$y, [int]$width) {
    $label = [Windows.Forms.Label]::new()
    $label.Text = $caption
    $label.SetBounds($x, $y, $width, 25)
    $form.Controls.Add($label)
    return $label
}

$null = Add-Label 'Test için ayrı oyun kopyasındaki dosyaları seç.' 18 14 660
$null = Add-Label 'Xbox Series oyun dosyası (.exe)' 18 45 660
$null = Add-Label 'BCPack tablosu (.bin, isteğe bağlı)' 18 112 660

function Add-Picker([int]$y, [string]$filter, [string]$title) {
    $inputBox = [Windows.Forms.TextBox]::new()
    $inputBox.SetBounds(18, $y, 555, 28)
    $inputBox.ReadOnly = $true
    $inputBox.TabStop = $false
    $form.Controls.Add($inputBox)
    $button = [Windows.Forms.Button]::new()
    $button.Text = 'Dosya seç…'
    $button.SetBounds(584, $y - 2, 97, 30)
    $button.Tag = @{ Input = $inputBox; Filter = $filter; Title = $title }
    $button.Add_Click({
        param($sender, $eventArgs)
        $data = $sender.Tag
        $dialog = [Windows.Forms.OpenFileDialog]::new()
        try {
            $dialog.Title = $data.Title
            $dialog.Filter = $data.Filter
            $dialog.CheckFileExists = $true
            $dialog.RestoreDirectory = $true
            if ($dialog.ShowDialog($form) -eq [Windows.Forms.DialogResult]::OK) {
                $data.Input.Text = $dialog.FileName
            }
        } finally { $dialog.Dispose() }
    })
    $form.Controls.Add($button)
    return $inputBox
}
$game = Add-Picker 72 'Xbox Series oyunu (*.exe)|*.exe' 'Ayrı oyun kopyasındaki EXE dosyasını seç'
$tables = Add-Picker 138 'BCPack tablo dosyası (*.bin)|*.bin' 'Uyumlu BCPack tablosunu seç'
$status = Add-Label 'Testi başlatmak için oyun EXE dosyasını seç.' 18 224 665
$status.AutoEllipsis = $true
$start = [Windows.Forms.Button]::new()
$start.Text = 'Testi başlat'
$start.SetBounds(428, 181, 120, 34)
$start.Enabled = $false
$form.Controls.Add($start)
$form.AcceptButton = $start
$prepare = [Windows.Forms.Button]::new()
$prepare.Text = 'Shader hazırla'
$prepare.SetBounds(282, 181, 134, 34)
$prepare.Enabled = $false
$form.Controls.Add($prepare)
$viewLogs = [Windows.Forms.Button]::new()
$viewLogs.Text = 'Günlüğü aç'
$viewLogs.SetBounds(560, 181, 121, 34)
$viewLogs.Enabled = $false
$form.Controls.Add($viewLogs)

$running = @{ Process = $null; Output = $null; Errors = $null; ShaderOnly = $false }
$onSelection = {
    $prepare.Enabled = !$running.Process -and [bool]$game.Text
    $start.Enabled = $prepare.Enabled
}
$timer = [Windows.Forms.Timer]::new()
$timer.Interval = 700
$timer.Add_Tick({
    if (!$running.Process -or !$running.Process.HasExited) { return }
    $timer.Stop()
    $code = $running.Process.ExitCode
    $running.Process.Dispose()
    $running.Process = $null
    & $onSelection
    $status.Text = if ($code -eq 0) {
        if ($running.ShaderOnly) { 'Shader hazırlığı tamamlandı. Sonuç için günlüğü aç.' } else { 'Test oturumu kapandı.' }
    } else {
        "İşlem $code koduyla durdu. Ayrıntılar için günlüğü aç."
    }
})
$game.Add_TextChanged($onSelection)
$tables.Add_TextChanged($onSelection)
$viewLogs.Add_Click({
    if ($running.Output -and (Test-Path -LiteralPath $running.Output)) {
        $path = if ((Get-Item -LiteralPath $running.Errors -ErrorAction SilentlyContinue).Length -gt 0) {
            $running.Errors
        } else {
            $running.Output
        }
        Start-Process -FilePath 'notepad.exe' -ArgumentList ('"{0}"' -f $path)
    }
})
$launch = {
    param($sender, $eventArgs)
    try {
        if ($running.Process) { return }
        $shaderOnly = $sender -eq $prepare
        $gameFile = Get-Item -LiteralPath $game.Text
        if ($gameFile.PSIsContainer -or $gameFile.Extension -ne '.exe') {
            throw 'Ayrı oyun kopyasındaki EXE dosyasını seç.'
        }
        if (Test-Path -LiteralPath (Join-Path $gameFile.DirectoryName '.jaxe-root')) {
            throw 'Oyun EXE dosyasını kaynak deposundan ayrı bir klasörden seç.'
        }
        $argsText = '-NoProfile -File "{0}" -GameExe "{1}" -PrepareShaders' -f $launcher, $gameFile.FullName
        if (!$shaderOnly -and $tables.Text) {
            $tableFile = Get-Item -LiteralPath $tables.Text
            if ($tableFile.PSIsContainer -or $tableFile.Extension -ne '.bin') {
                throw 'Uyumlu BCPack BIN dosyasını seç.'
            }
            if ($tableFile.Length -ne 77982) {
                throw "BCPack tablosu 77.982 bayt olmalı. Seçilen: $($tableFile.Length) bayt."
            }
            $argsText += ' -BcpackTables "{0}"' -f $tableFile.FullName
        }
        if (!$shaderOnly) { $argsText += ' -Execute' }
        $runFolder = Join-Path $env:LOCALAPPDATA ('VIctory-RX6700M/test-picker-logs/' + [DateTime]::Now.ToString('yyyyMMdd-HHmmssfff'))
        New-Item -ItemType Directory -Path $runFolder -Force | Out-Null
        $running.Output = Join-Path $runFolder 'launcher.log'
        $running.Errors = Join-Path $runFolder 'errors.log'
        $running.ShaderOnly = $shaderOnly
        $running.Process = Start-Process -FilePath $PwshPath -ArgumentList $argsText -WorkingDirectory $repo -WindowStyle Hidden -RedirectStandardOutput $running.Output -RedirectStandardError $running.Errors -PassThru
        & $onSelection
        $viewLogs.Enabled = $true
        $status.Text = if ($shaderOnly) {
            'Shader önbelleği hazırlanıyor.'
        } else {
            if ($tables.Text) { 'Önce shader önbelleği hazırlanıyor. Sonra oyun açılacak.' } else { 'Shader hazırlanıyor. Oyun tablosuz açılacak; bazı dokular yüklenemeyebilir.' }
        }
        $timer.Start()
    } catch {
        $status.Text = $_.Exception.Message
    }
}
$start.Add_Click($launch)
$prepare.Add_Click($launch)

$form.Add_Shown({
    $form.Activate()
})
$null = $form.ShowDialog()
$timer.Dispose()
$form.Dispose()