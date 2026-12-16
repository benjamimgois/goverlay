unit goverlay_system;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, FileUtil, LCLIntf, Graphics, Buttons, Dialogs,
  fpjson, jsonparser, StrUtils, constants, systemdetector, apputils, configmanager;

var
  GLatestVersion: string = '';          // Latest available Goverlay version from GitHub

function CompareVersions(const Version1, Version2: string): Integer;
function GetLatestGoverlayVersion: string;
function GetReleaseNotes(const AVersion: string): string;
procedure CheckGoverlayUpdate(const CurrentVersion, Channel: string; UpdateButton: TBitBtn);
function IsNvidiaModuleLoaded: Boolean;
function LibraryExists(const LibName: string): Boolean;
function IsKernelModuleAvailable(const ModuleName: string): Boolean;
function IsMangoHudNextAvailable: Boolean;
function CheckDependencies(out Missing: TStringList): Boolean;
function GetKernelVersion: string;
procedure SaveDistroInfo;

implementation

uses
  Math;

// Function to compare version strings (e.g., "1.5.3" vs "1.6.0")
function CompareVersions(const Version1, Version2: string): Integer;
var
  V1Parts, V2Parts: TStringArray;
  i, Num1, Num2, MaxLen: Integer;
begin
  // Split versions by dot
  V1Parts := SplitString(Version1, '.');
  V2Parts := SplitString(Version2, '.');

  // Get the maximum length
  MaxLen := Max(Length(V1Parts), Length(V2Parts));

  // Compare each part
  for i := 0 to MaxLen - 1 do
  begin
    // Get numeric value (0 if part doesn't exist)
    if i < Length(V1Parts) then
      Num1 := StrToIntDef(V1Parts[i], 0)
    else
      Num1 := 0;

    if i < Length(V2Parts) then
      Num2 := StrToIntDef(V2Parts[i], 0)
    else
      Num2 := 0;

    // Compare this part
    if Num1 < Num2 then
      Exit(-1)  // Version1 is older
    else if Num1 > Num2 then
      Exit(1);  // Version1 is newer
  end;

  Result := 0;  // Versions are equal
end;

function GetLatestGoverlayVersion: string;
var
  Process: TProcess;
  OutputList: TStringList;
  Response: string;
  JSONData: TJSONData;
  JSONArray: TJSONArray;
  JSONObject: TJSONObject;
  TagName: string;
  i: Integer;
  MaxVersion: string;
  ComparisonResult: Integer;
begin
  Result := '';
  MaxVersion := '';
  Process := TProcess.Create(nil);
  OutputList := TStringList.Create;
  try
    try
      // Fetch only the last 4 tags to avoid GitHub API rate limits
      // Tags are returned in reverse chronological order (most recent first)
      Process.Executable := 'curl';
      Process.Parameters.Add('-s');  // Silent mode
      Process.Parameters.Add('-L');  // Follow redirects
      Process.Parameters.Add('-H');
      Process.Parameters.Add('Accept: application/vnd.github.v3+json');
      Process.Parameters.Add('-H');
      Process.Parameters.Add('User-Agent: Mozilla/5.0');
      // Fetch only 3 tags to minimize API usage
      Process.Parameters.Add(URL_GOVERLAY_API_TAGS);
      Process.Options := [poWaitOnExit, poUsePipes];
      Process.Execute;

      // Read response from curl
      OutputList.LoadFromStream(Process.Output);
      Response := OutputList.Text;

      if (Process.ExitStatus = 0) and (Response <> '') then
      begin
        JSONData := GetJSON(Response);
        try
          if Assigned(JSONData) and (JSONData is TJSONArray) then
          begin
            JSONArray := TJSONArray(JSONData);

            // Iterate through all returned tags (up to 3)
            for i := 0 to JSONArray.Count - 1 do
            begin
              JSONObject := JSONArray.Objects[i];
              if Assigned(JSONObject) then
              begin
                TagName := JSONObject.Get('name', '');
                // Remove 'v' prefix if present (e.g., "v1.5.3" -> "1.5.3")
                if (TagName <> '') and (TagName[1] = 'v') then
                  Delete(TagName, 1, 1);

                // If this is the first valid tag, use it as initial max
                if MaxVersion = '' then
                begin
                  MaxVersion := TagName;
                end
                else
                begin
                  // Compare with current maximum version
                  ComparisonResult := CompareVersions(TagName, MaxVersion);
                  // If current tag is greater than max, update max
                  if ComparisonResult > 0 then
                    MaxVersion := TagName;
                end;
              end;
            end;

            Result := MaxVersion;
          end;
        finally
          JSONData.Free;
        end;
      end;
    except
      on E: Exception do
        Result := ''; // Keep silent behavior on error
    end;
  finally
    OutputList.Free;
    Process.Free;
  end;
