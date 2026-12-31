# Auto-Organizer for E:\IMP
# Watches: C:\Users\Yousef Ahmed\Downloads, D:\IMP\DWN, D:\IMP (root), E:\IMP\DWN, E:\IMP (root)
param(
    [switch]$RunOnce
)

$ErrorActionPreference = "SilentlyContinue"
$root = "E:\IMP"
$logFile = Join-Path $root "_AutoOrganizer\organizer.log"
$watchDirs = @(
    "C:\Users\Yousef Ahmed\Downloads",
    "D:\IMP\DWN",
    "D:\IMP",
    "E:\IMP\DWN",
    "E:\IMP"
)

# Extensions & filenames to ignore (in-progress downloads, system files)
$ignoreExt = @('.crdownload', '.part', '.tmp', '.download', '.opdownload', '.aria2', '.!ut')
$ignoreNames = @('desktop.ini', 'thumbs.db', 'organizer.log')

function Write-Log($msg) {
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$ts] $msg"
    if ((Test-Path -LiteralPath $logFile) -and ((Get-Item -LiteralPath $logFile).Length -gt 2MB)) {
        Move-Item -LiteralPath $logFile -Destination "$logFile.old" -Force
    }
    Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8
}

function Test-FileReady($path) {
    try {
        $stream = [System.IO.File]::Open($path, 'Open', 'ReadWrite', 'None')
        $stream.Close()
        $stream.Dispose()
        return $true
    } catch {
        return $false
    }
}

