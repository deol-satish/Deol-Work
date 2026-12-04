$root = $PSScriptRoot

$api     = Join-Path $root 'OnsiteLiveV2\OnsiteLiveV2.Web.Api'
$finance = Join-Path $root 'OnsiteFinance\OnsiteFinance.Api'
$web     = Join-Path $root 'Web\fuse-angular'

$wtArgs = @(
    '-w new'
    "new-tab --title `"OnsiteLiveV2 API`" --suppressApplicationTitle -d `"$api`" powershell -NoExit -Command `"dotnet watch run --launch-profile https`""
    ';'
    "split-pane -V --title `"Finance API`" --suppressApplicationTitle -d `"$finance`" powershell -NoExit -Command `"dotnet watch run --launch-profile OnsiteFinance.Api`""
    ';'
    "split-pane -H --title `"Kofax Web`" --suppressApplicationTitle -d `"$web`" powershell -NoExit -Command `"npm start`""
) -join ' '

Start-Process wt.exe -ArgumentList $wtArgs