end;

function GetReleaseNotes(const AVersion: string): string;
var
  Params: array of string;
  Response, TagName, BodyText, CleanVer: string;
  JSONData: TJSONData;
  JSONArray: TJSONArray;
  JSONObject: TJSONObject;
  i: Integer;
begin
  Result := '';
  CleanVer := AVersion;
  if (CleanVer <> '') and (CleanVer[1] = 'v') then
    Delete(CleanVer, 1, 1);

  Params := [
    '-s', '-L',
    '-H', 'Accept: application/vnd.github.v3+json',
    '-H', 'User-Agent: Mozilla/5.0',
    URL_GOVERLAY_API_RELEASES
  ];

  try
    if Process.RunCommand('curl', Params, Response) and (Response <> '') then
    begin
      JSONData := GetJSON(Response);
      try
        if Assigned(JSONData) and (JSONData is TJSONArray) then
        begin
          JSONArray := TJSONArray(JSONData);
          // First pass: try to find an exact match for the given version
          // that is NOT a prerelease (i.e. an official stable release).
          for i := 0 to JSONArray.Count - 1 do
          begin
            JSONObject := JSONArray.Objects[i];
            if Assigned(JSONObject) then
            begin
              TagName := JSONObject.Get('tag_name', '');
              if (TagName <> '') and (TagName[1] = 'v') then
                Delete(TagName, 1, 1);

              if (TagName = CleanVer) and not JSONObject.Get('prerelease', False) then
              begin
                BodyText := JSONObject.Get('body_html', '');
                if BodyText = '' then
                  BodyText := JSONObject.Get('body', '');
                if BodyText <> '' then
                begin
                  Result := BodyText;
                  Break;
                end;
              end;
            end;
          end;

          // Second pass: if no match found (e.g. current build is a nightly
          // with no matching official release), pick the body of the first
          // non-prerelease release — i.e. the latest official stable release.
          if Result = '' then
          begin
            for i := 0 to JSONArray.Count - 1 do
            begin
              JSONObject := JSONArray.Objects[i];
              if Assigned(JSONObject) and not JSONObject.Get('prerelease', False) then
              begin
                BodyText := JSONObject.Get('body_html', '');
                if BodyText = '' then
                  BodyText := JSONObject.Get('body', '');
                if BodyText <> '' then
                begin
                  Result := BodyText;
                  Break;
                end;
              end;
            end;
          end;
        end;
      finally
        JSONData.Free;
      end;
    end;
  except
    on E: Exception do
      Result := '';
  end;

  if Trim(Result) = '' then
  begin
    Result := '• Performance and stability improvements.' + LineEnding +
              '• User interface enhancements and updates.' + LineEnding + LineEnding +
              'For complete release notes, visit:' + LineEnding +
              'https://github.com/benjamimgois/goverlay/releases';
  end;
end;

// procedure to Check for goverlay update
procedure CheckGoverlayUpdate(const CurrentVersion, Channel: string; UpdateButton: TBitBtn);
var
  LatestVersion: string;
  ComparisonResult: Integer;