function Get-Category($file) {
    $n = $file.Name
    $nl = $n.ToLowerInvariant()
    $ext = $file.Extension.ToLowerInvariant()

    # Temp / lock / .dat
    if ($nl -like '.~lock.*' -or $nl -in @('user3.dat', 'user4.dat')) {
        return "09_Temp_and_Misc"
    }

    # Sensitive keys & OAuth secrets
    if ($nl -like 'client_secret_*' -or $ext -eq '.key') {
        return "04_Keys_and_Secrets"
    }

    # Fitness & personal
    if ($nl -like 'elite_training_system*' -or $nl -like 'pelland_2024_training_system*' -or $nl -like 'the+resistance+training*') {
        return "08_Fitness_and_Personal"
    }

    # Games & mods
    if ($nl -like 'pipsi-*' -or $nl -like 'tokky-zzz*' -or $nl -like 'hexinton*' -or
        $nl -like 'honkai-star-rail-experience*' -or $nl -like 'repo-steamrip*' -or
        $nl -like 'ultrakill-steamrip*' -or $nl -like 'dead cells*.torrent' -or
        $nl -like 'unlockfps_nc*' -or $ext -eq '.acf' -or $nl -eq 'graphicsconfig.xml' -or
        $nl -like 'paimonmoe_wish_history*' -or $nl -like 'ab epic ultimate*') {
        return "06_Games_and_Mods"
    }

    # Software & installers (non-course)
    if ($nl -like 'msteamssetup*' -or $nl -like 'githubdesktopsetup*' -or $nl -like 'tarjimha-*' -or
        $nl -like 'winrar-*' -or $nl -eq 'rdcfg.exe' -or $nl -like 'cloudflare_warp*' -or
        $nl -eq 'geek.zip' -or $ext -eq '.winmd' -or $nl -like 'hydra-installer*' -or
        $ext -in @('.exe', '.msi')) {
        # Keep assembly tools in Assembly folder
        if ($nl -like 'dosbox*' -or $nl -like 'gui turbo assembler*' -or $nl -in @('gh.exe', 'debug.exe')) {
            return "01_University\Assembly"
        }
        return "07_Software_and_Installers"
    }

    # Work & Freelance
    if ($n -like '*إثبات*' -or $n -like '*دليل_إثبات*') {
        return "02_Work_and_Freelance\Proof_of_Work"
    }
    if ($nl -like 'youssef elbahrawy - resume*' -or $nl -like 'youssef_elbahrawy_cv*' -or
        $nl -like 'cv writing handout*' -or $nl -like 'linkedin-skills-main*' -or
        $nl -like '*portfolio building handout*' -or $nl -like '*career action plan*' -or
        $nl -like '*employment coaching*') {
        return "02_Work_and_Freelance\Resume_and_CV"
    }
    if ($nl -like 'financial_proposal*' -or $nl -like 'technical_proposal*' -or
        $nl -like 'proposal template*' -or $nl -like 'moving_automation_proposal*' -or
        $nl -like 'ai content automation proposal*' -or $nl -like 'project deliverables template*' -or
        $nl -like 'project documentation*' -or $nl -like 'project roadmap*' -or
        $nl -like 'r5- project documentation*' -or $n -like 'project الشاحنه*' -or
        $nl -like 'business_model_technical_strategy*' -or $nl -like 'roadmap_prompt*' -or
        $nl -like 'workflow_documentation*') {
        return "02_Work_and_Freelance\Proposals"
    }

    # University
    if ($nl -like 'assembly*' -or $nl -like 'fci_3cs_assembly*' -or $nl -like '8086 chess*' -or
        $nl -like 'chess_code_explanation*' -or
        $nl -like 'lab 5-*' -or $nl -like 'lab 6-*' -or $nl -like 'lab 7-*' -or
        $nl -like 'lab01*' -or $nl -like 'lab06*' -or $nl -in @('gh.asm','gh.exe','gh.obj','debug.exe') -or
        $nl -like 'dosbox*' -or $nl -like 'gui turbo assembler*' -or
        $nl -like 'stringreverse*' -or $nl -like 'print 1-100*' -or $nl -like 'alphaprint*' -or
        $nl -like 'enter two digits*' -or $nl -like 'to get max num*' -or $nl -like 'vowel counter*' -or
        $ext -in @('.asm', '.obj')) {
        return "01_University\Assembly"
    }
    if ($nl -like 'chapter 6 - network*' -or $nl -like 'chapter 7 - network*' -or
        $nl -like 'computer_networks*' -or $nl -like 'ip_addressing_solved*' -or
        $nl -like 'saher_waleed_subnetting*' -or $ext -eq '.pkt' -or
        $n -like '*شرح أوامر سيسكو*' -or $nl -like 'dc questions*') {
        return "01_University\Networks"
    }
    if ($nl -like 'prolog-week*' -or $nl -like '*logic programming*' -or $nl -like 'lec5_logic*' -or
        $nl -like 'fci_cs_forth-grade_logic*' -or $nl -like 'cs313p*' -or $nl -like 'logic_programming_exam*' -or
        $nl -like 'logic_lecture*') {
        return "01_University\Logic_Programming"
    }
    if ($nl -like '*algorithms*') {
        return "01_University\Algorithms"
    }
    if ($nl -like 'chapter_1_study_guide*' -or $nl -like 'chapter_2_study_guide*' -or
        $nl -like 'chapter_3_study_guide*' -or $nl -like 'chapter_3_two_page*' -or
        $nl -like 'architectural_design_study_guide*' -or $nl -like 'requirements_engineering_study_guide*' -or
        $nl -like 'software_testing_study_guide*' -or $nl -like 'software_engineering*' -or
        $nl -like 'week6_business_model*' -or $nl -like 'erd_mapping_table*' -or
        $nl -like 'shorts_automation_class_diagram*' -or $nl -like 'shortsautomation_simp*' -or
        $nl -like 'shorts_automation_java*' -or $ext -in @('.simp','.bak','.user') -or
        $nl -eq 'mcq_1&2.pdf' -or $nl -like 'my practical quetions*' -or
        $nl -like 'week 12 progress presentation*') {
        return "01_University\Software_Engineering"
    }
    if ($n -like 'جدول*' -or $n -like 'جداول*' -or $n -like 'مجموعة الساعة*' -or
        $n -like 'كسم ام العملي*' -or $nl -like 'midterm exams table*' -or
        $nl -like 'group_*_final_list*' -or $nl -like 'teams*' -or
        $nl -like 'nha_final project*' -or $nl -like 'finalproject*' -or $ext -eq '.seb' -or
        $nl -like 'student_pack*' -or $nl -like 'materials.zip' -or $nl -like 'session *') {
        return "01_University\Schedules_and_Admin"
    }

    # Projects & Code
    if ($nl -like 'ai automation & n8n*' -or $nl -like 'social media automation*' -or
        $nl -like 'auto_publish_social_ai_studio*' -or $n -like '*سكريبت البريزنتيشن*' -or
        $nl -like 'my workflow*' -or $nl -like 'final core , database enhancements*' -or
        $nl -like 'team-config.json' -or $nl -like 'nous*' -or $nl -like 'insights*' -or
        $nl -like '*template-prompt-library*' -or $nl -like 'open-multi-agent-main*' -or
        $nl -like 'shorts_automation_project_overview*' -or $nl -like 'fitcoach-ai-*' -or
        $nl -like 'module*session*' -or $ext -eq '.ipynb') {
        return "03_Projects_and_Code\AI_and_n8n_Automation"
    }
    if ($ext -in @('.html', '.htm')) {
        return "03_Projects_and_Code\Web_and_HTML"
    }
    if ($ext -in @('.py', '.sh', '.json', '.xml', '.md') -or $nl -like 'partsexport*' -or
        $nl -like '0.96739400*' -or $nl -like '204cd9d4*' -or $nl -eq 'files.zip' -or
        $nl -eq 'new folder.zip' -or $nl -like 'mian23n*' -or $nl -like 'persona3-fixed-src*' -or
        $nl -like 'rehomedslwedsldsl*') {
        return "03_Projects_and_Code\Scripts_and_Data"
    }

    # Media
    if ($ext -in @('.jpg', '.jpeg', '.png', '.webp')) {
        return "05_Media\Images"
    }
    if ($ext -eq '.gif') {
        return "05_Media\GIFs"
    }
    if ($ext -eq '.mp4' -or $nl -like '0822_*_fhd.zip' -or $nl -like '4598_*_fhd.zip') {
        return "05_Media\Videos_and_Anime"
    }
    if ($ext -eq '.mp3') {
        return "05_Media\Audio"
    }

    # Generic fallback by document type
    if ($ext -in @('.pdf', '.docx', '.doc', '.pptx', '.ppt', '.xlsx', '.xls', '.csv')) {
        return "01_University\Schedules_and_Admin"
    }
    if ($ext -in @('.zip', '.rar', '.7z')) {
        return "03_Projects_and_Code\Scripts_and_Data"
    }

    return "09_Temp_and_Misc"
}

