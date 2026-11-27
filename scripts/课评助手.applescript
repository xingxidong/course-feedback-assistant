on run
    set appURL to "http://127.0.0.1:8765/"
    try
        do shell script "/usr/bin/curl -fsS --max-time 2 " & quoted form of appURL & " >/dev/null"
        open location appURL
        return
    end try

    set launcherPath to POSIX path of (path to me)
    set projectPath to do shell script "/usr/bin/dirname " & quoted form of launcherPath
    if not my isProjectFolder(projectPath) then
        set projectPath to POSIX path of (choose folder with prompt "请选择包含 start.command 的课评助手目录。")
        if not my isProjectFolder(projectPath) then
            display alert "这个目录里找不到 start.command 或 app.py。"
            return
        end if
    end if

    tell application "Terminal"
        do script "cd " & quoted form of projectPath & " && zsh start.command"
        activate
    end tell
end run

on isProjectFolder(projectPath)
    try
        do shell script "cd " & quoted form of projectPath & " && /usr/bin/test -f start.command && /usr/bin/test -f app.py"
        return true
    on error
        return false
    end try
end isProjectFolder
