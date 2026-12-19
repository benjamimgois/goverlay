unit systemdetector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, StrUtils, FileUtil, IniFiles, Dialogs, configmanager;

const
  // Values of GOVERLAY_PACKAGE_TYPE, read by the launcher and by bgmod.
  // They are identifiers, not the wording shown on the Home tab.
  GOVERLAY_PKG_FLATPAK  = 'flatpak';
  GOVERLAY_PKG_APPIMAGE = 'appimage';
  GOVERLAY_PKG_NATIVE   = 'native';

type
  /// <summary>
  /// GPU vendor types
  /// </summary>
  TGPUVendor = (gpuUnknown, gpuAMD, gpuNVIDIA, gpuIntel);

  /// <summary>
  /// Session type (X11 or Wayland)
  /// </summary>
  TSessionType = (sessionUnknown, sessionX11, sessionWayland);

  /// <summary>
  /// RDNA GPU Architecture generations for Neural Rendering
  /// </summary>
  TRDNAArchitecture = (rdnaUnsupported, rdna3, rdna4);

/// <summary>
/// Detects if the application is running inside a Flatpak sandbox
/// </summary>
/// <returns>True if running in Flatpak, False otherwise</returns>
var
  FFlatpakOverrideForTest: Integer = -1; // -1: auto, 0: force false, 1: force true
function IsRunningInFlatpak: Boolean;

/// <summary>
/// Checks if a command is available in the system PATH
/// </summary>
/// <param name="CommandName">Name of the command to check</param>
/// <returns>True if command exists, False otherwise</returns>
function IsCommandAvailable(const CommandName: string): Boolean;

/// <summary>
/// Checks if a command is available on the host system (for Flatpak)
/// This is used for commands that are never inside the Flatpak sandbox
/// </summary>
/// <param name="CommandName">Name of the command to check</param>
/// <returns>True if command exists on host, False otherwise</returns>
function IsHostCommandAvailable(const CommandName: string): Boolean;

/// <summary>
/// Detects GPU vendor by reading /sys/bus/pci/devices (Flatpak-compatible)
/// </summary>
/// <returns>GPU vendor type</returns>
function DetectGPUVendorFromSys: TGPUVendor;

/// <summary>
/// Detects GPU vendor using lspci command (traditional method)
/// </summary>
/// <returns>GPU vendor type</returns>
function DetectGPUVendorFromLspci: TGPUVendor;

/// <summary>
/// Detects GPU vendor (automatically chooses method based on environment)
/// </summary>
/// <returns>GPU vendor type</returns>
function DetectGPUVendor: TGPUVendor;

/// <summary>
/// Converts GPU vendor enum to string
/// </summary>
/// <param name="Vendor">GPU vendor type</param>
/// <returns>Vendor name as string (AMD, NVIDIA, Intel, unknown)</returns>
function GPUVendorToString(Vendor: TGPUVendor): string;

/// <summary>
/// Detects AMD RDNA architecture (RDNA3 vs RDNA4) from renderer info or sysfs
/// </summary>
function DetectRDNAArchitecture: TRDNAArchitecture;

/// <summary>
/// Detects AMD RDNA architecture (RDNA3 vs RDNA4) from arbitrary text
/// </summary>
/// <param name="Haystack">Text to inspect (case-insensitive)</param>
/// <returns>Detected RDNA architecture</returns>
function DetectRDNAArchitectureFromText(const Haystack: string): TRDNAArchitecture;

/// <summary>
/// Converts RDNA architecture enum to display string
/// </summary>
function RDNAArchitectureToString(Arch: TRDNAArchitecture): string;

/// <summary>
/// Detects whether the provided hardware/session signals represent a handheld device or integrated APU
/// without misclassifying desktop discrete-GPU + Ryzen systems.
/// </summary>
function IsHandheldOrAPUFromSignals(const AGpuText, ACpuText, ADistroText,
  ASteamDeckEnv, ASteamGamepadUiEnv, AGamescopeWaylandEnv, AXdgCurrentDesktopEnv: string): Boolean;

/// <summary>
/// Detects whether the current host/session is a handheld device or integrated APU.
/// </summary>
function IsHandheldOrAPU: Boolean;

/// <summary>
/// Checks if NVIDIA kernel module is loaded
/// </summary>
/// <returns>True if nvidia module is loaded, False otherwise</returns>
function IsNvidiaDriverLoaded: Boolean;

/// <summary>
/// Gets network interfaces from /sys/class/net (Flatpak-compatible)
/// </summary>
/// <returns>List of network interface names</returns>
function GetNetworkInterfacesFromSys: TStringList;

/// <summary>
/// Gets network interfaces using 'ip link' command (traditional method)
/// </summary>
/// <returns>List of network interface names</returns>
function GetNetworkInterfacesFromCommand: TStringList;

/// <summary>
/// Gets network interfaces (automatically chooses method based on environment)
/// </summary>
/// <returns>List of network interface names</returns>
function GetNetworkInterfaces: TStringList;

/// <summary>
/// Gets standard font directories for different distributions
/// </summary>
/// <returns>List of existing font directory paths</returns>
function GetStandardFontDirectories: TStringList;

/// <summary>
/// Detects the current session type (X11 or Wayland)
/// </summary>
/// <returns>Session type</returns>
function DetectSessionType: TSessionType;

/// <summary>
/// Converts session type enum to string
/// </summary>
/// <param name="SessionType">Session type</param>
/// <returns>Session type as string (x11, wayland, unknown)</returns>
function SessionTypeToString(Session: TSessionType): string;

/// <summary>
/// Finds the default executable path for a command
/// </summary>
/// <param name="ExecutableName">Name of the executable</param>
/// <returns>Full path to executable, or just the name if not found</returns>
function FindDefaultExecutablePath(const ExecutableName: string): string;

/// <summary>
/// Gets Linux distribution name
/// </summary>
function GetSysLinuxDistribution: string;

/// <summary>
/// Gets CPU model name
/// </summary>
function GetSysCPUModel: string;

/// <summary>
/// Gets GPU model name
/// </summary>
function GetSysGPUModel: string;

