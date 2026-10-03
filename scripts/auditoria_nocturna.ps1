<#
Auditoría nocturna de n8n: foto → Opus y Codex en paralelo → verificador → reporte + Telegram.
La corre el Programador de tareas (lunes, miércoles y viernes 3:00). Plan: today's plan/auditoria-nocturna.md.

Las corridas viven fuera del repo (%LOCALAPPDATA%\auditoria-nocturna\<fecha>) por dos razones:
la foto tiene datos reales, y Claude, corriendo desde una carpeta fuera del repo, no carga ni la
memoria del proyecto ni AGENTS.md (la auditoría mira "desde afuera").

Uso manual:  powershell -NoProfile -ExecutionPolicy Bypass -File scripts\auditoria_nocturna.ps1 [-SinTelegram] [-Rapida]
-Rapida usa modelos chicos (haiku, Codex en esfuerzo bajo) y una carpeta aparte, para probar el circuito sin gastar cuota ni tocar el estado real.
#>
param([switch]$SinTelegram, [switch]$Rapida)

$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
$Base = Join-Path $env:LOCALAPPDATA $(if ($Rapida) { 'auditoria-nocturna-prueba' } else { 'auditoria-nocturna' })
$Fecha = Get-Date -Format 'yyyy-MM-dd'
$Corrida = Join-Path $Base $Fecha
$n = 2
while (Test-Path $Corrida) { $Corrida = Join-Path $Base "$Fecha-$n"; $n++ }
$Nombre = Split-Path -Leaf $Corrida
$Salida = Join-Path $Corrida 'salida'
$Claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
$Codex = Join-Path $env:APPDATA 'npm\codex.cmd'
$MinutosLectores = 120
$MinutosVerificador = 45
$CorridasGuardadas = 12
$env:PYTHONIOENCODING = 'utf-8'
$ModeloClaude = if ($Rapida) { 'haiku' } else { 'opus' }
$EsfuerzoCodex = if ($Rapida) { 'low' } else { 'high' }
$ModeloCodex = if ($Rapida) { 'gpt-6-luna' } else { 'gpt-6-astra' }

New-Item -ItemType Directory -Force $Corrida | Out-Null
Start-Transcript -Path (Join-Path $Corrida 'log.txt') | Out-Null
$paso = 'inicio'

function Avisar([string]$modo, [string]$arg) {
    if ($SinTelegram) { Write-Output "[sin Telegram] $modo $arg"; return }
    & python (Join-Path $Raiz 'scripts\avisar_telegram.py') $modo $arg
}

function Esperar($proceso, [int]$minutos, [string]$quien) {
    if (-not $proceso.WaitForExit($minutos * 60 * 1000)) {
        Write-Output "$quien superó $minutos min; se corta."
        & taskkill /PID $proceso.Id /T /F | Out-Null
        return $false
    }
    return $true
}

function Tiene-Contenido([string]$ruta) {
    (Test-Path $ruta) -and ((Get-Item $ruta).Length -gt 200)
}

