; =====================================================================
; Inno Setup 6 - Software Restaurante (Agente de impresión y POS)
; Salida: build\installer\Installer Software Restaurante.exe
;
; Compilar con installer\build_windows_installer.ps1 (compila Flutter, toma la
; versión del pubspec y llama a ISCC). Para compilar solo el instalador:
;   ISCC /DMyAppVersion=2.0.0 installer\windows_installer.iss
;
; Instala en una PC Windows 10/11 de 64 bits (también ARM64 con emulación x64):
;   - Microsoft Visual C++ Runtime x64 (incluido en el instalador, offline)
;   - Microsoft Edge WebView2 Runtime (se descarga solo si falta)
;   - Regla de firewall (por programa y por puertos) para la red local
;   - Inicio automático opcional para todos los usuarios
; =====================================================================

#ifndef MyAppVersion
  #define MyAppVersion "2.0.0"
#endif
#define MyAppName "Software Restaurante"
#define MyAppPublisher "Software Restaurante"
#define MyAppExeName "SoftwareRestaurante.exe"
#define MyAppSourceDir "..\build\windows\x64\runner\Release"
#define FirewallRuleProgram "Software Restaurante (programa)"
#define FirewallRulePorts "Software Restaurante Print Server"
#define WebView2Url "https://go.microsoft.com/fwlink/p/?LinkId=2124703"