/// <summary>
/// Gets GPU Driver info
/// </summary>
function GetSysGPUDriver: string;

/// <summary>
/// Gets or generates the Goverlay Client ID
/// </summary>
function GetGoverlayClientID: string;
function GetUserNickname: string;
procedure SaveUserNickname(const ANickname: string);
function GetPasCubeNicknameParam: string;
procedure CheckPromptUserNickname;

/// <summary>
/// Checks whether a shared library (e.g. 'libqt6pas') is available on the
/// current system. Works across Ubuntu, Debian, Fedora, OpenSUSE, Arch and
/// NixOS by first querying ldconfig and then scanning the standard lib dirs.
/// </summary>
/// <param name="LibName">Library base name without extension (e.g. 'libqt6pas')</param>
/// <returns>True if any matching .so file is found</returns>
function IsLibraryAvailable(const LibName: string): Boolean;

/// <summary>
/// Runs a command capturing its complete stdout and stderr while it runs.
/// Draining both streams as the child executes means output larger than
/// the pipe buffer cannot deadlock the child in write() (the failure mode
/// of poWaitOnExit + poUsePipes with read-after-exit). Returns True only
/// when the command ran and exited with status 0.
/// </summary>
function CaptureCommandOutput(const Executable: string; const Parameters: array of string;
  out Output: string; out ErrorOutput: string): Boolean;

/// <summary>
/// Checks if a Nerd Font is installed in the system using fc-list
/// </summary>
/// <returns>True if at least one Nerd Font is found</returns>
function IsNerdFontInstalled: Boolean;

/// <summary>
/// Gets the GOverlay packaging identifier used by the launcher scripts
/// </summary>
/// <returns>GOVERLAY_PKG_FLATPAK, GOVERLAY_PKG_APPIMAGE or GOVERLAY_PKG_NATIVE</returns>
function GetGOverlayPackageType: string;

/// <summary>
/// Gets GOverlay installation type (Flatpak, AppImage, or Native) for display
/// </summary>
/// <returns>String indicating installation type</returns>
function GetGOverlayInstallationType: string;

/// <summary>
/// Gets GOverlay package type environment variable prefix
/// </summary>
function GetGOverlayPackageEnv: string;

/// <summary>
/// Checks if the pascube Vulkan test binary is available locally or on PATH.
/// </summary>
function IsPasCubeAvailable: Boolean;

/// <summary>
/// Gets the command string to launch pascube.
/// </summary>
function GetPasCubeCommand: string;


implementation


function CaptureCommandOutput(const Executable: string; const Parameters: array of string;
  out Output: string; out ErrorOutput: string): Boolean;
var
  AProcess: TProcess;
  i: Integer;
  ExitStatus: Integer;
begin
  Result := False;
  Output := '';
  ErrorOutput := '';
  if Executable = '' then Exit;
  AProcess := TProcess.Create(nil);
  try
    try
      AProcess.Executable := Executable;
      for i := Low(Parameters) to High(Parameters) do
        AProcess.Parameters.Add(Parameters[i]);
      // RunCommandLoop drains stdout and stderr while waiting, unlike
      // poWaitOnExit + poUsePipes with read-after-exit, which deadlocks
      // once the child fills the pipe buffer.
      Result := (AProcess.RunCommandLoop(Output, ErrorOutput, ExitStatus) = 0)
        and (ExitStatus = 0);
    except
      Result := False;
    end;
  finally
    AProcess.Free;
  end;
end;

function RunCommand(const Executable: string; const Parameters: array of string; out Output: string): Boolean;
var
  ErrorOutput: string;
begin
  Result := CaptureCommandOutput(Executable, Parameters, Output, ErrorOutput);
  Output := Trim(Output);
end;

function IsRunningInFlatpak: Boolean;
begin
  if FFlatpakOverrideForTest = 1 then Exit(True);
  if FFlatpakOverrideForTest = 0 then Exit(False);
  Result := (GetEnvironmentVariable('FLATPAK_ID') <> '') or FileExists('/.flatpak-info');
end;

function IsCommandAvailable(const CommandName: string): Boolean;
var
  Output: string;
begin
  // We use 'which' to check if command exists
  Result := RunCommand('which', [CommandName], Output);
  if not Result and (CommandName = '7z') then
    Result := RunCommand('which', ['7zz'], Output);
end;

function IsHostCommandAvailable(const CommandName: string): Boolean;
const
  // Common binary paths on Linux systems
  HostPaths: array[0..5] of string = (
    '/usr/bin/',
    '/usr/local/bin/',
    '/bin/',
    '/usr/games/',
    '/usr/local/games/',
    '/opt/bin/'
  );
var
  i: Integer;
  HostPath: string;
begin
  Result := False;
  
  // If not in Flatpak, use regular command check
  if not IsRunningInFlatpak then
  begin
    Result := IsCommandAvailable(CommandName);
    Exit;
  end;
  
  // In Flatpak: check common host paths directly via filesystem
  // The host /usr is typically mounted at /run/host/usr in Flatpak
  for i := Low(HostPaths) to High(HostPaths) do
  begin
    HostPath := '/run/host' + HostPaths[i] + CommandName;
    if FileExists(HostPath) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

function DetectGPUVendorFromSys: TGPUVendor;
var
  SearchRec: TSearchRec;
  VendorFile, DeviceClassFile: string;
  VendorID: string;
  DeviceClass: string;
  VendorText: TStringList;
