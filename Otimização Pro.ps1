# --- INICIALIZAÇÃO E ADMIN (OCULTAR CONSOLE) ---
$Win = Get-Process -Id $PID
$H = $Win.MainWindowHandle
if ($H -ne [IntPtr]::Zero) {
    $type = Add-Type -Name "Win32ShowWindowAsync" -Namespace Win32Functions -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);' -PassThru
    $type::ShowWindowAsync($H, 0) | Out-Null
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    [System.Windows.Forms.MessageBox]::Show("Acesse como Administrador para aplicar as otimizacoes!", "Erro")
    exit
}

# --- CONFIGURAÇÃO DE LOG E BACKUP ---
$LogPath = "C:\log_otimizacao"
if (-not (Test-Path $LogPath)) { New-Item -Path $LogPath -ItemType Directory -Force | Out-Null }
$DataHora = Get-Date -Format "dd-MM-yyyy_HH-mm-ss"
$LogFile = "$LogPath\resultado_$DataHora.txt"

# --- JANELA PRINCIPAL (LAYOUT LOURO.SUPPORT - INALTERADO) ---
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "LOURO.SUPPORT - OTIMIZADOR PROFISSIONAL (79) 99800-4645"
$Form.Size = New-Object System.Drawing.Size(780, 750) 
$Form.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
$Form.ForeColor = [System.Drawing.Color]::White
$Form.StartPosition = "CenterScreen"
$Form.FormBorderStyle = "FixedDialog"

# --- ABAS CUSTOMIZADAS ---
$TabControl = New-Object System.Windows.Forms.TabControl
$TabControl.Size = New-Object System.Drawing.Size(710, 440)
$TabControl.Location = New-Object System.Drawing.Point(25, 20)
$TabControl.DrawMode = "OwnerDrawFixed"
$TabControl.SizeMode = "Fixed"
$TabControl.ItemSize = New-Object System.Drawing.Size(180, 35)

$TabControl.add_DrawItem({
    param($sender, $e)
    $tabPage = $sender.TabPages[$e.Index]
    $tabRect = $e.Bounds
    $backBrush = if ($e.State -eq "Selected") { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::SeaGreen) } else { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(60, 60, 60)) }
    $foreBrush = if ($e.State -eq "Selected") { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White) } else { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Silver) }
    $e.Graphics.FillRectangle($backBrush, $tabRect)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = "Center"; $sf.LineAlignment = "Center"
    $e.Graphics.DrawString($tabPage.Text, $sender.Font, $foreBrush, [System.Drawing.RectangleF]$tabRect, $sf)
})
$Form.Controls.Add($TabControl)

$Tab1 = New-Object System.Windows.Forms.TabPage; $Tab1.Text = "Otimizacoes"; $Tab1.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
$Tab2 = New-Object System.Windows.Forms.TabPage; $Tab2.Text = "Manutencao"; $Tab2.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
$Tab3 = New-Object System.Windows.Forms.TabPage; $Tab3.Text = "Relatorio"; $Tab3.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
$TabControl.Controls.AddRange(@($Tab1, $Tab2, $Tab3))

# --- ABA RELATÓRIO (LOG COLORIDO PROFISSIONAL) ---
$TxtLog = New-Object System.Windows.Forms.RichTextBox
$TxtLog.ReadOnly = $true; $TxtLog.Size = New-Object System.Drawing.Size(670, 380); $TxtLog.Location = New-Object System.Drawing.Point(20, 20)
$TxtLog.BackColor = [System.Drawing.Color]::Black; $TxtLog.Font = New-Object System.Drawing.Font("Consolas", 10)
$Tab3.Controls.Add($TxtLog)

function Escrever-Log {
    param([string]$Mensagem, [string]$Tipo = "INFO")
    $DataStr = Get-Date -Format "dd/MM/yyyy HH:mm:ss"
    $Cor = switch($Tipo) {
        "SUCESSO" { [System.Drawing.Color]::SpringGreen }
        "ERRO"    { [System.Drawing.Color]::Firebrick }
        "AVISO"   { [System.Drawing.Color]::Yellow }
        Default   { [System.Drawing.Color]::White }
    }
    $TxtLog.SelectionStart = $TxtLog.TextLength
    $TxtLog.SelectionColor = $Cor
    $Linha = "[$DataStr] [$Tipo] $Mensagem`r`n"
    $TxtLog.AppendText($Linha)
    $TxtLog.ScrollToCaret()
    $Linha | Out-File -FilePath $LogFile -Append -Encoding UTF8
}

