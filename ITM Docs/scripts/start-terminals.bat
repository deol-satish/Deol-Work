@echo off

@REM echo Starting Angular app...
@REM start powershell -NoExit -Command "Set-Location 'C:\Users\ITM-DEOL-PC\source\Github\Onsitelive\Web\fuse-angular'; npm start"

@REM echo Opening Visual Studio solution...
@REM start "" "C:\Users\ITM-DEOL-PC\source\Github\Onsitelive\OnsiteLiveV2\OnsiteLiveV2.sln"


echo Starting .NET API...
@REM start powershell -NoExit -Command "dotnet run --launch-profile https --project 'C:\Users\ITM-DEOL-PC\source\Github\Onsitelive\OnsiteLiveV2\OnsiteLiveV2.Web.Api\OnsiteLiveV2.Web.Api.csproj'"

echo Opening Cursor projects...
start "" cursor "C:\Users\ITM-DEOL-PC\source\Github\ITMagnet-Docs"
start "" cursor "C:\Users\ITM-DEOL-PC\source\Github\Onsitelive"


echo Opening Postman, Spotify, GitHub Desktop...
start "" "%LocalAppData%\Programs\Postman\Postman.exe"
start "" "%AppData%\Spotify\Spotify.exe"
start "" "%LocalAppData%\GitHubDesktop\GitHubDesktop.exe"