begin
  Result := gpuUnknown;

  // Search for VGA devices in /sys/bus/pci/devices/
  if FindFirst('/sys/bus/pci/devices/*', faDirectory, SearchRec) = 0 then
  begin
    try
      repeat
        if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
        begin
          DeviceClassFile := '/sys/bus/pci/devices/' + SearchRec.Name + '/class';
          VendorFile := '/sys/bus/pci/devices/' + SearchRec.Name + '/vendor';

          // Check if this is a VGA device (class 0x03xxxx)
          if FileExists(DeviceClassFile) and FileExists(VendorFile) then
          begin
            VendorText := TStringList.Create;
            try
              VendorText.LoadFromFile(DeviceClassFile);
              if VendorText.Count > 0 then
              begin
                DeviceClass := Trim(VendorText[0]);
                // VGA controller class starts with 0x03
                if (Length(DeviceClass) >= 4) and (Copy(DeviceClass, 1, 4) = '0x03') then
                begin
                  VendorText.Clear;
                  VendorText.LoadFromFile(VendorFile);
                  if VendorText.Count > 0 then
                  begin
                    VendorID := Trim(VendorText[0]);
                    // Check vendor IDs
                    case VendorID of
                      '0x1002': Result := gpuAMD;      // AMD/ATI
                      '0x10de': Result := gpuNVIDIA;   // NVIDIA
                      '0x8086': Result := gpuIntel;    // Intel
                    end;

                    if Result <> gpuUnknown then
                      Break; // Found a GPU, stop searching
                  end;
                end;
              end;
            finally
              VendorText.Free;
            end;
          end;
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;
end;

function DetectGPUVendorFromLspci: TGPUVendor;
var
  Output: string;
  Executable: string;
begin
  Result := gpuUnknown;
  Executable := FindDefaultExecutablePath('lspci');
  
  if RunCommand(Executable, ['-nn'], Output) then
  begin
    // Search for VGA or 3D controller in Output
    if (Pos('VGA', Output) > 0) or (Pos('3D controller', Output) > 0) then
    begin
      // Check for vendor identifiers
      if (Pos('AMD', Output) > 0) or (Pos('ATI', Output) > 0) or (Pos('[1002:', Output) > 0) then
        Result := gpuAMD
      else if (Pos('NVIDIA', Output) > 0) or (Pos('[10de:', Output) > 0) then
        Result := gpuNVIDIA
      else if (Pos('Intel', Output) > 0) or (Pos('[8086:', Output) > 0) then
        Result := gpuIntel;
    end;
  end;
end;

function DetectGPUVendor: TGPUVendor;
begin
  // Use Flatpak-compatible detection if running in sandbox or lspci not available
  if IsRunningInFlatpak or not IsCommandAvailable('lspci') then
    Result := DetectGPUVendorFromSys
  else
    Result := DetectGPUVendorFromLspci;
end;

function GPUVendorToString(Vendor: TGPUVendor): string;
begin
  case Vendor of
    gpuAMD: Result := 'AMD';
    gpuNVIDIA: Result := 'NVIDIA';
    gpuIntel: Result := 'Intel';
    else Result := 'unknown';
  end;
end;

function DetectRDNAArchitectureFromText(const Haystack: string): TRDNAArchitecture;
var
  Text: string;

  function HasAny(const Needles: array of string): Boolean;
  var
    i: Integer;
  begin
    Result := False;
    for i := Low(Needles) to High(Needles) do
      if Pos(Needles[i], Text) > 0 then
        Exit(True);
  end;

begin
  Result := rdnaUnsupported;
  Text := LowerCase(Haystack);

  // RDNA4 names and device IDs
  if HasAny(['navi4', 'navi 4', 'gfx12', 'rx 9', 'radeon 9', '9070', '9060',
             '9080', '9050',
             // Navi 44
             '7590', '7591', '7592', '7593', '7580', '7581', '7582', '7583',
             // Navi 48
             '7500', '7501', '7502', '7503', '7504', '7505', '7506', '751f']) then
    Exit(rdna4);

  // RDNA3 names
  if HasAny(['navi3', 'gfx11', 'rx 7', 'radeon 7', '7900', '7800', '7700',
             '7600', '780m', '890m', '880m', 'phoenix', 'hawk point',
             'strix']) then
    Exit(rdna3);
end;

function DetectRDNAArchitecture: TRDNAArchitecture;
var
  Haystack, Path, VendorFile, DeviceFile, UeventFile: string;
  SR: TSearchRec;
  SL: TStringList;
  Output: string;