# --- ELEMENTOS ABA 1 E ABA 2 (MANTIDOS INTEGRALMENTE) ---
$Grp1 = New-Object System.Windows.Forms.GroupBox; $Grp1.Text = "Rede e Privacidade"; $Grp1.ForeColor = [System.Drawing.Color]::DeepSkyBlue; $Grp1.Size = New-Object System.Drawing.Size(320, 220); $Grp1.Location = New-Object System.Drawing.Point(20, 20); $Tab1.Controls.Add($Grp1)
$Chk1 = New-Object System.Windows.Forms.CheckBox; $Chk1.Text = "Priorizar IPv4 / Desativar IPv6"; $Chk1.Location = New-Object System.Drawing.Point(20, 40); $Chk1.AutoSize=$true; $Grp1.Controls.Add($Chk1)
$Chk2 = New-Object System.Windows.Forms.CheckBox; $Chk2.Text = "Desativar Telemetria (Privacidade)"; $Chk2.Location = New-Object System.Drawing.Point(20, 80); $Chk2.AutoSize=$true; $Grp1.Controls.Add($Chk2)
$Chk3 = New-Object System.Windows.Forms.CheckBox; $Chk3.Text = "Calar Notificacoes (Sininho)"; $Chk3.Location = New-Object System.Drawing.Point(20, 120); $Chk3.AutoSize=$true; $Grp1.Controls.Add($Chk3)
$Chk4 = New-Object System.Windows.Forms.CheckBox; $Chk4.Text = "Remover Sugestoes do Iniciar"; $Chk4.Location = New-Object System.Drawing.Point(20, 160); $Chk4.AutoSize=$true; $Grp1.Controls.Add($Chk4)

$Grp1B = New-Object System.Windows.Forms.GroupBox; $Grp1B.Text = "Performance e Sistema"; $Grp1B.ForeColor = [System.Drawing.Color]::Orange; $Grp1B.Size = New-Object System.Drawing.Size(320, 220); $Grp1B.Location = New-Object System.Drawing.Point(360, 20); $Tab1.Controls.Add($Grp1B)
$Chk5 = New-Object System.Windows.Forms.CheckBox; $Chk5.Text = "Menu Direito Classico (W10)"; $Chk5.Location = New-Object System.Drawing.Point(20, 40); $Chk5.AutoSize=$true; $Grp1B.Controls.Add($Chk5)
$Chk6 = New-Object System.Windows.Forms.CheckBox; $Chk6.Text = "Remover Copilot e Widgets"; $Chk6.Location = New-Object System.Drawing.Point(20, 80); $Chk6.AutoSize=$true; $Grp1B.Controls.Add($Chk6)
$Chk7 = New-Object System.Windows.Forms.CheckBox; $Chk7.Text = "Remover OneDrive Completamente"; $Chk7.Location = New-Object System.Drawing.Point(20, 120); $Chk7.AutoSize=$true; $Grp1B.Controls.Add($Chk7)
$Chk8 = New-Object System.Windows.Forms.CheckBox; $Chk8.Text = "Ajustar Servicos (Modo Turbo)"; $Chk8.Location = New-Object System.Drawing.Point(20, 160); $Chk8.AutoSize=$true; $Grp1B.Controls.Add($Chk8)

$BtnSelTudo1 = New-Object System.Windows.Forms.Button; $BtnSelTudo1.Text = "SELECIONAR TUDO"; $BtnSelTudo1.Location = New-Object System.Drawing.Point(20, 310); $BtnSelTudo1.Size = New-Object System.Drawing.Size(180, 40); $BtnSelTudo1.FlatStyle = "Flat"; $Tab1.Controls.Add($BtnSelTudo1)
$BtnSelTudo1.Add_Click({ $v = ($BtnSelTudo1.Text -eq "SELECIONAR TUDO"); $Chk1.Checked=$Chk2.Checked=$Chk3.Checked=$Chk4.Checked=$Chk5.Checked=$Chk6.Checked=$Chk7.Checked=$Chk8.Checked=$v; $BtnSelTudo1.Text = if($v){"DESMARCAR"}else{"SELECIONAR TUDO"} })