begin
  // MODIFICATION 1: Never show button if channel is "git" (development mode)
  if LowerCase(Channel) = 'git' then
  begin
    if Assigned(UpdateButton) then
      UpdateButton.Visible := False;
    Exit;
  end;

  // Get latest version from GitHub
  LatestVersion := GetLatestGoverlayVersion;
  GLatestVersion := LatestVersion;

  // If we got a valid version from GitHub
  if LatestVersion <> '' then
  begin
    // Compare versions numerically
    ComparisonResult := CompareVersions(CurrentVersion, LatestVersion);

    // MODIFICATION 2: Only show button if LatestVersion is GREATER than CurrentVersion
    if ComparisonResult < 0 then
    begin
      if Assigned(UpdateButton) then
      begin
        UpdateButton.Caption := 'New Version ' + LatestVersion + ' available';
        UpdateButton.BorderSpacing.Bottom := 60;
        UpdateButton.Visible := True;
      end;
    end
    else
    begin
      // If current version is equal or greater, hide the button
      if Assigned(UpdateButton) then
        UpdateButton.Visible := False;
    end;
  end
  else
  begin
    // If failed to get version from GitHub, hide the button
    if Assigned(UpdateButton) then
      UpdateButton.Visible := False;
  end;
end;

function IsNvidiaModuleLoaded: Boolean;
var
  LsmodPath, Output: string;
begin
  Result := False;
  LsmodPath := FindDefaultExecutablePath('lsmod');
  if LsmodPath = '' then Exit;

  // poWaitOnExit + poUsePipes waits for lsmod before reading its output, so
  // lsmod blocks forever once its output exceeds the pipe buffer (as small
  // as one 4 KiB page when the user's pipe-user-pages-soft limit is reached).
  // RunCommand drains the pipe while waiting, like IsKernelModuleAvailable.
  Output := '';
  try
    if RunCommand(LsmodPath, [], Output) then
      Result := Pos('nvidia', LowerCase(Output)) > 0;
  except
    Result := False; // If error, assume not loaded
  end;
end;

function LibraryExists(const LibName: string): Boolean;
const
  SearchPaths: array[0..2] of string = (
    '/usr/lib/',
    '/usr/lib64/',
    '/usr/local/lib/'
  );
var
  Path: string;
begin
  Result := False;
  for Path in SearchPaths do
    if FileExists(Path + LibName) then
      Exit(True);
end;

// Function to check for kernel modules
function IsKernelModuleAvailable(const ModuleName: string): Boolean;
var
  LsmodPath, Output: string;
begin
  Result := False;
  LsmodPath := FindDefaultExecutablePath('lsmod');
  if LsmodPath = '' then Exit;

  // Reading AProcess.Output straight after Execute only returns whatever has
  // already reached the pipe - one 4 KiB page here - so every module past that
  // point looks unloaded. RunCommand keeps draining until lsmod exits, without
  // the 64 KiB deadlock that poWaitOnExit on its own would risk.
  Output := '';
  if RunCommand(LsmodPath, [], Output) then
    Result := Output.Contains(ModuleName);
end;

// Function to check for dependencies
function IsMangoHudNextAvailable: Boolean;
var
  XdgDataHome: string;