begin
  Result := rdnaUnsupported;
  if DetectGPUVendor <> gpuAMD then Exit;

  Haystack := '';

  // Renderer info from glxinfo -B
  if RunCommand('glxinfo', ['-B'], Output) then
    Haystack := LowerCase(Output);

  // GPU model name
  Haystack := Haystack + ' ' + LowerCase(GetSysGPUModel);

  // Sysfs device id and uevent
  if FindFirst('/sys/class/drm/card*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          Path := '/sys/class/drm/' + SR.Name + '/device/';
          if DirectoryExists(Path) then
          begin
            VendorFile := Path + 'vendor';
            DeviceFile := Path + 'device';
            UeventFile := Path + 'uevent';
            SL := TStringList.Create;
            try
              if FileExists(VendorFile) then
              begin
                try
                  SL.LoadFromFile(VendorFile);
                  if SL.Count > 0 then
                    Haystack := Haystack + ' ' + LowerCase(Trim(SL[0]));
                except
                end;
              end;
              if FileExists(DeviceFile) then
              begin
                try
                  SL.LoadFromFile(DeviceFile);
                  if SL.Count > 0 then
                    Haystack := Haystack + ' ' + LowerCase(Trim(SL[0]));
                except
                end;
              end;
              if FileExists(UeventFile) then
              begin
                try
                  SL.LoadFromFile(UeventFile);
                  Haystack := Haystack + ' ' + LowerCase(SL.Text);
                except
                end;
              end;
            finally
              SL.Free;
            end;
          end;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;

  Result := DetectRDNAArchitectureFromText(Haystack);
end;

function RDNAArchitectureToString(Arch: TRDNAArchitecture): string;
begin
  case Arch of
    rdna4: Result := 'RDNA4';
    rdna3: Result := 'RDNA3';
    else Result := 'Unsupported';
  end;
end;

function IsHandheldOrAPUFromSignals(const AGpuText, ACpuText, ADistroText,
  ASteamDeckEnv, ASteamGamepadUiEnv, AGamescopeWaylandEnv, AXdgCurrentDesktopEnv: string): Boolean;
var
  LowGpu, LowCpu, LowDistro, LowDesktop: string;
begin
  LowGpu := LowerCase(AGpuText);
  LowCpu := LowerCase(ACpuText);
  LowDistro := LowerCase(ADistroText);
  LowDesktop := LowerCase(AXdgCurrentDesktopEnv);

  // 1. Session / OS handheld signals (highest priority)
  if (Trim(ASteamDeckEnv) = '1') or
     (Trim(ASteamGamepadUiEnv) = '1') or
     (Trim(AGamescopeWaylandEnv) <> '') or
     (Pos('gamescope', LowDesktop) > 0) or
     (Pos('steamos', LowDistro) > 0) then
  begin
    Result := True;
    Exit;
  end;

  // 2. Explicit integrated APU GPU identifiers
  if (Pos('vangogh', LowGpu) > 0) or
     (Pos('van gogh', LowGpu) > 0) or
     (Pos('custom gpu 0405', LowGpu) > 0) or
     (Pos('custom apu 0405', LowGpu) > 0) or
     (Pos('0405', LowGpu) > 0) or
     (Pos('custom apu 0932', LowGpu) > 0) or
     (Pos('0932', LowGpu) > 0) or
     (Pos('radeon 660m', LowGpu) > 0) or
     (Pos('radeon 680m', LowGpu) > 0) or
     (Pos('radeon 740m', LowGpu) > 0) or
     (Pos('radeon 760m', LowGpu) > 0) or
     (Pos('radeon 780m', LowGpu) > 0) or
     (Pos('radeon 880m', LowGpu) > 0) or
     (Pos('radeon 890m', LowGpu) > 0) or
     (Pos('phoenix', LowGpu) > 0) or
     (Pos('rembrandt', LowGpu) > 0) or
     (Pos('cezanne', LowGpu) > 0) or
     (Pos('renoir', LowGpu) > 0) or
     (Pos('mendocino', LowGpu) > 0) or
     (Pos('strix', LowGpu) > 0) or
     (Pos('hawk point', LowGpu) > 0) or
     (Pos('krackan', LowGpu) > 0) or
     (Pos('aerith', LowGpu) > 0) or
     (Pos('sephiroth', LowGpu) > 0) then
  begin
    Result := True;
    Exit;
  end;

  // 3. Discrete GPU guard before CPU-only heuristics
  if (Pos('rx ', LowGpu) > 0) or
     (Pos('rtx ', LowGpu) > 0) or
     (Pos('gtx ', LowGpu) > 0) or
     (Pos('geforce', LowGpu) > 0) or
     (Pos('radeon pro', LowGpu) > 0) or
     (Pos('radeon w', LowGpu) > 0) or
     (Pos('arc a', LowGpu) > 0) or
     (Pos('arc b', LowGpu) > 0) or
     (Pos('quadro', LowGpu) > 0) or
     (Pos('titan', LowGpu) > 0) or
     (Pos('navi 2', LowGpu) > 0) or
     (Pos('navi 3', LowGpu) > 0) or
     (Pos('navi 4', LowGpu) > 0) then
  begin
    Result := False;
    Exit;
  end;

  // 4. Handheld APU CPU identifiers (only when no discrete GPU is present)
  if (Pos('custom apu 0405', LowCpu) > 0) or
     (Pos('custom apu 0932', LowCpu) > 0) or
     (Pos('aerith', LowCpu) > 0) or
     (Pos('sephiroth', LowCpu) > 0) or
     (Pos('ryzen z1', LowCpu) > 0) or
     (Pos('ryzen z2', LowCpu) > 0) or
     (Pos('z1 extreme', LowCpu) > 0) or
     (Pos('z2 extreme', LowCpu) > 0) or
     (Pos('ryzen ai z2', LowCpu) > 0) then
  begin
    Result := True;
    Exit;
  end;

  Result := False;
end;

function IsHandheldOrAPU: Boolean;
begin
  Result := IsHandheldOrAPUFromSignals(
    GetSysGPUModel,
    GetSysCPUModel,
    GetSysLinuxDistribution,
    GetEnvironmentVariable('SteamDeck'),
    GetEnvironmentVariable('SteamGamepadUI'),
    GetEnvironmentVariable('GAMESCOPE_WAYLAND_DISPLAY'),
    GetEnvironmentVariable('XDG_CURRENT_DESKTOP')
  );
end;

function IsNvidiaDriverLoaded: Boolean;
var
  SL: TStringList;
begin
  Result := False;
  // Direct file read from /proc/modules is faster and works in sandboxes
  if FileExists('/proc/modules') then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile('/proc/modules');
      Result := Pos('nvidia', SL.Text) > 0;
    finally
      SL.Free;
    end;
  end;
end;

function GetNetworkInterfacesFromSys: TStringList;
var
  SearchRec: TSearchRec;
  InterfaceName: string;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;

  // Read directly from /sys/class/net/
  if FindFirst('/sys/class/net/*', faAnyFile, SearchRec) = 0 then
  begin
    try
      repeat
        InterfaceName := SearchRec.Name;
        // Filter out . and .. and loopback
        if (InterfaceName <> '.') and (InterfaceName <> '..') and (InterfaceName <> 'lo') then
        begin
          // Add common network interface types
          if (Pos('eth', InterfaceName) = 1) or
             (Pos('enp', InterfaceName) = 1) or
             (Pos('wlan', InterfaceName) = 1) or
             (Pos('wlp', InterfaceName) = 1) or
             (Pos('wlo', InterfaceName) = 1) then
          begin
            Result.Add(InterfaceName);
          end;
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;
end;

function GetNetworkInterfacesFromCommand: TStringList;
var
  OutputStr: string;
  Output: TStringList;
  i: Integer;
  Line, InterfaceName: string;
  Executable: string;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;

  Executable := FindDefaultExecutablePath('ip');
  
  if RunCommand(Executable, ['link'], OutputStr) then
  begin
    Output := TStringList.Create;
    try
      Output.Text := OutputStr;
      
      // Parse ip link output
      for i := 0 to Output.Count - 1 do
      begin
        Line := Output[i];
        // Lines with interface names start with a number
        if (Length(Line) > 0) and (Line[1] in ['0'..'9']) then
        begin
          // Extract interface name (format: "2: enp0s3: <BROADCAST,...")
          Delete(Line, 1, Pos(':', Line));  // Remove number and first colon
          Line := Trim(Line);
          InterfaceName := Copy(Line, 1, Pos(':', Line) - 1);

          // Filter relevant interfaces
          if (InterfaceName <> 'lo') and
             ((Pos('eth', InterfaceName) = 1) or
              (Pos('enp', InterfaceName) = 1) or
              (Pos('wlan', InterfaceName) = 1) or
              (Pos('wlp', InterfaceName) = 1) or
              (Pos('wlo', InterfaceName) = 1)) then
          begin
            Result.Add(InterfaceName);
          end;
        end;
      end;
    finally
      Output.Free;
    end;
  end;
end;

function GetNetworkInterfaces: TStringList;
begin
  // Use Flatpak-compatible detection if running in sandbox or ip command not available
  if IsRunningInFlatpak or not IsCommandAvailable('ip') then
    Result := GetNetworkInterfacesFromSys
  else
    Result := GetNetworkInterfacesFromCommand;
end;

function GetStandardFontDirectories: TStringList;
var
  Dir: String;
  i: Integer;
begin
  Result := TStringList.Create;
  Result.Duplicates := dupIgnore;
  Result.Sorted := True;

  // Standard Linux font directories
  Result.Add('/usr/share/fonts');
  Result.Add('/usr/local/share/fonts');
  Result.Add(GetUserDir + '.local/share/fonts');
  Result.Add(GetUserDir + '.fonts');

  // NixOS-specific directories
  Result.Add('/run/current-system/sw/share/fonts');
  Result.Add(GetEnvironmentVariable('HOME') + '/.nix-profile/share/fonts');

  // Flatpak font directories
  Result.Add('/var/lib/flatpak/exports/share/fonts');
  Result.Add(GetUserDir + '.local/share/flatpak/exports/share/fonts');

  // Remove directories that don't exist
  i := Result.Count - 1;
  while i >= 0 do
  begin
    if not DirectoryExists(Result[i]) then
      Result.Delete(i);
    Dec(i);
  end;
end;

function DetectSessionType: TSessionType;
var
  SessionTypeStr: string;
begin
  SessionTypeStr := LowerCase(GetEnvironmentVariable('XDG_SESSION_TYPE'));

  if SessionTypeStr = 'wayland' then
    Result := sessionWayland
  else if SessionTypeStr = 'x11' then
    Result := sessionX11
  else
    Result := sessionUnknown;
end;

function SessionTypeToString(Session: TSessionType): string;
begin
  case Session of
    sessionX11: Result := 'x11';
    sessionWayland: Result := 'wayland';
    else Result := 'unknown';
  end;
end;

function FindDefaultExecutablePath(const ExecutableName: string): string;
var
  Output: string;
begin
  Result := ExecutableName; // Default fallback

  if RunCommand('which', [ExecutableName], Output) then
  begin
    if Output <> '' then
      Result := Output;
  end
  else if ExecutableName = '7z' then
  begin
    if RunCommand('which', ['7zz'], Output) then
    begin
      if Output <> '' then
        Result := Output;
    end;
  end;
end;

function GetSysLinuxDistribution: string;
var
  SL: TStringList;
  Line: string;
begin
  Result := 'Unknown Linux';
  if FileExists('/etc/os-release') then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile('/etc/os-release');
      for Line in SL do
      begin
        if Pos('PRETTY_NAME=', Line) = 1 then
        begin
          Result := StringReplace(Line, 'PRETTY_NAME=', '', []);
          Result := StringReplace(Result, '"', '', [rfReplaceAll]);
          Break;
        end;
      end;
    finally
      SL.Free;
    end;
  end;
end;

function GetSysCPUModel: string;
var
  SL: TStringList;
  Line: string;
begin
  Result := 'Unknown CPU';
  if FileExists('/proc/cpuinfo') then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile('/proc/cpuinfo');
      for Line in SL do
      begin
        if Pos('model name', Line) = 1 then
        begin
          Result := Trim(Copy(Line, Pos(':', Line) + 1, Length(Line)));
          Break;
        end;
      end;
    finally
      SL.Free;
    end;
  end;
end;

function GetGPUModelFromSysfs: string;
var
  SR: TSearchRec;
  Path, VendorFile, DeviceFile, BootVgaFile: string;
  VendorId, DeviceId: string;
  SL: TStringList;
  FoundCard: string;
begin
  Result := 'Unknown GPU';
  FoundCard := '';
  SL := TStringList.Create;
  try
    if FindFirst('/sys/class/drm/card*', faAnyFile, SR) = 0 then
    begin
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          Path := '/sys/class/drm/' + SR.Name + '/device/';
          if DirectoryExists(Path) then
          begin
            BootVgaFile := Path + 'boot_vga';
            if FileExists(BootVgaFile) then
            begin
              try
                SL.LoadFromFile(BootVgaFile);
                if (SL.Count > 0) and (Trim(SL[0]) = '1') then
                begin
                  FoundCard := Path;
                  Break;
                end;
              except
              end;
            end;
            if FoundCard = '' then
              FoundCard := Path;
          end;
        end;
      until FindNext(SR) <> 0;
      FindClose(SR);
    end;

    if FoundCard <> '' then
    begin
      VendorFile := FoundCard + 'vendor';
      DeviceFile := FoundCard + 'device';
      VendorId := '';
      DeviceId := '';
      if FileExists(VendorFile) then
      begin
        try
          SL.LoadFromFile(VendorFile);
          if SL.Count > 0 then VendorId := LowerCase(Trim(SL[0]));
        except
        end;
      end;
      if FileExists(DeviceFile) then
      begin
        try
          SL.LoadFromFile(DeviceFile);
          if SL.Count > 0 then DeviceId := LowerCase(Trim(SL[0]));
        except
        end;
      end;

      if VendorId <> '' then
      begin
        if (Pos('1002', VendorId) > 0) or (Pos('0x1002', VendorId) > 0) then
          Result := 'AMD GPU'
        else if (Pos('10de', VendorId) > 0) or (Pos('0x10de', VendorId) > 0) then
          Result := 'NVIDIA GPU'
        else if (Pos('8086', VendorId) > 0) or (Pos('0x8086', VendorId) > 0) then
          Result := 'Intel GPU'
        else
          Result := 'Generic GPU (' + VendorId + ':' + DeviceId + ')';
      end;
    end;
  finally
    SL.Free;
  end;
end;

function GetGPUDriverFromSysfs: string;
var
  SR: TSearchRec;
  Path, UeventFile, BootVgaFile, Line: string;
  SL: TStringList;
  FoundCard: string;
begin
  Result := 'Unknown Driver';
  FoundCard := '';
  SL := TStringList.Create;
  try
    if FindFirst('/sys/class/drm/card*', faAnyFile, SR) = 0 then
    begin
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          Path := '/sys/class/drm/' + SR.Name + '/device/';
          if DirectoryExists(Path) then
          begin
            BootVgaFile := Path + 'boot_vga';
            if FileExists(BootVgaFile) then
            begin
              try
                SL.LoadFromFile(BootVgaFile);
                if (SL.Count > 0) and (Trim(SL[0]) = '1') then
                begin
                  FoundCard := Path;
                  Break;
                end;
              except
              end;
            end;
            if FoundCard = '' then
              FoundCard := Path;
          end;
        end;
      until FindNext(SR) <> 0;
      FindClose(SR);
    end;

    if FoundCard <> '' then
    begin
      UeventFile := FoundCard + 'uevent';
      if FileExists(UeventFile) then
      begin
        try
          SL.LoadFromFile(UeventFile);
          for Line in SL do
          begin
            if Pos('DRIVER=', Line) = 1 then
            begin
              Result := Trim(Copy(Line, 8, Length(Line)));
              Break;
            end;
          end;
        except
        end;
      end;
    end;
  finally
    SL.Free;
  end;
end;

function GetSysGPUModel: string;
var
  Output, Line, CleanName: string;
  SL: TStringList;
begin
  Result := 'Unknown GPU';
  if RunCommand('glxinfo', ['-B'], Output) then
  begin
    SL := TStringList.Create;
    try
      SL.Text := Output;
      for Line in SL do
      begin
        if Pos('OpenGL renderer string:', Trim(Line)) = 1 then
        begin
          CleanName := Trim(Copy(Trim(Line), 24, Length(Line)));
          if Pos('(', CleanName) > 0 then
            CleanName := Trim(Copy(CleanName, 1, Pos('(', CleanName) - 1));
          Result := CleanName;
          Break;
        end;
      end;
    finally
      SL.Free;
    end;
  end;
  if Result = 'Unknown GPU' then
    Result := GetGPUModelFromSysfs;
end;

function GetSysGPUDriver: string;
var
  Output, Line, CleanStr: string;
  SL: TStringList;
begin
  Result := 'Unknown Driver';
  if RunCommand('glxinfo', ['-B'], Output) then
  begin
    SL := TStringList.Create;
    try
      SL.Text := Output;
      for Line in SL do
      begin
        if Pos('OpenGL core profile version string:', Trim(Line)) = 1 then
        begin
          CleanStr := Trim(Copy(Trim(Line), Length('OpenGL core profile version string:') + 1, Length(Line)));
          if Pos('Mesa', CleanStr) > 0 then
            Result := Trim(Copy(CleanStr, Pos('Mesa', CleanStr), Length(CleanStr)))
          else if Pos('NVIDIA', CleanStr) > 0 then
            Result := Trim(Copy(CleanStr, Pos('NVIDIA', CleanStr), Length(CleanStr)))
          else
            Result := CleanStr;
          Break;
        end;
      end;
    finally
      SL.Free;
    end;
  end;
  if Result = 'Unknown Driver' then
    Result := GetGPUDriverFromSysfs;
end;


procedure CleanProcessEnvironment(AProcess: TProcess);
var
  i: Integer;
  EnvVar: string;
begin
  i := 1;
  while GetEnvironmentString(i) <> '' do begin
    EnvVar := GetEnvironmentString(i);
    if (Pos('LD_PRELOAD=', EnvVar) <> 1) and
       (Pos('MANGOHUD=', EnvVar) <> 1) and
       (Pos('MANGOHUD_CONFIGFILE=', EnvVar) <> 1) and
       (Pos('ENABLE_VKBASALT=', EnvVar) <> 1) and
       (Pos('VKBASALT_CONFIG_FILE=', EnvVar) <> 1) and
       (Pos('ENABLE_VKSUMI=', EnvVar) <> 1) and
       (Pos('VKSUMI_CONFIG_FILE=', EnvVar) <> 1) then begin
      AProcess.Environment.Add(EnvVar);
    end;
    Inc(i);
  end;
end;

function GetSHA256Hash(const AInput: string): string;
var
  AProcess: TProcess;
  Buffer: array[0..255] of Char;
  BytesRead: LongInt;
  OutputStr: string;
  LoopCount: Integer;
begin
  Result := '';
  AProcess := TProcess.Create(nil);
  try
    CleanProcessEnvironment(AProcess);
    AProcess.Executable := 'sha256sum';
    AProcess.Options := [poUsePipes, poNoConsole];
    try
      AProcess.Execute;
      if Length(AInput) > 0 then
        AProcess.Input.Write(AInput[1], Length(AInput));
      AProcess.CloseInput;
      
      OutputStr := '';
      LoopCount := 0;
      while AProcess.Running or (AProcess.Output.NumBytesAvailable > 0) do begin
        Inc(LoopCount);
        if LoopCount > 200 then begin // 1 second timeout
          try
            AProcess.Terminate(1);
          except
          end;
          Break;
        end;
        if AProcess.Output.NumBytesAvailable > 0 then begin
          BytesRead := AProcess.Output.Read(Buffer[0], SizeOf(Buffer) - 1);
          if BytesRead > 0 then begin
            Buffer[BytesRead] := #0;
            OutputStr := OutputStr + StrPas(Buffer);
          end;
        end;
        Sleep(5);
      end;
      
      OutputStr := Trim(OutputStr);
      if Length(OutputStr) >= 64 then
        Result := Copy(OutputStr, 1, 64);
    except
      // ignore
    end;
  finally
    AProcess.Free;
  end;
end;

function GetNvidiaUUID: string;
var
  AProcess: TProcess;
  Buffer: array[0..255] of Char;
  BytesRead: LongInt;
  OutputStr: string;
  LoopCount: Integer;
begin
  Result := '';
  AProcess := TProcess.Create(nil);
  try
    CleanProcessEnvironment(AProcess);
    AProcess.Executable := 'nvidia-smi';
    AProcess.Parameters.Add('--query-gpu=uuid');
    AProcess.Parameters.Add('--format=csv,noheader');
    AProcess.Options := [poUsePipes, poNoConsole];
    try
      AProcess.Execute;
      AProcess.CloseInput;
      OutputStr := '';
      LoopCount := 0;
      while AProcess.Running or (AProcess.Output.NumBytesAvailable > 0) do begin
        Inc(LoopCount);
        if LoopCount > 200 then begin // 1 second timeout
          try
            AProcess.Terminate(1);
          except
          end;
          Break;
        end;
        if AProcess.Output.NumBytesAvailable > 0 then begin
          BytesRead := AProcess.Output.Read(Buffer[0], SizeOf(Buffer) - 1);
          if BytesRead > 0 then begin
            Buffer[BytesRead] := #0;
            OutputStr := OutputStr + StrPas(Buffer);
          end;
        end;
        Sleep(5);
      end;
      Result := Trim(OutputStr);
    except
      // ignore
    end;
  finally
    AProcess.Free;
  end;
end;

function GetAmdUniqueID: string;
var
  SL: TStringList;
  FilePath: string;
  i: Integer;
begin
  Result := '';
  for i := 0 to 8 do begin
    FilePath := '/sys/class/drm/card' + IntToStr(i) + '/device/unique_id';
    if FileExists(FilePath) then begin
      SL := TStringList.Create;
      try
        try
          SL.LoadFromFile(FilePath);
          if SL.Count > 0 then
            Result := Trim(SL[0]);
        except
          // ignore
        end;
      finally
        SL.Free;
      end;
      if Result <> '' then Exit;
    end;
  end;
end;

function GetPersistentUUID: string;
var
  ConfigDir, FilePath: string;
  SL: TStringList;
  Guid: TGUID;
  GuidStr: string;
begin
  Result := '';
  ConfigDir := GetAppConfigDir(False);
  FilePath := IncludeTrailingPathDelimiter(ConfigDir) + 'client-id';
  
  // Try reading existing file
  if FileExists(FilePath) then begin
    SL := TStringList.Create;
    try
      try
        SL.LoadFromFile(FilePath);
        if SL.Count > 0 then
          Result := Trim(SL[0]);
      except
        // ignore
      end;
    finally
      SL.Free;
    end;
  end;
  
  // If empty or not found, generate new one
  if Result = '' then begin
    if CreateGUID(Guid) = 0 then begin
      GuidStr := GUIDToString(Guid);
      // Strip out '{' and '}'
      if (Length(GuidStr) >= 2) and (GuidStr[1] = '{') and (GuidStr[Length(GuidStr)] = '}') then
        GuidStr := Copy(GuidStr, 2, Length(GuidStr) - 2);
      Result := LowerCase(GuidStr);
      
      // Save to file
      try
        ForceDirectories(ConfigDir);
        SL := TStringList.Create;
        try
          SL.Add(Result);
          SL.SaveToFile(FilePath);
        finally
          SL.Free;
        end;
      except
        // ignore
      end;
    end;
  end;
end;

function GetGPUHardwareSignature: string;
begin
  // Try NVIDIA
  Result := GetNvidiaUUID;
  if Result <> '' then Exit;
  
  // Try AMD
  Result := GetAmdUniqueID;
  if Result <> '' then Exit;
  
  // Fallback to persistent UUID
  Result := GetPersistentUUID;
end;

function GetGoverlayClientID: string;
begin
  Result := GetSHA256Hash(GetGPUHardwareSignature);
end;

function GetUserNickname: string;
var
  Ini: TIniFile;
  ConfigPath: string;
begin
  Result := '';
  try
    ConfigPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'goverlay.conf';
    if FileExists(ConfigPath) then
    begin
      Ini := TIniFile.Create(ConfigPath);
      try
        Result := Ini.ReadString('User', 'Nickname', '');
      finally
        Ini.Free;
      end;
    end;
  except
  end;
end;

procedure SaveUserNickname(const ANickname: string);
var
  Ini: TIniFile;
  ConfigPath, ConfigDir: string;
begin
  try
    ConfigPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'goverlay.conf';
    ConfigDir := ExtractFilePath(ConfigPath);
    if not DirectoryExists(ConfigDir) then
      ForceDirectories(ConfigDir);
    Ini := TIniFile.Create(ConfigPath);
    try
      Ini.WriteString('User', 'Nickname', Trim(ANickname));
    finally
      Ini.Free;
    end;
  except
  end;
end;

function GetPasCubeNicknameParam: string;
var
  Nick: string;
begin
  Nick := GetUserNickname;
  if Nick = '' then Nick := 'Anonymous';
  Result := ' --nickname "' + Nick + '"';
end;

procedure CheckPromptUserNickname;
var
  Ini: TIniFile;
  ConfigPath, ConfigDir, Nick: string;
  Prompted: Boolean;
begin
  try
    ConfigPath := IncludeTrailingPathDelimiter(TConfigManager.GetGoverlayFolder) + 'goverlay.conf';
    Prompted := False;
    if FileExists(ConfigPath) then
    begin
      Ini := TIniFile.Create(ConfigPath);
      try
        Prompted := Ini.ReadBool('User', 'NicknamePrompted', False);
      finally
        Ini.Free;
      end;
    end;

    if not Prompted then
    begin
      Nick := InputBox('Leaderboard Nickname (Optional)',
        'Enter an optional display nickname for benchmark uploads.' + LineEnding +
        'Leaving this field blank keeps your submissions anonymous.',
        GetUserNickname);
      SaveUserNickname(Nick);

      ConfigDir := ExtractFilePath(ConfigPath);
      if not DirectoryExists(ConfigDir) then
        ForceDirectories(ConfigDir);
      Ini := TIniFile.Create(ConfigPath);
      try
        Ini.WriteBool('User', 'NicknamePrompted', True);
      finally
        Ini.Free;
      end;
    end;
  except
  end;
end;


function IsLibraryAvailable(const LibName: string): Boolean;
// Standard lib directories to scan when ldconfig is unavailable or incomplete.
// Covers: Arch/Manjaro/CachyOS, Ubuntu/Debian (x86_64 + i386 + arm64),
//         Fedora/RHEL/CentOS, OpenSUSE, NixOS (system + default profile).
const
  LibDirs: array[0..14] of string = (
    '/usr/lib',
    '/usr/lib64',
    '/usr/lib/x86_64-linux-gnu',
    '/usr/lib/i386-linux-gnu',
    '/usr/lib/aarch64-linux-gnu',
    '/usr/local/lib',
    '/usr/local/lib64',
    '/lib',
    '/lib64',
    '/lib/x86_64-linux-gnu',
    '/lib/aarch64-linux-gnu',
    '/run/current-system/sw/lib',          // NixOS system profile
    '/nix/var/nix/profiles/default/lib',   // NixOS default profile
    '/run/host/usr/lib',                   // Flatpak host overlay
    '/run/host/usr/lib64'                  // Flatpak host overlay (64-bit)
  );
var
  LdOutput: string;
  Dir, Pattern: string;
  SR: TSearchRec;
  // Some distros use mixed-case filenames (e.g. Arch: libQt6Pas.so).
  // Build a lowercase variant for case-insensitive fallback scanning.
  LibNameLower: string;
begin
  LibNameLower := LowerCase(LibName);

  // Primary: query the runtime linker cache with case-insensitive grep.
  // Works on Ubuntu, Debian, Fedora, OpenSUSE, Arch and most others.
  if RunCommand('sh', ['-c', 'ldconfig -p 2>/dev/null | grep -qi ' + LibNameLower], LdOutput) then
  begin
    Result := True;
    Exit;
  end;

  // Fallback: scan known library directories.
  // Linux filesystems are case-sensitive, so try both the name as given
  // and a title-case variant that covers Arch's libQt6Pas.so convention.
  Result := False;
  for Dir in LibDirs do
  begin
    for Pattern in [LibName, LibNameLower] do
    begin
      if FindFirst(Dir + '/' + Pattern + '*.so*', faAnyFile, SR) = 0 then
      begin
        Result := True;
        FindClose(SR);
        Exit;
      end;
      FindClose(SR);
    end;
    FindClose(SR);
  end;
end;

function IsNerdFontInstalled: Boolean;
var
  Output: string;
begin
  // fc-list returns 0 even if grep finds nothing, so we use RunCommand with grep -qi
  // grep -qi will exit with 0 if it finds a match, so RunCommand returns True
  Result := RunCommand('sh', ['-c', 'fc-list | grep -qi "Nerd Font\|Symbols Nerd Font\|NerdFont"'], Output);
end;

function GetGOverlayPackageType: string;
begin
  if IsRunningInFlatpak then
    Result := GOVERLAY_PKG_FLATPAK
  else if GetEnvironmentVariable('APPIMAGE') <> '' then
    Result := GOVERLAY_PKG_APPIMAGE
  else
    Result := GOVERLAY_PKG_NATIVE;
end;

function GetGOverlayInstallationType: string;
var
  PkgType: string;
begin
  PkgType := GetGOverlayPackageType;
  if PkgType = GOVERLAY_PKG_FLATPAK then
    Result := 'Flatpak'
  else if PkgType = GOVERLAY_PKG_APPIMAGE then
    Result := 'Appimage'
  else
    Result := 'Native package';
end;

function GetGOverlayPackageEnv: string;
begin
  Result := 'GOVERLAY_PACKAGE_TYPE="' + GetGOverlayPackageType + '" ';
end;

function IsPasCubeAvailable: Boolean;
var
  LocalPath: string;
  AppDir: string;
  Paths: array[0..4] of string;
  i: Integer;
begin
  AppDir := GetEnvironmentVariable('APPDIR');
  if AppDir <> '' then begin
    AppDir := IncludeTrailingPathDelimiter(AppDir);
    Paths[0] := AppDir + 'usr/lib/pascube';
    Paths[1] := AppDir + 'lib/pascube';
    Paths[2] := AppDir + 'bin/pascube';
    Paths[3] := AppDir + 'usr/bin/pascube';
    Paths[4] := AppDir + 'usr/libexec/pascube';
    for i := 0 to 4 do begin
      if FileExists(Paths[i]) then begin
        Result := True;
        Exit;
      end;
    end;
  end;

  LocalPath := ExtractFilePath(ParamStr(0)) + 'pascube';
  if FileExists(LocalPath) then
    Result := True
  else
    Result := IsCommandAvailable('pascube');
end;

function GetPasCubeCommand: string;
var
  LocalPath: string;
  AppDir: string;
  Paths: array[0..4] of string;
  i: Integer;
begin
  AppDir := GetEnvironmentVariable('APPDIR');
  if AppDir <> '' then begin
    AppDir := IncludeTrailingPathDelimiter(AppDir);
    Paths[0] := AppDir + 'usr/lib/pascube';
    Paths[1] := AppDir + 'lib/pascube';
    Paths[2] := AppDir + 'bin/pascube';
    Paths[3] := AppDir + 'usr/bin/pascube';
    Paths[4] := AppDir + 'usr/libexec/pascube';
    for i := 0 to 4 do begin
      if FileExists(Paths[i]) then begin
        Result := Paths[i];
        Exit;
      end;
    end;
  end;

  LocalPath := ExtractFilePath(ParamStr(0)) + 'pascube';
  if FileExists(LocalPath) then
    Result := LocalPath
  else
    Result := 'pascube';
end;

end.