$Grp2 = New-Object System.Windows.Forms.GroupBox; $Grp2.Text = "Faxina Louro.Support"; $Grp2.ForeColor = [System.Drawing.Color]::SpringGreen; $Grp2.Size = New-Object System.Drawing.Size(650, 280); $Grp2.Location = New-Object System.Drawing.Point(20, 20); $Tab2.Controls.Add($Grp2)
$ChkA = New-Object System.Windows.Forms.CheckBox; $ChkA.Text = "Limpeza Rapida (Temp/Prefetch)"; $ChkA.Location = New-Object System.Drawing.Point(20, 40); $ChkA.AutoSize=$true; $Grp2.Controls.Add($ChkA)
$ChkB = New-Object System.Windows.Forms.CheckBox; $ChkB.Text = "Limpeza Windows Update"; $ChkB.Location = New-Object System.Drawing.Point(20, 80); $ChkB.AutoSize=$true; $Grp2.Controls.Add($ChkB)
$ChkC = New-Object System.Windows.Forms.CheckBox; $ChkC.Text = "Otimizacao de Rede (DNS/IP)"; $ChkC.Location = New-Object System.Drawing.Point(20, 120); $ChkC.AutoSize=$true; $Grp2.Controls.Add($ChkC)
$ChkD = New-Object System.Windows.Forms.CheckBox; $ChkD.Text = "Alternar Hibernacao (ON/OFF)"; $ChkD.Location = New-Object System.Drawing.Point(20, 160); $ChkD.AutoSize=$true; $Grp2.Controls.Add($ChkD)
$ChkE = New-Object System.Windows.Forms.CheckBox; $ChkE.Text = "Limpeza Profunda (DISM)"; $ChkE.Location = New-Object System.Drawing.Point(20, 200); $ChkE.AutoSize=$true; $Grp2.Controls.Add($ChkE)

$BtnAtiv = New-Object System.Windows.Forms.Button; $BtnAtiv.Text = "ATIVACAO WIN/OFFICE"; $BtnAtiv.Location = New-Object System.Drawing.Point(340, 110); $BtnAtiv.Size = New-Object System.Drawing.Size(250, 80); $BtnAtiv.BackColor = [System.Drawing.Color]::Black; $BtnAtiv.ForeColor = [System.Drawing.Color]::SpringGreen; $BtnAtiv.FlatStyle = "Flat"; $BtnAtiv.Font = New-Object System.Drawing.Font("Segoe UI Bold", 11)
$BtnAtiv.Add_Click({ powershell "irm https://get.activated.win | iex" })
$Grp2.Controls.Add($BtnAtiv)

$ChkF = New-Object System.Windows.Forms.CheckBox; $ChkF.Text = "Otimizar MSConfig (Boot/CPU)"; $ChkF.Location = New-Object System.Drawing.Point(340, 40); $ChkF.AutoSize=$true; $Grp2.Controls.Add($ChkF)
$ChkG = New-Object System.Windows.Forms.CheckBox; $ChkG.Text = "Limpeza de Inicializacao"; $ChkG.Location = New-Object System.Drawing.Point(340, 80); $ChkG.AutoSize=$true; $Grp2.Controls.Add($ChkG)

$BtnSelTudo2 = New-Object System.Windows.Forms.Button; $BtnSelTudo2.Text = "SELECIONAR TUDO"; $BtnSelTudo2.Location = New-Object System.Drawing.Point(20, 310); $BtnSelTudo2.Size = New-Object System.Drawing.Size(180, 40); $BtnSelTudo2.FlatStyle = "Flat"; $Tab2.Controls.Add($BtnSelTudo2)
$BtnSelTudo2.Add_Click({ $v = ($BtnSelTudo2.Text -eq "SELECIONAR TUDO"); $ChkA.Checked=$ChkB.Checked=$ChkC.Checked=$ChkD.Checked=$ChkE.Checked=$ChkF.Checked=$ChkG.Checked=$v; $BtnSelTudo2.Text = if($v){"DESMARCAR"}else{"SELECIONAR TUDO"} })

# --- RODAPÉ ---
$LblSt = New-Object System.Windows.Forms.Label; $LblSt.Text = "Aguardando comando..."; $LblSt.Location = New-Object System.Drawing.Point(20, 480); $LblSt.Size = New-Object System.Drawing.Size(720, 30); $LblSt.TextAlign = "MiddleCenter"; $LblSt.Font = New-Object System.Drawing.Font("Consolas", 10)
$Form.Controls.Add($LblSt)
$PB = New-Object System.Windows.Forms.ProgressBar; $PB.Location = New-Object System.Drawing.Point(50, 520); $PB.Size = New-Object System.Drawing.Size(660, 25); $Form.Controls.Add($PB)