[Setup]
AppId={{D6494F45-7E3E-4B02-8692-23E97F19E923}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
VersionInfoVersion={#MyAppVersion}
VersionInfoProductName={#MyAppName}
VersionInfoDescription={#MyAppName} - Instalador
DefaultDirName={autopf64}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
AllowNoIcons=yes
OutputDir=..\build\installer
OutputBaseFilename=Installer Software Restaurante
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
MinVersion=10.0
; La app es de 64 bits: ARM64 con Windows 11 la ejecuta por emulación x64.
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=force
RestartApplications=no
SetupLogging=yes
UsedUserAreasWarning=no
ShowLanguageDialog=auto
UsePreviousLanguage=no

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
spanish.StartupDescription=Iniciar automáticamente con Windows en segundo plano (Recomendado)
spanish.StartupGroup=Opciones de inicio:
spanish.FirewallStatusMsg=Configurando permisos de red local y firewall...
spanish.VCRedistStatusMsg=Instalando Microsoft Visual C++ Runtime...
spanish.WebView2StatusMsg=Instalando Microsoft Edge WebView2 Runtime...
spanish.WebView2Downloading=Descargando Microsoft Edge WebView2 Runtime...
spanish.WebView2Failed=No se pudo descargar WebView2 Runtime (se necesita internet).%nLa impresión funcionará, pero la pantalla del POS integrada no abrirá hasta instalarlo desde:%nhttps://developer.microsoft.com/microsoft-edge/webview2
english.StartupDescription=Start automatically with Windows in background (Recommended)
english.StartupGroup=Startup options:
english.FirewallStatusMsg=Configuring local network and firewall permissions...
english.VCRedistStatusMsg=Installing Microsoft Visual C++ Runtime...
english.WebView2StatusMsg=Installing Microsoft Edge WebView2 Runtime...
english.WebView2Downloading=Downloading Microsoft Edge WebView2 Runtime...
english.WebView2Failed=Could not download WebView2 Runtime (internet is required).%nPrinting will work, but the embedded POS screen will not open until you install it from:%nhttps://developer.microsoft.com/microsoft-edge/webview2

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "startupicon"; Description: "{cm:StartupDescription}"; GroupDescription: "{cm:StartupGroup}"

[InstallDelete]
; Versiones anteriores creaban el inicio automático como acceso directo por usuario.
Type: files; Name: "{userstartup}\{#MyAppName}.lnk"
Type: files; Name: "{commonstartup}\{#MyAppName}.lnk"

[Files]
; Visual C++ Runtime x64 (se ejecuta solo si falta y se elimina al terminar)
Source: "VC_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall; Check: NeedVCRedistX64

; DLLs de Visual C++ en la carpeta de la app: garantizan que arranque aunque falle el runtime global
Source: "vc_dlls\*.dll"; DestDir: "{app}"; Flags: ignoreversion

; Ejecutable con el nombre oficial
Source: "{#MyAppSourceDir}\print_app.exe"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Flags: ignoreversion
; Resto de archivos (dll de Flutter y plugins, data\, fuentes, assets)
Source: "{#MyAppSourceDir}\*"; DestDir: "{app}"; Excludes: "print_app.exe,SoftwareRestaurante.exe"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Registry]
; Inicio automático para todos los usuarios (una sola entrada, sin acceso directo duplicado)
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"""; Flags: uninsdeletevalue; Tasks: startupicon
; Limpia la entrada por usuario de versiones anteriores para no abrir la app dos veces
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; ValueName: "{#MyAppName}"; Flags: deletevalue

[Run]
Filename: "{tmp}\VC_redist.x64.exe"; Parameters: "/install /quiet /norestart"; Flags: runhidden waituntilterminated; StatusMsg: "{cm:VCRedistStatusMsg}"; Check: NeedVCRedistX64
Filename: "{tmp}\MicrosoftEdgeWebview2Setup.exe"; Parameters: "/silent /install"; Flags: runhidden waituntilterminated skipifdoesntexist; StatusMsg: "{cm:WebView2StatusMsg}"; Check: WebView2Downloaded

; Firewall: se borran las reglas previas y se recrean (reinstalar no las duplica).
; Regla por programa: cubre cualquier puerto configurado en la app.
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#FirewallRuleProgram}"""; Flags: runhidden; StatusMsg: "{cm:FirewallStatusMsg}"
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""{#FirewallRuleProgram}"" dir=in action=allow program=""{app}\{#MyAppExeName}"" enable=yes profile=any"; Flags: runhidden
; Regla por puertos por defecto (18069 servidor local, 8080 compatibilidad).
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#FirewallRulePorts}"""; Flags: runhidden
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""{#FirewallRulePorts}"" dir=in action=allow protocol=TCP localport=18069,8080 profile=any"; Flags: runhidden

; Abrir la app con el usuario que instaló (no como administrador)
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#FirewallRuleProgram}"""; Flags: runhidden; RunOnceId: "DelFwProgram"
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#FirewallRulePorts}"""; Flags: runhidden; RunOnceId: "DelFwPorts"

[Code]
var
  WebView2Ready: Boolean;
  DownloadPage: TDownloadWizardPage;

// ---------------------------------------------------------------------
// Visual C++ 2015-2022 Redistributable x64
// ---------------------------------------------------------------------
function NeedVCRedistX64(): Boolean;
var
  Installed: Cardinal;
  Minor: Cardinal;
begin
  // Flutter exige vcruntime140_1.dll (VS 2019 o posterior, Minor >= 20)
  if (not FileExists(ExpandConstant('{sys}\vcruntime140.dll'))) or
     (not FileExists(ExpandConstant('{sys}\vcruntime140_1.dll'))) or
     (not FileExists(ExpandConstant('{sys}\msvcp140.dll'))) then
  begin
    Result := True;
    Exit;
  end;

  Result := True;
  if RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64', 'Installed', Installed) and (Installed = 1) then
    if RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64', 'Minor', Minor) and (Minor >= 20) then
      Result := False;
end;

// ---------------------------------------------------------------------
// WebView2 Runtime (Evergreen): presente en Windows 11 y en la mayoría de
// Windows 10 con Edge actualizado; si falta se descarga el instalador oficial.
// ---------------------------------------------------------------------
function WebView2VersionOk(RootKey: Integer; const SubKey: String): Boolean;
var
  Version: String;
begin
  Result := RegQueryStringValue(RootKey, SubKey, 'pv', Version) and
            (Version <> '') and (Version <> '0.0.0.0');
end;

function WebView2Installed(): Boolean;
begin
  Result :=
    WebView2VersionOk(HKLM64, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') or
    WebView2VersionOk(HKLM64, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') or
    WebView2VersionOk(HKCU, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}');
end;

function WebView2Downloaded(): Boolean;
begin
  Result := WebView2Ready;
end;

procedure InitializeWizard();
begin
  DownloadPage := CreateDownloadPage(SetupMessage(msgWizardPreparing), CustomMessage('WebView2Downloading'), nil);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = wpReady) and (not WebView2Installed()) then
  begin
    DownloadPage.Clear;
    DownloadPage.Add('{#WebView2Url}', 'MicrosoftEdgeWebview2Setup.exe', '');
    DownloadPage.Show;
    try
      try
        DownloadPage.Download;
        WebView2Ready := True;
      except
        WebView2Ready := False;
        if DownloadPage.AbortedByUser then
          Result := False
        else
          SuppressibleMsgBox(CustomMessage('WebView2Failed'), mbInformation, MB_OK, IDOK);
      end;
    finally
      DownloadPage.Hide;
    end;
  end;
end;

// El instalador descargado queda en {tmp} (lo borra Inno Setup al terminar).

// ---------------------------------------------------------------------
// Cerrar instancias previas (activas o colgadas) para liberar archivos y puertos
// ---------------------------------------------------------------------
procedure KillApp();
var
  ErrorCode: Integer;
begin
  ShellExec('open', 'taskkill.exe', '/F /IM {#MyAppExeName} /T', '', SW_HIDE, ewWaitUntilTerminated, ErrorCode);
  ShellExec('open', 'taskkill.exe', '/F /IM print_app.exe /T', '', SW_HIDE, ewWaitUntilTerminated, ErrorCode);
end;

function InitializeSetup(): Boolean;
begin
  KillApp();
  Result := True;
end;

function InitializeUninstall(): Boolean;
begin
  KillApp();
  Result := True;
end;
