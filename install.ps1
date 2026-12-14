# Installs or updates the do-task skill for Claude Code (terminal and desktop app).
# Usage: irm https://raw.githubusercontent.com/cbevss/claude-do-task/main/install.ps1 | iex

& {
    $ErrorActionPreference = "Stop"
    $ProgressPreference = "SilentlyContinue"

    $url = "https://raw.githubusercontent.com/cbevss/claude-do-task/main/.claude/skills/do-task/SKILL.md"
    $config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME ".claude" }
    $dest = Join-Path $config "skills\do-task"
    $file = Join-Path $dest "SKILL.md"
    $temp = [IO.Path]::GetTempFileName()

    try {
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $temp
        $head = @(Get-Content $temp -TotalCount 2)
        if ($head[0] -ne "---" -or $head[1] -ne "name: do-task") {
            throw "The download isn't the do-task skill. Nothing was installed."
        }

        if (Test-Path $file) {
            if ((Get-FileHash $file).Hash -eq (Get-FileHash $temp).Hash) {
                Write-Host "do-task is already up to date: $file"
                return
            }
            $backup = "$file.$(Get-Date -Format yyyyMMddHHmmss).bak"
            Copy-Item $file $backup
            Write-Host "Backed up the previous version: $backup"
        }

        New-Item -ItemType Directory -Force $dest | Out-Null
        Copy-Item $temp $file
        Write-Host "Installed do-task: $file"
        Write-Host "Type /do-task in Claude Code. If it isn't listed, run /reload-skills or start a new session."
    }
    finally {
        Remove-Item $temp -ErrorAction SilentlyContinue
    }
}