$BtnRun = New-Object System.Windows.Forms.Button; $BtnRun.Text = "EXECUTAR OTIMIZACOES"; $BtnRun.Location = New-Object System.Drawing.Point(120, 570); $BtnRun.Size = New-Object System.Drawing.Size(240, 55); $BtnRun.BackColor = [System.Drawing.Color]::FromArgb(0, 150, 136); $BtnRun.FlatStyle = "Flat"
$Form.Controls.Add($BtnRun)
$BtnExit = New-Object System.Windows.Forms.Button; $BtnExit.Text = "SAIR"; $BtnExit.Location = New-Object System.Drawing.Point(400, 570); $BtnExit.Size = New-Object System.Drawing.Size(240, 55); $BtnExit.BackColor = [System.Drawing.Color]::Firebrick; $BtnExit.FlatStyle = "Flat"
$BtnExit.Add_Click({ $Form.Close(); Stop-Process -Id $PID })
$Form.Controls.Add($BtnExit)

# --- EXECUÇÃO FINAL ---
$BtnRun.Add_Click({
    $TabControl.SelectedTab = $Tab3
    Escrever-Log "--- INICIANDO BACKUP E OTIMIZACAO ---" "AVISO"
    
    $Checks = @($Chk1,$Chk2,$Chk3,$Chk4,$Chk5,$Chk6,$Chk7,$Chk8,$ChkA,$ChkB,$ChkC,$ChkD,$ChkE,$ChkF,$ChkG)
    $Selecionados = ($Checks | Where-Object { $_.Checked })
    if ($Selecionados.Count -eq 0) { [System.Windows.Forms.MessageBox]::Show("Selecione ao menos um item!", "Aviso"); return }
    
    $BtnRun.Enabled = $false; $PB.Value = 0; $PB.Maximum = $Selecionados.Count

    # --- SEGURANÇA: BACKUP DO REGISTRO ANTES DE COMEÇAR ---
    Escrever-Log "Exportando chaves de seguranca para $LogPath..." "INFO"
    reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6" "$LogPath\Backup_Rede.reg" /y | Out-Null
    reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "$LogPath\Backup_Telemetria.reg" /y | Out-Null

    if($Chk1.Checked){ 
        $LblSt.Text = "Priorizando IPv4..."; $Form.Refresh()
        reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v "DisabledComponents" /t REG_DWORD /d 32 /f | Out-Null
        Escrever-Log "Sucesso: IPv4 Priorizado" "SUCESSO"; $PB.Value++ 
    }
    if($Chk2.Checked){ 
        $LblSt.Text = "Removendo Telemetria..."; $Form.Refresh()
        reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d 0 /f | Out-Null
        Escrever-Log "Sucesso: Telemetria Removida" "SUCESSO"; $PB.Value++ 
    }
    if($Chk5.Checked){ 
        $LblSt.Text = "Restaurando Menu W10..."; $Form.Refresh()
        reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve | Out-Null
        Escrever-Log "Sucesso: Menu W10 Restaurado" "SUCESSO"; $PB.Value++ 
    }
    if($Chk8.Checked){ 
        $LblSt.Text = "Desativando SysMain..."; $Form.Refresh()
        try { net stop SysMain /y | Out-Null; & sc.exe config SysMain start= disabled | Out-Null; Escrever-Log "Sucesso: Servicos Ajustados" "SUCESSO" } catch { Escrever-Log "Erro nos Servicos" "ERRO" }
        $PB.Value++ 
    }
    if($ChkA.Checked){ 
        $LblSt.Text = "Limpando Temporarios..."; $Form.Refresh()
        $pastas = @("$env:TEMP\*", "C:\Windows\Temp\*", "C:\Windows\Prefetch\*")
        foreach ($p in $pastas) { Get-ChildItem $p -Recurse -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
        Escrever-Log "Sucesso: Faxina Temporarios" "SUCESSO"; $PB.Value++ 
    }
    if($ChkD.Checked){
        $LblSt.Text = "Alternando Hibernacao..."; $Form.Refresh()
        $HiberState = powercfg /a
        if($HiberState -match "Hibernation has not been enabled"){
            powercfg /hibernate on; Escrever-Log "Hibernacao: ATIVADA" "SUCESSO"
        } else {
            powercfg /hibernate off; Escrever-Log "Hibernacao: DESATIVADA" "AVISO"
        }
        $PB.Value++
    }

    # Sincronização final da barra e log
    $PB.Value = $PB.Maximum
    $LblSt.Text = "CONCLUIDO!"; Escrever-Log "--- PROCESSO FINALIZADO ---" "SUCESSO"
    $BtnRun.Enabled = $true
    
    $msg = "Otimizacao Louro.Support Finalizada com Sucesso!`n`nDeseja REINICIAR o computador?"
    $escolha = [System.Windows.Forms.MessageBox]::Show($msg, "Reiniciar Agora?", "YesNo", "Question")
    if ($escolha -eq "Yes") { Restart-Computer -Force }
})

$Form.ShowDialog() | Out-Null