begin
  if IsRunningInFlatpak then
  begin
    Result :=
      FileExists('/usr/lib/extensions/vulkan/MangoHud/lib/x86_64-linux-gnu/libMangoHud-next.so') or
      FileExists('/usr/lib/extensions/vulkan/MangoHud/lib/aarch64-linux-gnu/libMangoHud-next.so') or
      FileExists('/app/lib/extensions/vulkan/MangoHud/lib/x86_64-linux-gnu/libMangoHud-next.so') or
      FileExists('/app/lib/extensions/vulkan/MangoHud/lib/aarch64-linux-gnu/libMangoHud-next.so') or
      FileExists('/usr/lib/extensions/vulkan/MangoHud/share/vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
      FileExists('/usr/lib/extensions/vulkan/MangoHud/share/vulkan/implicit_layer.d/MangoHud-next.aarch64.json') or
      FileExists('/app/lib/extensions/vulkan/MangoHud/share/vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
      FileExists('/app/lib/extensions/vulkan/MangoHud/share/vulkan/implicit_layer.d/MangoHud-next.aarch64.json');
  end
  else
  begin
    XdgDataHome := GetEnvironmentVariable('XDG_DATA_HOME');
    Result :=
      IsCommandAvailable('mangohud-next') or
      FileExists('/usr/share/vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
      FileExists('/usr/share/vulkan/implicit_layer.d/MangoHud-next.aarch64.json') or
      FileExists('/etc/vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
      FileExists('/etc/vulkan/implicit_layer.d/MangoHud-next.aarch64.json') or
      FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
      FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/MangoHud-next.aarch64.json') or
      ((XdgDataHome <> '') and (
        FileExists(IncludeTrailingPathDelimiter(XdgDataHome) + 'vulkan/implicit_layer.d/MangoHud-next.x86_64.json') or
        FileExists(IncludeTrailingPathDelimiter(XdgDataHome) + 'vulkan/implicit_layer.d/MangoHud-next.aarch64.json')
      ));
  end;
end;

function CheckDependencies(out Missing: TStringList): Boolean;
begin
  Missing := TStringList.Create;



  // Check for Flatpak runtimes or native binaries
  if IsRunningInFlatpak then
  begin
    // Flatpak mode: check for .so files in container paths
    // MangoHud extension (runtime or app extension)
    if not FileExists('/usr/lib/extensions/vulkan/MangoHud/lib/x86_64-linux-gnu/libMangoHud.so') and
       not FileExists('/usr/lib/extensions/vulkan/MangoHud/lib/i386-linux-gnu/libMangoHud.so') and
       not FileExists('/app/lib/extensions/vulkan/MangoHud/lib/x86_64-linux-gnu/libMangoHud.so') and
       not FileExists('/app/lib/extensions/vulkan/MangoHud/lib/i386-linux-gnu/libMangoHud.so') and
       not FileExists('/app/lib/extensions/vulkan/MangoHud/manifest.json') and
       not FileExists('/app/lib/extensions/vulkan/MangoHud/share/vulkan/implicit_layer.d/MangoHud.x86_64.json') then
      Missing.Add(DEP_MANGOHUD_RUNTIME);

    // vkBasalt extension (runtime or app extension)
    if not FileExists('/usr/lib/extensions/vulkan/vkBasalt/lib/x86_64-linux-gnu/vkbasalt/libvkbasalt.so') and
       not FileExists('/usr/lib/extensions/vulkan/vkBasalt/lib/i386-linux-gnu/vkbasalt/libvkbasalt.so') and
       not FileExists('/app/lib/extensions/vulkan/vkBasalt/lib/x86_64-linux-gnu/vkbasalt/libvkbasalt.so') and
       not FileExists('/app/lib/extensions/vulkan/vkBasalt/lib/i386-linux-gnu/vkbasalt/libvkbasalt.so') and
       not FileExists('/app/lib/extensions/vulkan/vkBasalt/manifest.json') and
       not FileExists('/app/lib/extensions/vulkan/vkBasalt/share/vulkan/implicit_layer.d/vkBasalt.json') then
      Missing.Add(DEP_VKBASALT_RUNTIME);

    // vkSumi extension or user-space layer
    if not FileExists('/usr/lib/extensions/vulkan/vkSumi/lib/x86_64-linux-gnu/libVkLayer_vksumi.so') and
       not FileExists('/usr/lib/extensions/vulkan/vkSumi/lib/i386-linux-gnu/libVkLayer_vksumi.so') and
       not FileExists('/app/lib/extensions/vulkan/vkSumi/lib/x86_64-linux-gnu/libVkLayer_vksumi.so') and
       not FileExists('/app/lib/extensions/vulkan/vkSumi/lib/i386-linux-gnu/libVkLayer_vksumi.so') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/vksumi.json') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'vulkan/implicit_layer.d/vksumi.json')) and
       not FileExists(GetUserDir + '.local/share/goverlay/layers/vksumi/libVkLayer_vksumi.so') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'goverlay/layers/vksumi/libVkLayer_vksumi.so')) then
      Missing.Add(DEP_VKSUMI_RUNTIME);

    // lsfg-vk extension or user-space layer
    if not FileExists('/app/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists('/usr/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json')) and
       not FileExists(GetUserDir + '.local/share/goverlay/layers/lsfgvk/liblsfg-vk-layer.so') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'goverlay/layers/lsfgvk/liblsfg-vk-layer.so')) then
      Missing.Add(DEP_LSFGVK);
  end
  else
  begin
    // Native: mangohud binary (all distros install it to PATH)
    if not IsCommandAvailable('mangohud') then
      Missing.Add(DEP_MANGOHUD);

    // vkBasalt: check Vulkan layer JSON (distro-agnostic) then fall back to library scan
    if not FileExists('/usr/share/vulkan/implicit_layer.d/vkBasalt.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/vkBasalt.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/vkBasalt.json') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'vulkan/implicit_layer.d/vkBasalt.json')) and
       not FileExists(GetUserDir + '.local/lib/vkbasalt/libvkbasalt.so') and
       not IsLibraryAvailable('libvkbasalt') then
      Missing.Add(DEP_VKBASALT);

    // vkSumi: check Vulkan layer JSON then fall back to library scan
    if not FileExists('/usr/share/vulkan/implicit_layer.d/vksumi.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/vksumi.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/vksumi.json') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'vulkan/implicit_layer.d/vksumi.json')) and
       not FileExists(GetUserDir + '.local/share/goverlay/layers/vksumi/libVkLayer_vksumi.so') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'goverlay/layers/vksumi/libVkLayer_vksumi.so')) and
       not IsLibraryAvailable('libVkLayer_vksumi') then
      Missing.Add(DEP_VKSUMI);

    // MAKO / lsfg-vk: check Vulkan layer JSON then fall back to library scan or binary
    if not FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_MAKO_render.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/VkLayer_MAKO_render.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/VkLayer_MAKO_render.json') and
       not FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json')) and
       not ((GetEnvironmentVariable('XDG_DATA_HOME') <> '') and FileExists(IncludeTrailingPathDelimiter(GetEnvironmentVariable('XDG_DATA_HOME')) + 'goverlay/layers/lsfgvk/liblsfg-vk-layer.so')) and
       not FileExists('/app/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists('/usr/lib/extensions/vulkan/lsfgvk/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json') and
       not FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json') and
       not FileExists('/usr/share/vulkan/implicit_layer.d/VkLayer_LSFGVK.json') and
       not FileExists('/etc/vulkan/implicit_layer.d/VkLayer_LSFGVK.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json') and
       not FileExists(GetUserDir + '.local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK.json') and
       not IsLibraryAvailable('libVkLayer_MAKO_render') and
       not IsLibraryAvailable('liblsfg-vk-layer') and
       not IsLibraryAvailable('liblsfg-vk') and
       not IsLibraryAvailable('libVkLayer_LSFGVK') and
       not IsCommandAvailable('lsfg-vk-cli') and
       not IsCommandAvailable('mako-cli') and
       not IsCommandAvailable('mako-ui') and
       not IsCommandAvailable('lsfg-vk-ui') then
      Missing.Add(DEP_LSFGVK);
  end;



  // check if 7z is available
  if not IsCommandAvailable('7z') then
    Missing.Add(DEP_P7ZIP);

  // check if curl is available
  if not IsCommandAvailable('curl') then
    Missing.Add(DEP_CURL);

  // check if git is available
  if not IsCommandAvailable('git') then
    Missing.Add(DEP_GIT);

  // check if Nerd Font is available
  if not IsNerdFontInstalled then
    Missing.Add(DEP_NERDFONTS);

  // check if protontricks is available
  // Skip check in Flatpak since we fallback to com.github.Matoking.protontricks Flatpak
  if not IsRunningInFlatpak then
  begin
    if not IsCommandAvailable('protontricks') then
      Missing.Add(DEP_PROTONTRICKS);
  end;

  // check if gamemoderun is available (required for GameMode feature in Tweaks tab)
  // Skip check in Flatpak since gamemoderun is on the host and we can't reliably detect it
  if not IsRunningInFlatpak then
  begin
    if not IsCommandAvailable('gamemoderun') then
      Missing.Add(DEP_GAMEMODE);
  end;

  // Check for libqt6pas (Qt6 Pascal bindings — required for Goverlay GUI).
  // Arch installs it as libQt6Pas.so; other distros use libqt6pas.so.
  // IsLibraryAvailable checks both via case-insensitive ldconfig + path scan.
  {$IFDEF LCLqt6}
  if not IsLibraryAvailable('libQt6Pas') then
    Missing.Add(DEP_LIBQT6PAS);
  {$ELSE}
  if not IsLibraryAvailable('libQt5Pas') then
    Missing.Add(DEP_LIBQT5PAS);
  {$ENDIF}

  // check if zenergy module is available
  // if not IsKernelModuleAvailable('zenergy') then
  //   Missing.Add('- zenergy kernel module');

  Result := Missing.Count = 0;
end;

// Function to get kernel version
function GetKernelVersion: string;
var
  Output: TStringList;
  AProcess: TProcess;
begin
  Result := '';
  AProcess := TProcess.Create(nil);
  Output := TStringList.Create;
  try
    AProcess.Executable := FindDefaultExecutablePath('uname');
    AProcess.Parameters.Add('-r');
    AProcess.Options := [poWaitOnExit, poUsePipes];
    AProcess.Execute;

    Output.LoadFromStream(AProcess.Output);
    if Output.Count > 0 then
      Result := Trim(Output[0]);  // Remove spaces
  finally
    Output.Free;
    AProcess.Free;
  end;
end;

procedure SaveDistroInfo;
var
  DistroInfo, VersionOrBuildID, KernelVersion, Line: string;
  SL: TStringList;
  SavePath: string;
  OutputSL: TStringList;
begin
  DistroInfo := '';
  VersionOrBuildID := '';
  SavePath := TConfigManager.GetGoverlayFolder;

  // check if /etc/os-release exists
  if FileExists('/etc/os-release') then
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile('/etc/os-release');

      for Line in SL do
      begin
        if Pos('PRETTY_NAME=', Line) = 1 then
          DistroInfo := StringReplace(Line, 'PRETTY_NAME=', '', []);
        if Pos('VERSION_ID=', Line) = 1 then
          VersionOrBuildID := StringReplace(Line, 'VERSION_ID=', '', []);
        if (Pos('BUILD_ID=', Line) = 1) and (VersionOrBuildID = '') then
          VersionOrBuildID := StringReplace(Line, 'BUILD_ID=', '', []);
      end;

      // remove quotes
      DistroInfo := StringReplace(DistroInfo, '"', '', [rfReplaceAll]);
      VersionOrBuildID := StringReplace(VersionOrBuildID, '"', '', [rfReplaceAll]);
    finally
      SL.Free;
    end;
  end;

  KernelVersion := GetKernelVersion;

  // create config dir if needed (use ForceDirectories to create full path)
  if not DirectoryExists(SavePath) then
    ForceDirectories(SavePath);

  // save Distro
  OutputSL := TStringList.Create;
  try
    OutputSL.Text := DistroInfo + ' (' + VersionOrBuildID + ')';
    OutputSL.SaveToFile(SavePath + '/distro');

    OutputSL.Text := KernelVersion;
    OutputSL.SaveToFile(SavePath + '/kernel');
  finally
    OutputSL.Free;
  end;
end;

end.
