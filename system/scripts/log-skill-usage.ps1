<#
.SYNOPSIS
  Logs every skill invocation: which skill, and whether Claude or the user started it. Never blocks (always exits 0).

.DESCRIPTION
  Two registrations, because one event does not see both paths (hooks reference, UserPromptExpansion,
  read raw 2026-12-28):
    PreToolUse, matcher Skill  - Claude called the Skill tool       -> trigger "model"
    UserPromptExpansion        - the user typed /name in the prompt -> trigger "user"
  One JSON line per invocation goes to outputs/fanouts/_skill-usage.jsonl:
    ts, session_id, skill, trigger, source, agent_id, agent_type
  source is the command_source of a typed command (null on the model path). agent_id and agent_type are
  null in the main session. The skill's arguments and the prompt text are NOT logged.
  A record that could not be written leaves a line in outputs/fanouts/_skill-usage.errors.log, never the input.
  Not seen: a skill preloaded through a subagent's skills: field, and a SKILL.md opened with Read.
#>
$ErrorActionPreference = 'Stop'
$errLog = $null
$skill = ''
$trigger = ''
$enc = New-Object System.Text.UTF8Encoding $false  # no BOM: strict JSON parsers reject record 1 otherwise
try {
    $raw = (New-Object System.IO.StreamReader([Console]::OpenStandardInput(), (New-Object System.Text.UTF8Encoding $false))).ReadToEnd()  # hook input is UTF-8; [Console]::In would decode it with the console's legacy code page
    if (-not $raw) { exit 0 }

    $root = $env:CLAUDE_PROJECT_DIR
    if (-not $root) { $root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path }
    $dir = Join-Path $root 'outputs/fanouts'
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $errLog = Join-Path $dir '_skill-usage.errors.log'

    $j = $raw | ConvertFrom-Json

    $source = $null
    if ($j.hook_event_name -eq 'PreToolUse' -and $j.tool_name -eq 'Skill') {
        $skill = $j.tool_input.skill
        $trigger = 'model'
    } elseif ($j.hook_event_name -eq 'UserPromptExpansion' -and $j.expansion_type -eq 'slash_command') {
        $skill = $j.command_name
        $trigger = 'user'
        $source = $j.command_source
    } else { exit 0 }
    if (-not $skill) { exit 0 }

    $entry = [ordered]@{
        ts         = (Get-Date).ToString('s')
        session_id = $j.session_id
        skill      = $skill
        trigger    = $trigger
        source     = $source
        agent_id   = $j.agent_id
        agent_type = $j.agent_type
    }
    $line = ($entry | ConvertTo-Json -Compress) + [Environment]::NewLine
    $path = Join-Path $dir '_skill-usage.jsonl'
    for ($i = 0; $i -lt 5; $i++) {
        try { [System.IO.File]::AppendAllText($path, $line, $enc); break }
        catch {  # two sessions appending at once
            if ($i -eq 4) { throw }
            Start-Sleep -Milliseconds 100
        }
    }
} catch {
    # The error type only: a JSON parse message quotes the input, which can hold the prompt.
    try {
        if ($errLog) {
            $msg = "record lost: skill=$skill trigger=$trigger error=" + $_.Exception.GetBaseException().GetType().Name
            [System.IO.File]::AppendAllText($errLog, ((Get-Date).ToString('s') + ' ' + $msg + [Environment]::NewLine), $enc)
        }
    } catch { }
}
exit 0