function Find-ExactDuplicate($file, $destDir) {
    if (-not (Test-Path -LiteralPath $destDir)) { return $null }
    $candidates = Get-ChildItem -LiteralPath $destDir -File -Force | Where-Object { $_.Length -eq $file.Length }
    if (-not $candidates) { return $null }
    $srcHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    if (-not $srcHash) { return $null }
    foreach ($c in $candidates) {
        $cHash = (Get-FileHash -LiteralPath $c.FullName -Algorithm SHA256).Hash
        if ($cHash -eq $srcHash) { return $c.FullName }
    }
    return $null
}

function Process-WatchDirs {
    $stats = @{ Moved = 0; Dupes = 0 }
    foreach ($dir in $watchDirs) {
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        $files = Get-ChildItem -LiteralPath $dir -File -Force
        foreach ($f in $files) {
            $ext = $f.Extension.ToLowerInvariant()
            $nl = $f.Name.ToLowerInvariant()
            if ($ignoreExt -contains $ext) { continue }
            if ($ignoreNames -contains $nl) { continue }
            if ($nl -like '.~lock.*') { continue }

            # Wait until file is completely unlocked
            if (-not (Test-FileReady $f.FullName)) { continue }

            # Skip files modified less than 2 seconds ago when running continuously
            if (-not $RunOnce) {
                $age = (Get-Date) - $f.LastWriteTime
                if ($age.TotalSeconds -lt 2) { continue }
            }

            $cat = Get-Category $f
            $destDir = Join-Path $root $cat
            if (-not (Test-Path -LiteralPath $destDir)) {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            }

            # Check for exact SHA-256 duplicate in destination
            $dupeOf = Find-ExactDuplicate $f $destDir
            if ($dupeOf) {
                Remove-Item -LiteralPath $f.FullName -Force
                Write-Log "[DUPLICATE REMOVED] $($f.FullName) (matches $dupeOf)"
                $stats.Dupes++
                continue
            }

            # Move file cleanly (avoid overwriting different file with same name)
            $destPath = Join-Path $destDir $f.Name
            if (Test-Path -LiteralPath $destPath) {
                $base = [System.IO.Path]::GetFileNameWithoutExtension($f.Name)
                $suffix = 1
                do {
                    $destPath = Join-Path $destDir "${base}_$suffix$($f.Extension)"
                    $suffix++
                } while (Test-Path -LiteralPath $destPath)
            }
            Move-Item -LiteralPath $f.FullName -Destination $destPath -Force
            Write-Log "[MOVED] $($f.FullName) -> $destPath"
            $stats.Moved++
        }
    }
    return $stats
}

if ($RunOnce) {
    $res = Process-WatchDirs
    Write-Output "RunOnce complete: Moved=$($res.Moved), DuplicatesRemoved=$($res.Dupes)"
    exit 0
}

# Single-instance mutex so only one watcher runs
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Global\IMP_AutoOrganizer_Mutex", [ref]$createdNew)
if (-not $createdNew) {
    Write-Log "[INFO] Another instance is already running. Exiting."
    exit 0
}

Write-Log "[STARTED] Auto-Organizer watching: $($watchDirs -join ', ')"
try {
    while ($true) {
        $null = Process-WatchDirs
        Start-Sleep -Seconds 3
    }
} finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}