try {
    Write-Output "Auditoría $Nombre — arranque $(Get-Date -Format 'HH:mm:ss')"

    $paso = 'foto de n8n'
    & python (Join-Path $Raiz 'scripts\n8n_foto.py') preparar $Corrida
    if ($LASTEXITCODE -ne 0) { throw "n8n_foto.py terminó con código $LASTEXITCODE" }

    $paso = 'lectores'
    $pedidoCodex = 'Leé contexto/instrucciones.md y seguilas al pie de la letra. Sos el lector Codex. ' +
                   'Tu respuesta final tiene que ser el reporte completo en el formato que piden las instrucciones, sin nada antes ni después.'
    $codex = Start-Process -FilePath $Codex -WorkingDirectory $Corrida -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $Corrida 'codex-consola.txt') `
        -RedirectStandardError (Join-Path $Corrida 'codex-errores.txt') `
        -ArgumentList @('exec', '--skip-git-repo-check', '--sandbox', 'read-only', '--ephemeral', '-m', $ModeloCodex,
                        '-c', "model_reasoning_effort=$EsfuerzoCodex", '-o', "`"$Salida\codex.md`"", "`"$pedidoCodex`"")

    $pedidoOpus = 'Leé contexto/instrucciones.md y seguilas al pie de la letra. Sos el lector Opus. ' +
                  'Escribí el reporte en salida/opus.md. Si hay más de 6 workflows en seleccion.json, podés repartir la lectura ' +
                  'en subagentes (uno por grupo de workflows parecidos, pasándoles las instrucciones y patrones) y unir vos los resultados.'
    $opus = Start-Process -FilePath $Claude -WorkingDirectory $Corrida -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $Corrida 'opus-consola.txt') `
        -RedirectStandardError (Join-Path $Corrida 'opus-errores.txt') `
        -ArgumentList @('-p', "`"$pedidoOpus`"", '--model', $ModeloClaude, '--restricted',
                        '--tools', 'Read,Glob,Grep,Write,Agent', '--strict-mcp-config',
                        '--permission-mode', 'dontAsk', '--allowedTools', '"Edit(./salida/opus.md)"')

    $okCodex = Esperar $codex $MinutosLectores 'Codex'
    $okOpus = Esperar $opus $MinutosLectores 'Opus'
    $hayCodex = $okCodex -and (Tiene-Contenido "$Salida\codex.md")
    $hayOpus = $okOpus -and (Tiene-Contenido "$Salida\opus.md")
    Write-Output "Lectores terminados $(Get-Date -Format 'HH:mm:ss'): Opus=$hayOpus Codex=$hayCodex"
    if (-not ($hayCodex -or $hayOpus)) { throw 'ninguno de los dos lectores dejó reporte' }

    $paso = 'verificador'
    $pedidoVerif = 'Leé contexto/verificador.md y seguilo al pie de la letra. Escribí el reporte final en salida/reporte.md. ' +
                   "La fecha de esta auditoría es $Fecha."
    $verif = Start-Process -FilePath $Claude -WorkingDirectory $Corrida -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $Corrida 'verificador-consola.txt') `
        -RedirectStandardError (Join-Path $Corrida 'verificador-errores.txt') `
        -ArgumentList @('-p', "`"$pedidoVerif`"", '--model', $ModeloClaude, '--restricted',
                        '--tools', 'Read,Glob,Grep,Write', '--strict-mcp-config',
                        '--permission-mode', 'dontAsk', '--allowedTools', '"Edit(./salida/reporte.md)"')
    if (-not (Esperar $verif $MinutosVerificador 'Verificador') -or -not (Tiene-Contenido "$Salida\reporte.md")) {
        throw 'el verificador no dejó reporte'
    }

    $paso = 'chequeo de datos reales'
    & python (Join-Path $Raiz 'scripts\hooks\check_datos.py') "$Salida\reporte.md"
    $limpio = ($LASTEXITCODE -eq 0)

    $paso = 'copia al repo'
    $destino = Join-Path $Raiz "auditoria nocturna\reportes\$Nombre.md"
    if ($Rapida) {
        # La prueba rápida no ensucia el repo: el reporte queda en la carpeta de prueba.
        $destino = "$Salida\reporte.md"
    } elseif ($limpio) {
        Copy-Item "$Salida\reporte.md" $destino
    } else {
        # No entra al repo con datos reales: queda en la corrida para revisarlo a mano.
        Write-Output 'El reporte tiene datos reales: queda solo en la carpeta de la corrida.'
    }

    $paso = 'estado'
    & python (Join-Path $Raiz 'scripts\n8n_foto.py') confirmar $Corrida

    $paso = 'aviso'
    if ($limpio) {
        Avisar 'ok' $destino
    } else {
        Avisar 'fallo' "El reporte $Nombre tiene datos reales y no se copió al repo. Está en la carpeta de la corrida (%LOCALAPPDATA%\auditoria-nocturna\$Nombre)."
    }
    Write-Output "Fin $(Get-Date -Format 'HH:mm:ss')"
}
catch {
    Write-Output "FALLÓ en '$paso': $($_.Exception.Message)"
    try { Avisar 'fallo' "Paso: $paso. Detalle en %LOCALAPPDATA%\auditoria-nocturna\$Nombre\log.txt" } catch { Write-Output 'Tampoco se pudo avisar por Telegram.' }
}
finally {
    Get-ChildItem $Base -Directory | Sort-Object Name -Descending | Select-Object -Skip $CorridasGuardadas |
        ForEach-Object { Remove-Item $_.FullName -Recurse -Force }
    Stop-Transcript | Out-Null
}
