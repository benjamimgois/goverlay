unit optiscaler_tab;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls, Buttons, ComCtrls,
  themeunit, constants, hintsunit, apputils, overlayunit, overlay_config, toggle_switch,
  {$IFDEF LCLqt6}
  qt6,
  {$ELSE}
  qt5,
  {$ENDIF}
  qtwidgets,
  Math, configkeys, StrUtils, helixsr_license_dialog, dlssnr_advanced_dialog;

type
  TOptiScalerTabHelper = class
  private
    FForm: Tgoverlayform;
    FOptiPatcherToggle: TToggleSwitch;
    FSpoofToggle: TToggleSwitch;
    FForceFsr4Toggle: TToggleSwitch;
    FForceMlfgToggle: TToggleSwitch;
    FForceReflexToggle: TToggleSwitch;
    FForceLatencyFlexToggle: TToggleSwitch;
    FUnmanagedIniToggle: TToggleSwitch;
    FHelixSrNativeDlssToggle: TToggleSwitch;
    FHelixSrModeInfoLbl: TLabel;
    FOsCustomInfoLbl: TLabel;
    FOsDisabledNoticeLbl: TLabel;
    FOsHelixLicenseBtn: TBitBtn;
    FHelixsrSharpenerLabel: TLabel;
    FHelixsrSharpenerComboBox: TComboBox;
    FHelixsrSharpnessLabel: TLabel;
    FHelixsrSharpnessTrackBar: TTrackBar;
    FHelixsrSharpnessValLabel: TLabel;
    FHelixsrWaveSizeLabel: TLabel;
    FHelixsrWaveSizeComboBox: TComboBox;
    FHelixsrInt8Label: TLabel;
    FHelixsrInt8ComboBox: TComboBox;
    FHelixsrNetworkResolutionLabel: TLabel;
    FHelixsrNetworkResolutionComboBox: TComboBox;
    FHelixsrFgPresetLabel: TLabel;
    FHelixsrFgPresetComboBox: TComboBox;
    FDisableHudFixCheckBox: TCheckBox;
    FDisableHudFixToggle: TToggleSwitch;
    FForceXeLLCheckBox: TCheckBox;
    FForceXeLLToggle: TToggleSwitch;
    FHelixsrDeepReuseLabel: TLabel;
    FHelixsrDeepReuseComboBox: TComboBox;
    FHelixsrPauseFgCheckBox: TCheckBox;
    FHelixsrPauseFgToggle: TToggleSwitch;
    FDlssNrFrameReuseCheckBox: TCheckBox;
    FDlssNrFrameReuseToggle: TToggleSwitch;
    FDlssNrArchLabel: TLabel;
    FDlssNrArchComboBox: TComboBox;
    FDlssNrModelDllLabel: TLabel;
    FDlssNrModelDllBrowseBtn: TBitBtn;
    FDlssNrModelStatusLabel: TLabel;
    FDlssNrRouteLabel: TLabel;
    FDlssNrRouteComboBox: TComboBox;
    FDlssNrModelVerLabel: TLabel;
    FDlssNrModelVerComboBox: TComboBox;
    FDlssNrScaleLabel: TLabel;
    FDlssNrScaleComboBox: TComboBox;
    FDlssNrPassesLabel: TLabel;
    FDlssNrPassesComboBox: TComboBox;
    FDlssNrInt4CheckBox: TCheckBox;
    FDlssNrInt4Toggle: TToggleSwitch;
    FDlssNrRunBeforeSrCheckBox: TCheckBox;
    FDlssNrRunBeforeSrToggle: TToggleSwitch;
    FDlssNrAdvancedBtn: TBitBtn;
    FMainDlssNrToggleLabel: TLabel;
    FMainDlssNrToggleBtn: TBitBtn;
    FDlssNrRenoDxCheckBox: TCheckBox;
    FDlssNrRenoDxToggle: TToggleSwitch;
    FDlssNrPreprocessCheckBox: TCheckBox;
    FDlssNrPreprocessToggle: TToggleSwitch;
    FDlssNrRouteIndex: Integer;
    FDlssNrPassesModeIndex: Integer;
    FDlssNrOptimizedLayersIndex: Integer;
    FDlssNrFinishedPictureChecked: Boolean;
    FDlssNrRenoDxChecked: Boolean;
    FDlssNrPreprocessChecked: Boolean;
    FDlssNrSkinProtectionChecked: Boolean;
    FDlssNrModelDllPath: string;
    FFsrImportBtn: TBitBtn;
    FOsToggles: TFPList;
    FLastReflowW: Integer;
    FLastStyledTheme: TThemeMode;
    FHasStyledReflowBtns: Boolean;
    procedure HelixSrSharpnessChange(Sender: TObject);
    procedure HelixSrControlChange(Sender: TObject);
    procedure DlssNrControlChange(Sender: TObject);
    procedure DlssNrModelDllBrowseClick(Sender: TObject);
    procedure DlssNrBannerSelectDllClick(Sender: TObject);
    procedure DlssNrAdvancedBtnClick(Sender: TObject);
    procedure FsrImportBtnClick(Sender: TObject);
    procedure UpdateDlssNrStatusUI;
    function IsDlssNrModelReadyEffective: Boolean;
    function PlaceOsToggle(ACheckBox: TCheckBox; AParent: TWinControl): TToggleSwitch;
    procedure HelixLicenseBtnClick(Sender: TObject);
  public
    constructor Create(AForm: Tgoverlayform);
    destructor Destroy; override;
    procedure InitOptiScalerTab;
    procedure PopulateFsrVersionComboBox;
    procedure ReflowOptiScalerTabNew(AContentW: Integer);
    procedure OsScrollBoxResize(Sender: TObject);
    procedure RefreshOsStatusDots;
    procedure UpdateDlssNrBanner;
    procedure UpdateUpscalerMissingBanner;
    procedure LoadOptiScalerConfig;
    procedure SaveOptiScalerConfig(ASilent: Boolean = False);
    procedure UpdateFrameGenOptionsUI;
    procedure SyncAllToggles;
    procedure UnmanagedIniToggleChange(Sender: TObject);

    property OptiPatcherToggle: TToggleSwitch read FOptiPatcherToggle;
    property SpoofToggle: TToggleSwitch read FSpoofToggle;
    property ForceFsr4Toggle: TToggleSwitch read FForceFsr4Toggle;
    property ForceMlfgToggle: TToggleSwitch read FForceMlfgToggle;
    property ForceReflexToggle: TToggleSwitch read FForceReflexToggle;
    property ForceLatencyFlexToggle: TToggleSwitch read FForceLatencyFlexToggle;
    property UnmanagedIniToggle: TToggleSwitch read FUnmanagedIniToggle;
    property HelixSrNativeDlssToggle: TToggleSwitch read FHelixSrNativeDlssToggle;
    property HelixSrModeInfoLbl: TLabel read FHelixSrModeInfoLbl;
    property OsCustomInfoLbl: TLabel read FOsCustomInfoLbl;
    property OsDisabledNoticeLbl: TLabel read FOsDisabledNoticeLbl;
    property OsHelixLicenseBtn: TBitBtn read FOsHelixLicenseBtn;
    property HelixSrSharpenerComboBox: TComboBox read FHelixsrSharpenerComboBox;
    property HelixSrSharpnessTrackBar: TTrackBar read FHelixsrSharpnessTrackBar;
    property HelixSrWaveSizeComboBox: TComboBox read FHelixsrWaveSizeComboBox;
    property HelixsrInt8ComboBox: TComboBox read FHelixsrInt8ComboBox;
    property HelixsrNetworkResolutionComboBox: TComboBox read FHelixsrNetworkResolutionComboBox;
    property HelixsrFgPresetComboBox: TComboBox read FHelixsrFgPresetComboBox;
    property DisableHudFixToggle: TToggleSwitch read FDisableHudFixToggle;
    property DisableHudFixCheckBox: TCheckBox read FDisableHudFixCheckBox;
    property ForceXeLLToggle: TToggleSwitch read FForceXeLLToggle;
    property ForceXeLLCheckBox: TCheckBox read FForceXeLLCheckBox;
    property HelixsrDeepReuseComboBox: TComboBox read FHelixsrDeepReuseComboBox;
    property HelixsrPauseFgToggle: TToggleSwitch read FHelixsrPauseFgToggle;
    property HelixsrPauseFgCheckBox: TCheckBox read FHelixsrPauseFgCheckBox;
    property DlssNrFrameReuseToggle: TToggleSwitch read FDlssNrFrameReuseToggle;
    property DlssNrFrameReuseCheckBox: TCheckBox read FDlssNrFrameReuseCheckBox;
    property DlssNrArchComboBox: TComboBox read FDlssNrArchComboBox;
    property DlssNrRouteComboBox: TComboBox read FDlssNrRouteComboBox;
    property DlssNrModelVerComboBox: TComboBox read FDlssNrModelVerComboBox;
    property DlssNrScaleComboBox: TComboBox read FDlssNrScaleComboBox;
    property DlssNrPassesComboBox: TComboBox read FDlssNrPassesComboBox;
    property DlssNrRunBeforeSrToggle: TToggleSwitch read FDlssNrRunBeforeSrToggle;
    property DlssNrAdvancedBtn: TBitBtn read FDlssNrAdvancedBtn;
    property MainDlssNrToggleBtn: TBitBtn read FMainDlssNrToggleBtn;
    property DlssNrModelDllBrowseBtn: TBitBtn read FDlssNrModelDllBrowseBtn;
    property DlssNrModelStatusLabel: TLabel read FDlssNrModelStatusLabel;
    property DlssNrInt4Toggle: TToggleSwitch read FDlssNrInt4Toggle;
    property DlssNrRenoDxToggle: TToggleSwitch read FDlssNrRenoDxToggle;
    property DlssNrPreprocessToggle: TToggleSwitch read FDlssNrPreprocessToggle;
    property FsrImportBtn: TBitBtn read FFsrImportBtn;
    property OsToggles: TFPList read FOsToggles;
  end;

function OsHexToKeyStr(const HexStr: string): string;

implementation

uses bgmod_resources, goverlay_system, optiscaler_update, notificationunit, systemdetector, configmanager;

constructor TOptiScalerTabHelper.Create(AForm: Tgoverlayform);
begin
  FForm := AForm;
  FOsToggles := TFPList.Create;
  FLastReflowW := 0;
  FHasStyledReflowBtns := False;
end;

destructor TOptiScalerTabHelper.Destroy;
begin
  FOsToggles.Free;
  inherited Destroy;
end;

function TOptiScalerTabHelper.PlaceOsToggle(ACheckBox: TCheckBox; AParent: TWinControl): TToggleSwitch;
begin
  Result := TToggleSwitch.Create(FForm);
  Result.Parent := AParent;
  Result.LinkToCheckBox(ACheckBox);
  Result.Height := 20;
  Result.Width  := Result.GetOptimalWidth;
  FOsToggles.Add(Result);
end;

procedure TOptiScalerTabHelper.UnmanagedIniToggleChange(Sender: TObject);
begin
  if Assigned(FForm) and not FForm.FLoadingConfig then
  begin
    ReflowOptiScalerTabNew(0);
    FForm.StartAutoSaveTimer;
  end;
end;

procedure TOptiScalerTabHelper.HelixLicenseBtnClick(Sender: TObject);
begin
  if Assigned(FForm) then
    ShowHelixSRLicenseDialog(FForm);
end;

procedure TOptiScalerTabHelper.HelixSrSharpnessChange(Sender: TObject);
begin
  if Assigned(FHelixsrSharpnessTrackBar) and Assigned(FHelixsrSharpnessValLabel) then
    FHelixsrSharpnessValLabel.Caption := FormatFloat('0.00', FHelixsrSharpnessTrackBar.Position / 100.0);
  if Assigned(FForm) and not FForm.FLoadingConfig then
    FForm.StartAutoSaveTimer;
end;

procedure TOptiScalerTabHelper.HelixSrControlChange(Sender: TObject);
begin
  if Assigned(FForm) and not FForm.FLoadingConfig then
    FForm.StartAutoSaveTimer;
end;

procedure TOptiScalerTabHelper.DlssNrControlChange(Sender: TObject);
begin
  if Assigned(FForm) and not FForm.FLoadingConfig then
  begin
    if Sender = FDlssNrArchComboBox then
    begin
      if Assigned(FForm.optlabel2) then
      begin
        FForm.optlabel2.Visible := False;
        FForm.optlabel2.Hint := '';
      end;
      if Assigned(FForm.updatebitBtn) then
        FForm.updatebitBtn.Visible := False;
      if Assigned(FForm.checkupdBitbtn) then
      begin
        FForm.checkupdBitbtn.Visible := True;
        FForm.checkupdBitbtn.Enabled := True;
      end;
    end;
    ReflowOptiScalerTabNew(0);
    if Sender = FDlssNrArchComboBox then
      FForm.RefreshOsStatusDots;
    FForm.StartAutoSaveTimer;
  end;
end;

procedure TOptiScalerTabHelper.UpdateDlssNrStatusUI;
begin
  if Assigned(FDlssNrModelStatusLabel) then
    FDlssNrModelStatusLabel.Visible := False;
  if not Assigned(FDlssNrModelDllBrowseBtn) then Exit;
  if IsDlssNrModelReady then
  begin
    FDlssNrModelDllBrowseBtn.Caption := 'nvngx_dlssnr.dll ✓';
    FDlssNrModelDllBrowseBtn.Hint := 'DLSS-NR weights extracted and ready. Click to re-select nvngx_dlssnr.dll';
  end
  else if IsDlssNrInstalled then
  begin
    FDlssNrModelDllBrowseBtn.Caption := 'Select nvngx_dlssnr.dll...';
    FDlssNrModelDllBrowseBtn.Hint := 'Select nvngx_dlssnr.dll or archive to extract neural rendering model weights';
  end
  else
  begin
    FDlssNrModelDllBrowseBtn.Caption := 'Select nvngx_dlssnr.dll...';
    FDlssNrModelDllBrowseBtn.Hint := 'DLSS-NR is not installed';
  end;
end;

function TOptiScalerTabHelper.IsDlssNrModelReadyEffective: Boolean;
begin
  if Assigned(FForm) and (FForm.FMockDlssNrModelReady >= 0) then
    Result := (FForm.FMockDlssNrModelReady = 1)
  else
    Result := IsDlssNrModelReady;
end;

procedure TOptiScalerTabHelper.UpdateDlssNrBanner;
var
  IsDlssNrActive, NeedsBanner: Boolean;
  j: Integer;
  Lbl: TLabel;
  Btn: TBitBtn;
begin
  if not Assigned(FForm) or not Assigned(FForm.FOsBgPanel) then Exit;
  IsDlssNrActive := Assigned(FForm.dlssnrRadioButton) and FForm.dlssnrRadioButton.Checked;
  NeedsBanner := IsDlssNrActive and (not IsDlssNrModelReadyEffective);

  if NeedsBanner then
  begin
    if not Assigned(FForm.FDlssNrMissingBanner) then
    begin
      FForm.FDlssNrMissingBanner := FForm.CreateDependencyWarningBanner(
        FForm.FOsBgPanel,
        'DLSS-NR',
        '',
        '',
        @FForm.RecheckDependenciesClick,
        @DlssNrBannerSelectDllClick
      );
      for j := 0 to FForm.FDlssNrMissingBanner.ControlCount - 1 do
      begin
        if FForm.FDlssNrMissingBanner.Controls[j] is TLabel then
        begin
          Lbl := TLabel(FForm.FDlssNrMissingBanner.Controls[j]);
          if Lbl.Font.Bold then
            Lbl.Caption := 'DLSS-NR requires nvngx_dlssnr.dll'
          else if Lbl.Font.Size = 9 then
            Lbl.Caption := 'nvngx_dlssnr.dll is required to use the DLSS-NR method. Select the DLL to extract model weights.';
        end
        else if FForm.FDlssNrMissingBanner.Controls[j] is TBitBtn then
        begin
          Btn := TBitBtn(FForm.FDlssNrMissingBanner.Controls[j]);
          if Btn.Caption = 'View Status' then
          begin
            Btn.Caption := 'Select DLL...';
            Btn.Width := 104;
          end;
        end;
      end;
    end;
    FForm.FDlssNrMissingBanner.Parent := FForm.FOsBgPanel;
    FForm.FDlssNrMissingBanner.Visible := True;
    FForm.FDlssNrMissingBanner.BringToFront;
  end
  else
  begin
    if Assigned(FForm.FDlssNrMissingBanner) then
      FForm.FDlssNrMissingBanner.Visible := False;
  end;
end;

procedure TOptiScalerTabHelper.UpdateUpscalerMissingBanner;
var
  NeedsBanner: Boolean;
  ToolName: string;
  j: Integer;
  Lbl: TLabel;
begin
  if not Assigned(FForm) or not Assigned(FForm.FOsBgPanel) then Exit;

  if Assigned(FForm.dlssnrRadioButton) and FForm.dlssnrRadioButton.Checked then
  begin
    if Assigned(FForm.FOptiMissingBanner) then
      FForm.FOptiMissingBanner.Visible := False;
    UpdateDlssNrBanner;
    Exit;
  end;

  if Assigned(FForm.FDlssNrMissingBanner) then
    FForm.FDlssNrMissingBanner.Visible := False;

  NeedsBanner := False;
  ToolName := '';

  if Assigned(FForm.optiscalerRadioButton) and FForm.optiscalerRadioButton.Checked then
  begin
    NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_OPTISCALER)) or
                   (not FForm.IsOptiScalerInstalled);
    ToolName := 'OptiScaler';
  end
  else if Assigned(FForm.dlssenablerRadioButton) and FForm.dlssenablerRadioButton.Checked then
  begin
    NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_DLSSENABLER)) or
                   (not FForm.IsDlssEnablerInstalled);
    ToolName := 'DLSS Enabler';
  end
  else if Assigned(FForm.helixsrRadioButton) and FForm.helixsrRadioButton.Checked then
  begin
    NeedsBanner := (not TConfigManager.IsModuleEnabled(MODULE_HELIXSR)) or
                   (not FForm.IsHelixSrInstalled);
    ToolName := 'HelixSR';
  end;

  if NeedsBanner then
  begin
    if not Assigned(FForm.FOptiMissingBanner) then
      FForm.FOptiMissingBanner := FForm.CreateDependencyWarningBanner(
        FForm.FOsBgPanel,
        ToolName,
        '',
        '',
        @FForm.RecheckDependenciesClick,
        @FForm.ViewStatusClick
      );

    for j := 0 to FForm.FOptiMissingBanner.ControlCount - 1 do
    begin
      if FForm.FOptiMissingBanner.Controls[j] is TLabel then
      begin
        Lbl := TLabel(FForm.FOptiMissingBanner.Controls[j]);
        if Lbl.Font.Bold then
          Lbl.Caption := ToolName + ' is not installed'
        else if Lbl.Caption <> '⚠️' then
          Lbl.Caption := ToolName + ' runtime is not installed or enabled.';
      end;
    end;
    FForm.FOptiMissingBanner.Parent := FForm.FOsBgPanel;
    FForm.FOptiMissingBanner.Visible := True;
    FForm.FOptiMissingBanner.BringToFront;
  end
  else
  begin
    if Assigned(FForm.FOptiMissingBanner) then
      FForm.FOptiMissingBanner.Visible := False;
  end;

  if Assigned(FForm.FOsScrollBox) then
    ReflowOptiScalerTabNew(FForm.FOsScrollBox.ClientWidth);
end;

procedure TOptiScalerTabHelper.DlssNrBannerSelectDllClick(Sender: TObject);
begin
  DlssNrModelDllBrowseClick(Sender);
end;

procedure TOptiScalerTabHelper.DlssNrModelDllBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  ErrMsg: string;
  ExtractThread: TDlssNrExtractThread;
  ExtractSuccess: Boolean;
  SelectedFile: string;
  TargetArchStr: string;
begin
  if not Assigned(FForm) then Exit;
  Dlg := TOpenDialog.Create(FForm);
  try
    Dlg.Title := 'Select nvngx_dlssnr.dll or archive';
    Dlg.Filter := 'DLSS-NR model (nvngx_dlssnr.dll, *.dll, *.zip, *.tar.gz)|nvngx_dlssnr.dll;*.dll;*.zip;*.tar.gz|All files (*.*)|*.*';
    Dlg.Options := Dlg.Options + [ofFileMustExist];
    if not Dlg.Execute then Exit;
    SelectedFile := Dlg.FileName;
  finally
    Dlg.Free;
  end;

  if SelectedFile = '' then Exit;

  TargetArchStr := '';
  if Assigned(FDlssNrArchComboBox) then
  begin
    if FDlssNrArchComboBox.ItemIndex = 1 then TargetArchStr := 'rdna4'
    else if FDlssNrArchComboBox.ItemIndex = 2 then TargetArchStr := 'rdna3';
  end;
  if (TargetArchStr = '') and (DetectRDNAArchitecture = rdna4) then
    TargetArchStr := 'rdna4';

  // Switch controls in Software Status card to embedded progress mode
  if Assigned(FForm.optversionComboBox) then FForm.optversionComboBox.Visible := False;
  if Assigned(FForm.checkupdBitBtn) then FForm.checkupdBitBtn.Visible := False;
  if Assigned(FForm.updateBitBtn) then FForm.updateBitBtn.Visible := False;
  if Assigned(FForm.updateProgressBar) then
  begin
    FForm.updateProgressBar.Position := 0;
    FForm.updateProgressBar.Visible := True;
  end;
  if Assigned(FForm.updatestatusLabel) then
  begin
    FForm.updatestatusLabel.Caption := 'Preparing DLSS-NR model extraction...';
    FForm.updatestatusLabel.Visible := True;
  end;
  if Assigned(FDlssNrModelDllBrowseBtn) then
    FDlssNrModelDllBrowseBtn.Enabled := False;
  Application.ProcessMessages;

  ExtractThread := TDlssNrExtractThread.Create(FForm, SelectedFile, TargetArchStr);
  try
    ExtractThread.Start;
    while not ExtractThread.Finished do
    begin
      Application.ProcessMessages;
      Sleep(16);
    end;
    ExtractSuccess := ExtractThread.Success;
    ErrMsg := ExtractThread.ErrorMsg;
  finally
    if Assigned(FForm.updateProgressBar) then FForm.updateProgressBar.Visible := False;
    if Assigned(FForm.updatestatusLabel) then FForm.updatestatusLabel.Visible := False;
    if Assigned(FForm.optversionComboBox) then FForm.optversionComboBox.Visible := True;
    if Assigned(FForm.checkupdBitBtn) then FForm.checkupdBitBtn.Visible := True;
    if Assigned(FDlssNrModelDllBrowseBtn) then
      FDlssNrModelDllBrowseBtn.Enabled := True;
    ExtractThread.Free;
  end;

  if ExtractSuccess then
  begin
    FDlssNrModelDllPath := SelectedFile;
    UpdateDlssNrStatusUI;
    UpdateDlssNrBanner;
    ReflowOptiScalerTabNew(0);
    ShowToast(ntSuccess, 'DLSS-NR model weights extracted successfully!', 4000);
  end
  else
  begin
    if ErrMsg = '' then ErrMsg := 'Model extraction failed';
    ShowToast(ntError, 'DLSS-NR: ' + ErrMsg, 7000);
  end;

  FForm.StartAutoSaveTimer;
  FForm.RefreshOsStatusDots;
end;

procedure TOptiScalerTabHelper.DlssNrAdvancedBtnClick(Sender: TObject);
var
  AdvSettings: TOptiScalerSettings;
begin
  if not Assigned(FForm) then Exit;
  AdvSettings := Default(TOptiScalerSettings);
  if Assigned(FDlssNrArchComboBox) and (FDlssNrArchComboBox.ItemIndex >= 0) then
    AdvSettings.DlssNrArchIndex := FDlssNrArchComboBox.ItemIndex
  else
    AdvSettings.DlssNrArchIndex := 0;
  if AdvSettings.DlssNrArchIndex = 1 then
    AdvSettings.DlssNrResolvedArch := 1
  else if AdvSettings.DlssNrArchIndex = 2 then
    AdvSettings.DlssNrResolvedArch := 2
  else if DetectRDNAArchitecture = rdna4 then
    AdvSettings.DlssNrResolvedArch := 1
  else if DetectRDNAArchitecture = rdna3 then
    AdvSettings.DlssNrResolvedArch := 2
  else
    AdvSettings.DlssNrResolvedArch := 0;
  AdvSettings.DlssNrRouteIndex := FDlssNrRouteIndex;
  AdvSettings.DlssNrPassesModeIndex := FDlssNrPassesModeIndex;
  AdvSettings.DlssNrOptimizedLayersIndex := FDlssNrOptimizedLayersIndex;
  AdvSettings.DlssNrFinishedPictureChecked := FDlssNrFinishedPictureChecked;
  AdvSettings.DlssNrRenoDxChecked := FDlssNrRenoDxChecked;
  AdvSettings.DlssNrPreprocessChecked := FDlssNrPreprocessChecked;
  AdvSettings.DlssNrSkinProtectionChecked := FDlssNrSkinProtectionChecked;

  if ShowDlssNrAdvancedDialog(FForm, AdvSettings) then
  begin
    FDlssNrRouteIndex := AdvSettings.DlssNrRouteIndex;
    FDlssNrPassesModeIndex := AdvSettings.DlssNrPassesModeIndex;
    FDlssNrOptimizedLayersIndex := AdvSettings.DlssNrOptimizedLayersIndex;
    FDlssNrFinishedPictureChecked := AdvSettings.DlssNrFinishedPictureChecked;
    FDlssNrRenoDxChecked := AdvSettings.DlssNrRenoDxChecked;
    FDlssNrPreprocessChecked := AdvSettings.DlssNrPreprocessChecked;
    FDlssNrSkinProtectionChecked := AdvSettings.DlssNrSkinProtectionChecked;

    if Assigned(FDlssNrRouteComboBox) and (FDlssNrRouteIndex >= 0) and
       (FDlssNrRouteIndex < FDlssNrRouteComboBox.Items.Count) then
      FDlssNrRouteComboBox.ItemIndex := FDlssNrRouteIndex;
    if Assigned(FDlssNrRenoDxCheckBox) then
    begin
      FDlssNrRenoDxCheckBox.Checked := FDlssNrRenoDxChecked;
      if Assigned(FDlssNrRenoDxToggle) then
        FDlssNrRenoDxToggle.Checked := FDlssNrRenoDxChecked;
    end;
    if Assigned(FDlssNrPreprocessCheckBox) then
    begin
      FDlssNrPreprocessCheckBox.Checked := FDlssNrPreprocessChecked;
      if Assigned(FDlssNrPreprocessToggle) then
        FDlssNrPreprocessToggle.Checked := FDlssNrPreprocessChecked;
    end;

    SaveOptiScalerConfig(False);
  end;
end;

procedure TOptiScalerTabHelper.FsrImportBtnClick(Sender: TObject);
var
  ImportedVer: string;
  Idx: Integer;
begin
  if SelectAndImportCustomFsrBuild(ImportedVer) then
  begin
    PopulateFsrVersionComboBox;
    if Assigned(FForm) and Assigned(FForm.fsrversionComboBox) and (ImportedVer <> '') then
    begin
      Idx := FForm.fsrversionComboBox.Items.IndexOf(ImportedVer);
      if Idx >= 0 then
      begin
        FForm.fsrversionComboBox.ItemIndex := Idx;
        if Assigned(FForm.fsrversionComboBox.OnChange) then
          FForm.fsrversionComboBox.OnChange(FForm.fsrversionComboBox);
      end;
    end;
  end;
end;

procedure TOptiScalerTabHelper.SyncAllToggles;
var
  i: Integer;
begin
  if Assigned(FForm) then
  begin
    if Assigned(FForm.optipatcherCheckBox) then FForm.optipatcherCheckBox.Visible := False;
    if Assigned(FForm.spoofCheckBox) then FForm.spoofCheckBox.Visible := False;
    if Assigned(FForm.forceFsr4Int8CheckBox) then FForm.forceFsr4Int8CheckBox.Visible := False;
    if Assigned(FForm.emufp8CheckBox) then FForm.emufp8CheckBox.Visible := False;
    if Assigned(FForm.forcereflexCheckBox) then FForm.forcereflexCheckBox.Visible := False;
    if Assigned(FForm.forcelatencyflexCheckBox) then FForm.forcelatencyflexCheckBox.Visible := False;
    if Assigned(FForm.unmanagedIniCheckBox) then FForm.unmanagedIniCheckBox.Visible := False;
    if Assigned(FHelixSrNativeDlssToggle) and Assigned(FForm.helixsrNativeDlssCheckBox) then
      FHelixSrNativeDlssToggle.Checked := FForm.helixsrNativeDlssCheckBox.Checked;
  end;

  if Assigned(FOsToggles) then
    for i := 0 to FOsToggles.Count - 1 do
      TToggleSwitch(FOsToggles[i]).SyncFromLinked;
end;

function OsHexToKeyStr(const HexStr: string): string;
var
  VkCode: Integer;
begin
  if SameText(HexStr, 'auto') or (HexStr = '') then
  begin
    Result := 'auto';
    Exit;
  end;
  try
    if (Length(HexStr) > 2) and (Copy(HexStr, 1, 2) = '0x') then
      VkCode := StrToInt('$' + Copy(HexStr, 3, MaxInt))
    else
      VkCode := StrToInt(HexStr);
  except
    Result := HexStr;
    Exit;
  end;
  // F1–F24
  if (VkCode >= $70) and (VkCode <= $87) then
  begin
    Result := 'F' + IntToStr(VkCode - $70 + 1);
    Exit;
  end;
  // Numpad 0–9
  if (VkCode >= $60) and (VkCode <= $69) then
  begin
    Result := 'Numpad' + IntToStr(VkCode - $60);
    Exit;
  end;
  // Digits 0–9
  if (VkCode >= $30) and (VkCode <= $39) then
  begin
    Result := Chr(VkCode);
    Exit;
  end;
  // Letters A–Z
  if (VkCode >= $41) and (VkCode <= $5A) then
  begin
    Result := Chr(VkCode);
    Exit;
  end;
  case VkCode of
    $08: Result := 'Backspace';
    $09: Result := 'Tab';
    $0D: Result := 'Enter';
    $13: Result := 'Pause';
    $14: Result := 'CapsLock';
    $1B: Result := 'Escape';
    $20: Result := 'Space';
    $21: Result := 'PageUp';
    $22: Result := 'PageDown';
    $23: Result := 'End';
    $24: Result := 'Home';
    $25: Result := 'Left';
    $26: Result := 'Up';
    $27: Result := 'Right';
    $28: Result := 'Down';
    $2C: Result := 'PrintScreen';
    $2D: Result := 'Insert';
    $2E: Result := 'Delete';
    $6A: Result := 'Numpad*';
    $6B: Result := 'Numpad+';
    $6D: Result := 'Numpad-';
    $6E: Result := 'Numpad.';
    $6F: Result := 'Numpad/';
    $90: Result := 'NumLock';
    $91: Result := 'ScrollLock';
    $BA: Result := 'Semicolon';
    $BB: Result := 'Plus';
    $BC: Result := 'Comma';
    $BD: Result := 'Minus';
    $BE: Result := 'Period';
    $BF: Result := 'Slash';
    $C0: Result := 'Tilde';
    $DB: Result := '[';
    $DC: Result := '\';
    $DD: Result := ']';
    $DE: Result := 'Quote';
  else
    Result := Format('0x%.2x', [VkCode]);
  end;
end;

procedure TOptiScalerTabHelper.InitOptiScalerTab;
const
  BG      = $002E1E1A;  // rgb(28, 33, 52) — Option B
  ACCENT  = $00F0BE30;  // rgb(48, 190, 240) — cyan
  WHITE   = clWhite;
  CYAN_VER = $00F0BE30;
  GRAY    = $AAAAAA;
  GREEN   = $66CC44;
  BLUELK  = $4499FF;
  COMBOBG = $2A2A40;

  procedure MakeCard(out Card: TPanel; const ATitle: string);
  var
    Lbl: TLabel;
  begin
    with FForm do
    begin
      Card := TPanel.Create(FForm);
      Card.Parent  := FOsBgPanel;
      Card.Caption := '';
      Card.OnPaint := @SubCardPaint;
      Lbl := TLabel.Create(Card);
      Lbl.Parent   := Card;
      StyleMainCard(Card, Lbl, ATitle);
    end;
  end;

  procedure DarkCheck(C: TCheckBox);
  begin
    StyleToggleControl(C);
  end;

  procedure DarkRadio(R: TRadioButton);
  begin
    StyleToggleControl(R);
  end;

  procedure DarkCombo(C: TComboBox);
  begin
    StyleInputControl(C);
  end;

  procedure DarkLbl(L: TLabel; AColor: TColor);
  begin
    StyleLabel(L, lrControlLabel);
    if AColor <> clWhite then
      L.Font.Color := AColor;
  end;

  procedure StyleSubTitle(L: TLabel);
  begin
    L.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    L.Font.Style := [fsBold];
    L.Transparent := True;
  end;

  procedure StdLbl(L: TLabel);
  begin
    StyleLabel(L, lrControlLabel);
    L.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    L.Font.Style := [fsBold];
    L.Transparent := True;
  end;

const
  STAT_NAMES: array[0..5] of string = (
    'OptiScaler', 'DLSS / FSR / XeSS', 'DLSS Enabler', 'FakeNVAPI', 'Streamline SDK', 'OptiPatcher');
var
  i: Integer;
  Dot: TShape;
  NLbl, VLbl: TLabel;
  Png: TPortableNetworkGraphic;
  IconPath: string;
  GbSS: WideString;
begin
  with FForm do
  begin
    // Scroll container fills the tab
    FOsScrollBox := TScrollBox.Create(FForm);
    if Assigned(optiscalerTabSheet) then
      optiscalerTabSheet.Color := RGBToColor(22, 26, 40);
    FOsScrollBox.Parent      := optiscalerTabSheet;
    FOsScrollBox.Align       := alClient;
    FOsScrollBox.AutoScroll  := True;
    FOsScrollBox.BorderStyle := bsNone;
    FOsScrollBox.HorzScrollBar.Visible := False;
    FOsScrollBox.Color       := RGBToColor(22, 26, 40);
    FOsScrollBox.ParentColor := False;
    FOsScrollBox.OnResize    := @OsScrollBoxResize;
    ApplyModernScrollBarStylesheet(FOsScrollBox);

    // FOsBgPanel fills the scroll box and reliably paints the dark background
    // in the Qt6 backend (TScrollBox.Color is ignored by the Qt viewport).
    FOsBgPanel := TPanel.Create(FForm);
    FOsBgPanel.Parent     := FOsScrollBox;
    FOsBgPanel.BevelOuter := bvNone;
    FOsBgPanel.Color      := RGBToColor(22, 26, 40);
    FOsBgPanel.Caption    := '';
    FOsBgPanel.OnPaint    := @PresetsWrapperPaint;
    FOsBgPanel.Left       := 0;
    FOsBgPanel.Top        := 0;
    FOsBgPanel.Width      := FOsScrollBox.ClientWidth;
    FOsBgPanel.Height     := 600;  // provisional; updated by ReflowOptiScalerTabNew

    // ── Card 0a: Method (4 selectable cards + header ON/OFF toggle) ────
    MakeCard(FOsUpscalerCard, 'Method');
    FOsLastMethodIdx := 0;
    FSyncingOsMethodToggle := False;

    FOsMethodToggle := TToggleSwitch.Create(FForm);
    FOsMethodToggle.Parent := FOsUpscalerCard;
    FOsMethodToggle.Size := tssNormal;
    FOsMethodToggle.Checked := False;
    FOsMethodToggle.Hint := 'Enable or disable upscaling middleware';
    FOsMethodToggle.ShowHint := True;
    FOsMethodToggle.OnChange := @OsMethodHeaderToggleChange;

    FOsMethodCards[0] := TPanel.Create(FForm);
    FOsMethodCards[0].Parent := FOsUpscalerCard;
    FOsMethodCards[0].BevelOuter := bvNone;
    FOsMethodCards[0].Caption := '';
    FOsMethodCards[0].Tag := 0;
    FOsMethodCards[0].Cursor := crHandPoint;
    FOsMethodCards[0].OnPaint := @OsMethodCardPaint;
    FOsMethodCards[0].OnClick := @optiscalerLogoImageClick;
    FOsMethodCards[0].Hint := 'Universal upscaler middleware translating DLSS/XeSS/FSR inputs to modern upscaling and frame generation backends';
    FOsMethodCards[0].ShowHint := True;

    FOsMethodCards[1] := TPanel.Create(FForm);
    FOsMethodCards[1].Parent := FOsUpscalerCard;
    FOsMethodCards[1].BevelOuter := bvNone;
    FOsMethodCards[1].Caption := '';
    FOsMethodCards[1].Tag := 1;
    FOsMethodCards[1].Cursor := crHandPoint;
    FOsMethodCards[1].OnPaint := @OsMethodCardPaint;
    FOsMethodCards[1].OnClick := @dlssEnablerLogoImageClick;
    FOsMethodCards[1].Hint := 'Optiscaler + Multi-Frame Generation in DirectX 12 games, Ghostbuster, Phazed HUD and Screen-Space Ray-Traced Global Illumination';
    FOsMethodCards[1].ShowHint := True;

    FOsMethodCards[2] := TPanel.Create(FForm);
    FOsMethodCards[2].Parent := FOsUpscalerCard;
    FOsMethodCards[2].BevelOuter := bvNone;
    FOsMethodCards[2].Caption := '';
    FOsMethodCards[2].Tag := 2;
    FOsMethodCards[2].Cursor := crHandPoint;
    FOsMethodCards[2].OnPaint := @OsMethodCardPaint;
    FOsMethodCards[2].OnClick := @helixsrLogoImageClick;
    FOsMethodCards[2].Hint := 'DLSS Model E neural upscaler for AMD Radeon GPUs running on Direct3D 12 compute shaders';
    FOsMethodCards[2].ShowHint := True;

    FOsMethodCards[3] := TPanel.Create(FForm);
    FOsMethodCards[3].Parent := FOsUpscalerCard;
    FOsMethodCards[3].BevelOuter := bvNone;
    FOsMethodCards[3].Caption := '';
    FOsMethodCards[3].Tag := 3;
    FOsMethodCards[3].Cursor := crHandPoint;
    FOsMethodCards[3].OnPaint := @OsMethodCardPaint;
    FOsMethodCards[3].OnClick := @dlssnrLogoImageClick;
    FOsMethodCards[3].Hint := 'DLSS 5 Neural Rendering (DLSS-NR) for AMD Radeon GPUs';
    FOsMethodCards[3].ShowHint := True;

    optiscalerRadioButton := TRadioButton.Create(FForm);
    optiscalerRadioButton.Parent := FOsUpscalerCard;
    optiscalerRadioButton.Caption := '';
    DarkRadio(optiscalerRadioButton);
    optiscalerRadioButton.Checked := False;
    optiscalerRadioButton.Visible := False;
    optiscalerRadioButton.OnClick := @optiscalerRadioButtonClick;
    optiscalerRadioButton.Hint := 'Universal upscaler middleware translating DLSS/XeSS/FSR inputs to modern upscaling and frame generation backends';
    optiscalerRadioButton.ShowHint := True;

    dlssenablerRadioButton := TRadioButton.Create(FForm);
    dlssenablerRadioButton.Parent := FOsUpscalerCard;
    dlssenablerRadioButton.Caption := '';
    DarkRadio(dlssenablerRadioButton);
    dlssenablerRadioButton.Checked := False;
    dlssenablerRadioButton.Visible := False;
    dlssenablerRadioButton.OnClick := @dlssenablerRadioButtonClick;
    dlssenablerRadioButton.Hint := 'Optiscaler + Multi-Frame Generation in DirectX 12 games, Ghostbuster, Phazed HUD and Screen-Space Ray-Traced Global Illumination';
    dlssenablerRadioButton.ShowHint := True;

    helixsrRadioButton := TRadioButton.Create(FForm);
    helixsrRadioButton.Parent := FOsUpscalerCard;
    helixsrRadioButton.Caption := '';
    DarkRadio(helixsrRadioButton);
    helixsrRadioButton.Checked := False;
    helixsrRadioButton.Visible := False;
    helixsrRadioButton.OnClick := @helixsrRadioButtonClick;
    helixsrRadioButton.Hint := 'DLSS Model E neural upscaler for AMD Radeon GPUs running on Direct3D 12 compute shaders';
    helixsrRadioButton.ShowHint := True;

    optiscalerLogoImage := TImage.Create(FForm);
    optiscalerLogoImage.AntialiasingMode := amOn;
    optiscalerLogoImage.StretchInEnabled  := True;
    optiscalerLogoImage.StretchOutEnabled := True;
    optiscalerLogoImage.Parent := FOsMethodCards[0];
    optiscalerLogoImage.Transparent := True;
    optiscalerLogoImage.Center := True;
    optiscalerLogoImage.Proportional := True;
    optiscalerLogoImage.Stretch := True;
    optiscalerLogoImage.Cursor := crHandPoint;
    optiscalerLogoImage.OnClick := @optiscalerLogoImageClick;
    optiscalerLogoImage.Hint := 'Universal upscaler middleware translating DLSS/XeSS/FSR inputs to modern upscaling and frame generation backends';
    optiscalerLogoImage.ShowHint := True;

    dlssEnablerLogoImage := TImage.Create(FForm);
    dlssEnablerLogoImage.AntialiasingMode := amOn;
    dlssEnablerLogoImage.StretchInEnabled  := True;
    dlssEnablerLogoImage.StretchOutEnabled := True;
    dlssEnablerLogoImage.Parent := FOsMethodCards[1];
    dlssEnablerLogoImage.Transparent := True;
    dlssEnablerLogoImage.Center := True;
    dlssEnablerLogoImage.Proportional := True;
    dlssEnablerLogoImage.Stretch := True;
    dlssEnablerLogoImage.Cursor := crHandPoint;
    dlssEnablerLogoImage.OnClick := @dlssEnablerLogoImageClick;
    dlssEnablerLogoImage.Hint := 'Optiscaler + Multi-Frame Generation in DirectX 12 games, Ghostbuster, Phazed HUD and Screen-Space Ray-Traced Global Illumination';
    dlssEnablerLogoImage.ShowHint := True;

    helixsrLogoImage := TImage.Create(FForm);
    helixsrLogoImage.AntialiasingMode := amOn;
    helixsrLogoImage.StretchInEnabled  := True;
    helixsrLogoImage.StretchOutEnabled := True;
    helixsrLogoImage.Parent := FOsMethodCards[2];
    helixsrLogoImage.Transparent := True;
    helixsrLogoImage.Center := True;
    helixsrLogoImage.Proportional := True;
    helixsrLogoImage.Stretch := True;
    helixsrLogoImage.Cursor := crHandPoint;
    helixsrLogoImage.OnClick := @helixsrLogoImageClick;
    helixsrLogoImage.Hint := 'DLSS Model E neural upscaler for AMD Radeon GPUs running on Direct3D 12 compute shaders';
    helixsrLogoImage.ShowHint := True;

    dlssnrRadioButton := TRadioButton.Create(FForm);
    dlssnrRadioButton.Parent := FOsUpscalerCard;
    dlssnrRadioButton.Caption := '';
    DarkRadio(dlssnrRadioButton);
    dlssnrRadioButton.Checked := False;
    dlssnrRadioButton.Visible := False;
    dlssnrRadioButton.OnClick := @dlssnrRadioButtonClick;
    dlssnrRadioButton.Hint := 'DLSS 5 Neural Rendering (DLSS-NR) for AMD Radeon GPUs';
    dlssnrRadioButton.ShowHint := True;

    dlssnrLogoImage := TImage.Create(FForm);
    dlssnrLogoImage.AntialiasingMode := amOn;
    dlssnrLogoImage.StretchInEnabled  := True;
    dlssnrLogoImage.StretchOutEnabled := True;
    dlssnrLogoImage.Parent := FOsMethodCards[3];
    dlssnrLogoImage.Transparent := True;
    dlssnrLogoImage.Center := True;
    dlssnrLogoImage.Proportional := True;
    dlssnrLogoImage.Stretch := True;
    dlssnrLogoImage.Cursor := crHandPoint;
    dlssnrLogoImage.OnClick := @dlssnrLogoImageClick;
    dlssnrLogoImage.Hint := 'DLSS 5 Neural Rendering (DLSS-NR) for AMD Radeon GPUs';
    dlssnrLogoImage.ShowHint := True;

    dlssEnablerVersionLabel := TLabel.Create(FForm);
    dlssEnablerVersionLabel.Parent := FOsUpscalerCard;
    dlssEnablerVersionLabel.Visible := False;

    streamlineVersionLabel := TLabel.Create(FForm);
    streamlineVersionLabel.Parent := FOsUpscalerCard;
    streamlineVersionLabel.Visible := False;

    noneUpscalerRadioButton := TRadioButton.Create(FForm);
    noneUpscalerRadioButton.Parent := FOsUpscalerCard;
    noneUpscalerRadioButton.Caption := '';
    DarkRadio(noneUpscalerRadioButton);
    noneUpscalerRadioButton.Checked := True;
    noneUpscalerRadioButton.Visible := False;
    noneUpscalerRadioButton.OnClick := @noneUpscalerRadioButtonClick;
    noneUpscalerRadioButton.Hint := 'Disable upscaling middleware and run games with native rendering';
    noneUpscalerRadioButton.ShowHint := True;

    noneUpscalerLogoImage := TImage.Create(FForm);
    noneUpscalerLogoImage.AntialiasingMode := amOn;
    noneUpscalerLogoImage.StretchInEnabled  := True;
    noneUpscalerLogoImage.StretchOutEnabled := True;
    noneUpscalerLogoImage.Parent := FOsUpscalerCard;
    noneUpscalerLogoImage.Visible := False;
    noneUpscalerLogoImage.Transparent := True;
    noneUpscalerLogoImage.Center := True;
    noneUpscalerLogoImage.Proportional := True;
    noneUpscalerLogoImage.Stretch := True;
    noneUpscalerLogoImage.Cursor := crHandPoint;
    noneUpscalerLogoImage.OnClick := @noneUpscalerLogoImageClick;
    noneUpscalerLogoImage.Hint := 'Disable upscaling middleware and run games with native rendering';
    noneUpscalerLogoImage.ShowHint := True;

    FOptiScalerPngLogo := TPortableNetworkGraphic.Create;
    FDlssEnablerPngLogo := TPortableNetworkGraphic.Create;
    FNoneUpscalerPngLogo := TPortableNetworkGraphic.Create;
    FHelixSrPngLogo := TPortableNetworkGraphic.Create;
    FDlssNrPngLogo := TPortableNetworkGraphic.Create;

    IconPath := GetAppBaseDir + 'assets/icons/upscaler_optiscaler.png';
    if not FileExists(IconPath) then
      IconPath := 'assets/icons/upscaler_optiscaler.png';
    if FileExists(IconPath) then
      FOptiScalerPngLogo.LoadFromFile(IconPath);

    IconPath := GetAppBaseDir + 'assets/icons/upscaler_dlss_enabler.png';
    if not FileExists(IconPath) then
      IconPath := 'assets/icons/upscaler_dlss_enabler.png';
    if FileExists(IconPath) then
      FDlssEnablerPngLogo.LoadFromFile(IconPath);

    IconPath := GetAppBaseDir + 'assets/icons/upscaler_none.png';
    if not FileExists(IconPath) then
      IconPath := 'assets/icons/upscaler_none.png';
    if FileExists(IconPath) then
      FNoneUpscalerPngLogo.LoadFromFile(IconPath);

    IconPath := GetAppBaseDir + 'assets/icons/upscaler_helixsr.png';
    if not FileExists(IconPath) then
      IconPath := 'assets/icons/upscaler_helixsr.png';
    if FileExists(IconPath) then
      FHelixSrPngLogo.LoadFromFile(IconPath);

    IconPath := GetAppBaseDir + 'assets/icons/upscaler_dlssnr.png';
    if not FileExists(IconPath) then
      IconPath := 'assets/icons/upscaler_dlssnr.png';
    if FileExists(IconPath) then
      FDlssNrPngLogo.LoadFromFile(IconPath);

    FOptiScalerPngLogoDimmed := CreateDimmedPng(FOptiScalerPngLogo, 50);
    FDlssEnablerPngLogoDimmed := CreateDimmedPng(FDlssEnablerPngLogo, 50);
    FNoneUpscalerPngLogoDimmed := CreateDimmedPng(FNoneUpscalerPngLogo, 50);
    FHelixSrPngLogoDimmed := CreateDimmedPng(FHelixSrPngLogo, 50);
    FDlssNrPngLogoDimmed := CreateDimmedPng(FDlssNrPngLogo, 50);

    FOsLogoMetrics[0].ImgW := FOptiScalerPngLogo.Width;
    FOsLogoMetrics[0].ImgH := FOptiScalerPngLogo.Height;
    MeasurePngOpaqueSize(FOptiScalerPngLogo, FOsLogoMetrics[0].ContentW, FOsLogoMetrics[0].ContentH);

    FOsLogoMetrics[1].ImgW := FDlssEnablerPngLogo.Width;
    FOsLogoMetrics[1].ImgH := FDlssEnablerPngLogo.Height;
    MeasurePngOpaqueSize(FDlssEnablerPngLogo, FOsLogoMetrics[1].ContentW, FOsLogoMetrics[1].ContentH);

    FOsLogoMetrics[2].ImgW := FHelixSrPngLogo.Width;
    FOsLogoMetrics[2].ImgH := FHelixSrPngLogo.Height;
    MeasurePngOpaqueSize(FHelixSrPngLogo, FOsLogoMetrics[2].ContentW, FOsLogoMetrics[2].ContentH);

    FOsLogoMetrics[3].ImgW := FDlssNrPngLogo.Width;
    FOsLogoMetrics[3].ImgH := FDlssNrPngLogo.Height;
    MeasurePngOpaqueSize(FDlssNrPngLogo, FOsLogoMetrics[3].ContentW, FOsLogoMetrics[3].ContentH);

    optiscalerLogoImage.Picture.Assign(FOptiScalerPngLogo);
    dlssEnablerLogoImage.Picture.Assign(FDlssEnablerPngLogo);
    noneUpscalerLogoImage.Picture.Assign(FNoneUpscalerPngLogo);
    helixsrLogoImage.Picture.Assign(FHelixSrPngLogoDimmed);
    dlssnrLogoImage.Picture.Assign(FDlssNrPngLogoDimmed);
    UpdateUpscalerImageOpacity;

    // ── Card 0b: GPU Driver (Right) ─────────────────────────────────────
    MakeCard(FOsGpuCard, 'GPU Driver');
    GbSS := 'QRadioButton::indicator { width:14px; height:14px; background-color:rgb(26,30,46); border:1px solid rgb(130,140,170); border-radius:7px; }'
          + 'QRadioButton::indicator:checked { background-color:rgb(48,190,240); border-color:rgb(48,190,240); }';
    QWidget_setStyleSheet(TQtWidget(FOsGpuCard.Handle).Widget, @GbSS);
    FOsGpuCard.Visible := False;

    nvidiaRadioButton.AnchorSideLeft.Control   := nil;
    nvidiaRadioButton.AnchorSideTop.Control    := nil;
    nvidiaRadioButton.AnchorSideRight.Control  := nil;
    nvidiaRadioButton.AnchorSideBottom.Control := nil;
    nvidiaRadioButton.Anchors := [akLeft, akTop];
    nvidiaRadioButton.Top     := nvidiaRadioButton.Top + 62;
    nvidiaRadioButton.Parent  := FOsGpuCard;
    nvidiaRadioButton.Enabled := True;
    nvidiaRadioButton.Visible := True;
    DarkRadio(nvidiaRadioButton);

    mesaRadioButton.AnchorSideLeft.Control   := nil;
    mesaRadioButton.AnchorSideTop.Control    := nil;
    mesaRadioButton.AnchorSideRight.Control  := nil;
    mesaRadioButton.AnchorSideBottom.Control := nil;
    mesaRadioButton.Anchors := [akLeft, akTop];
    mesaRadioButton.Top     := mesaRadioButton.Top + 62;
    mesaRadioButton.Parent  := FOsGpuCard;
    mesaRadioButton.Enabled := True;
    mesaRadioButton.Visible := True;
    DarkRadio(mesaRadioButton);

    nvidiaImage.AnchorSideLeft.Control   := nil;
    nvidiaImage.AnchorSideTop.Control    := nil;
    nvidiaImage.AnchorSideRight.Control  := nil;
    nvidiaImage.AnchorSideBottom.Control := nil;
    nvidiaImage.Anchors     := [akLeft, akTop];
    nvidiaImage.Top         := nvidiaImage.Top + 62;
    nvidiaImage.Transparent       := True;
    nvidiaImage.StretchInEnabled  := True;
    nvidiaImage.StretchOutEnabled := True;
    nvidiaImage.AntialiasingMode  := amOn;
    nvidiaImage.Center            := True;
    nvidiaImage.Proportional      := True;
    nvidiaImage.Stretch          := False;
    nvidiaImage.Parent            := FOsGpuCard;

    mesaImage.AnchorSideLeft.Control   := nil;
    mesaImage.AnchorSideTop.Control    := nil;
    mesaImage.AnchorSideRight.Control  := nil;
    mesaImage.AnchorSideBottom.Control := nil;
    mesaImage.Anchors     := [akLeft, akTop];
    mesaImage.Top         := mesaImage.Top + 62;
    mesaImage.Transparent       := True;
    mesaImage.StretchInEnabled  := True;
    mesaImage.StretchOutEnabled := True;
    mesaImage.AntialiasingMode  := amOn;
    mesaImage.Center            := True;
    mesaImage.Proportional      := True;
    mesaImage.Stretch          := False;
    mesaImage.Parent            := FOsGpuCard;

    autodetectnvLabel.AnchorSideLeft.Control   := nil;
    autodetectnvLabel.AnchorSideTop.Control    := nil;
    autodetectnvLabel.AnchorSideRight.Control  := nil;
    autodetectnvLabel.AnchorSideBottom.Control := nil;
    autodetectnvLabel.Anchors     := [akLeft, akTop];
    autodetectnvLabel.Top         := autodetectnvLabel.Top + 62;
    autodetectnvLabel.Transparent := True;
    autodetectnvLabel.Font.Color  := GREEN;
    autodetectnvLabel.Font.Size   := 8;
    autodetectnvLabel.Parent      := FOsGpuCard;
    autodetectnvLabel.BringToFront;

    autodetectmesaLabel.AnchorSideLeft.Control   := nil;
    autodetectmesaLabel.AnchorSideTop.Control    := nil;
    autodetectmesaLabel.AnchorSideRight.Control  := nil;
    autodetectmesaLabel.AnchorSideBottom.Control := nil;
    autodetectmesaLabel.Anchors     := [akLeft, akTop];
    autodetectmesaLabel.Top         := autodetectmesaLabel.Top + 62;
    autodetectmesaLabel.Transparent := True;
    autodetectmesaLabel.Font.Color  := GREEN;
    autodetectmesaLabel.Font.Size   := 8;
    autodetectmesaLabel.Parent      := FOsGpuCard;
    autodetectmesaLabel.BringToFront;

    // ── Card 1: Options (3-column inner layout) ─────────────────────────
    MakeCard(FOsOptionsCard, 'Options');

    FOsDisabledNoticeLbl := TLabel.Create(FOsOptionsCard);
    FOsDisabledNoticeLbl.Parent := FOsOptionsCard;
    FOsDisabledNoticeLbl.Caption := 'Upscaling middleware is disabled. Select an upscaler above (OptiScaler, DLSS Enabler, HelixSR or DLSS NR) to enable and configure settings.';
    FOsDisabledNoticeLbl.Font.Color := CLR_TEXT_MUTED;
    FOsDisabledNoticeLbl.Font.Size := 9;
    FOsDisabledNoticeLbl.Visible := False;

    FOsMainSec := TPanel.Create(FForm);
    FOsMainSec.Parent  := FOsOptionsCard;
    FOsMainSec.Caption := '';
    FOsMainSec.OnPaint := @SubCardPaint;
    FOsMainLbl := TLabel.Create(FOsMainSec);
    FOsMainLbl.Parent := FOsMainSec;
    StyleSubCard(FOsMainSec, FOsMainLbl, 'Main');

    FOsSpatialSec := TPanel.Create(FForm);
    FOsSpatialSec.Parent  := FOsOptionsCard;
    FOsSpatialSec.Caption := '';
    FOsSpatialSec.OnPaint := @SubCardPaint;
    FOsSpatialLbl := TLabel.Create(FOsSpatialSec);
    FOsSpatialLbl.Parent := FOsSpatialSec;
    StyleSubCard(FOsSpatialSec, FOsSpatialLbl, 'Upscaler');

    FOsTemporalSec := TPanel.Create(FForm);
    FOsTemporalSec.Parent  := FOsOptionsCard;
    FOsTemporalSec.Caption := '';
    FOsTemporalSec.OnPaint := @SubCardPaint;
    FOsTemporalLbl := TLabel.Create(FOsTemporalSec);
    FOsTemporalLbl.Parent := FOsTemporalSec;
    StyleSubCard(FOsTemporalSec, FOsTemporalLbl, 'Framegen');

    FOsImgSec := TPanel.Create(FForm);
    FOsImgSec.Parent      := FOsOptionsCard;
    FOsImgSec.BevelOuter  := bvNone;
    FOsImgSec.BorderStyle := bsNone;
    FOsImgSec.Caption     := '';
    FOsImgSec.Color       := DARK_CARD_BG;
    FOsImgSec.Visible     := False;

    FOsFakeSec := TPanel.Create(FForm);
    FOsFakeSec.Parent  := FOsOptionsCard;
    FOsFakeSec.Caption := '';
    FOsFakeSec.OnPaint := @SubCardPaint;
    FOsFakeLbl := TLabel.Create(FOsFakeSec);
    FOsFakeLbl.Parent := FOsFakeSec;
    StyleSubCard(FOsFakeSec, FOsFakeLbl, 'Reflex / Antilag');

    // Sub-card titles: always primary text color (Option A)
    StyleSubTitle(FOsMainLbl);
    StyleSubTitle(FOsSpatialLbl);
    StyleSubTitle(FOsTemporalLbl);
    StyleSubTitle(FOsFakeLbl);

    // Reparent controls to their sub-cards
    // --- Sub-card 1: Main controls ---
    filenameLabel.AnchorSideLeft.Control   := nil; filenameLabel.AnchorSideTop.Control    := nil;
    filenameLabel.AnchorSideRight.Control  := nil; filenameLabel.AnchorSideBottom.Control := nil;
    filenameLabel.Anchors := [akLeft, akTop]; filenameLabel.Caption := 'Proxy DLL'; filenameLabel.Parent  := FOsMainSec;

    filenameComboBox.AnchorSideLeft.Control   := nil; filenameComboBox.AnchorSideTop.Control    := nil;
    filenameComboBox.AnchorSideRight.Control  := nil; filenameComboBox.AnchorSideBottom.Control := nil;
    filenameComboBox.Anchors := [akLeft, akTop]; filenameComboBox.Parent  := FOsMainSec;
    filenameComboBox.OnChange := @FForm.filenameComboBoxChange;

    if gpudriverLabel = nil then
    begin
      gpudriverLabel := TLabel.Create(FForm);
      gpudriverLabel.Name := 'gpudriverLabel';
      gpudriverLabel.Caption := 'GPU Driver';
    end;
    gpudriverLabel.AnchorSideLeft.Control   := nil; gpudriverLabel.AnchorSideTop.Control    := nil;
    gpudriverLabel.AnchorSideRight.Control  := nil; gpudriverLabel.AnchorSideBottom.Control := nil;
    gpudriverLabel.Anchors := [akLeft, akTop];
    gpudriverLabel.Parent  := FOsMainSec;

    if gpudriverComboBox = nil then
    begin
      gpudriverComboBox := TComboBox.Create(FForm);
      gpudriverComboBox.Name := 'gpudriverComboBox';
      gpudriverComboBox.Style := csDropDownList;
      if IsNvidiaModuleLoaded then
      begin
        gpudriverComboBox.Items.Add('Mesa');
        gpudriverComboBox.Items.Add('NVIDIA (Auto)');
      end
      else
      begin
        gpudriverComboBox.Items.Add('Mesa (Auto)');
        gpudriverComboBox.Items.Add('NVIDIA');
      end;
      gpudriverComboBox.ItemIndex := 0;
      gpudriverComboBox.Hint := 'GPU driver backend for OptiScaler (DLSS spoofing, Reflex, and LatencyFlex)';
      gpudriverComboBox.ShowHint := True;
      gpudriverComboBox.OnChange := @gpudriverComboBoxChange;
    end;
    gpudriverComboBox.AnchorSideLeft.Control   := nil; gpudriverComboBox.AnchorSideTop.Control    := nil;
    gpudriverComboBox.AnchorSideRight.Control  := nil; gpudriverComboBox.AnchorSideBottom.Control := nil;
    gpudriverComboBox.Anchors := [akLeft, akTop];
    gpudriverComboBox.Parent  := FOsMainSec;

    menuLabel.AnchorSideLeft.Control   := nil; menuLabel.AnchorSideTop.Control    := nil;
    menuLabel.AnchorSideRight.Control  := nil; menuLabel.AnchorSideBottom.Control := nil;
    menuLabel.Anchors := [akLeft, akTop]; menuLabel.Caption := 'Menu scale';
    menuLabel.Parent  := FOsMainSec;
    menuLabel.Visible := False;

    if menuscaleComboBox = nil then
    begin
      menuscaleComboBox := TComboBox.Create(FForm);
      menuscaleComboBox.Name := 'menuscaleComboBox';
      menuscaleComboBox.Style := csDropDownList;
      menuscaleComboBox.Items.Add('auto');
      menuscaleComboBox.Items.Add('1.0');
      menuscaleComboBox.Items.Add('1.1');
      menuscaleComboBox.Items.Add('1.2');
      menuscaleComboBox.Items.Add('1.3');
      menuscaleComboBox.Items.Add('1.4');
      menuscaleComboBox.Items.Add('1.5');
      menuscaleComboBox.Items.Add('1.6');
      menuscaleComboBox.Items.Add('1.7');
      menuscaleComboBox.Items.Add('1.8');
      menuscaleComboBox.Items.Add('1.9');
      menuscaleComboBox.Items.Add('2.0');
      menuscaleComboBox.ItemIndex := 0; // default auto
    end;
    menuscaleComboBox.AnchorSideLeft.Control   := nil; menuscaleComboBox.AnchorSideTop.Control    := nil;
    menuscaleComboBox.AnchorSideRight.Control  := nil; menuscaleComboBox.AnchorSideBottom.Control := nil;
    menuscaleComboBox.Anchors := [akLeft, akTop]; menuscaleComboBox.Parent  := FOsMainSec;
    menuscaleComboBox.Visible := False;

    if loglevelLabel = nil then
    begin
      loglevelLabel := TLabel.Create(FForm);
      loglevelLabel.Name := 'loglevelLabel';
      loglevelLabel.Caption := 'Log level';
    end;
    loglevelLabel.AnchorSideLeft.Control   := nil; loglevelLabel.AnchorSideTop.Control    := nil;
    loglevelLabel.AnchorSideRight.Control  := nil; loglevelLabel.AnchorSideBottom.Control := nil;
    loglevelLabel.Anchors := [akLeft, akTop];
    loglevelLabel.Parent  := FOsMainSec;
    loglevelLabel.Visible := False;

    if loglevelComboBox = nil then
    begin
      loglevelComboBox := TComboBox.Create(FForm);
      loglevelComboBox.Name := 'loglevelComboBox';
      loglevelComboBox.Style := csDropDownList;
      loglevelComboBox.Items.Add('0 - Trace');
      loglevelComboBox.Items.Add('1 - Debug');
      loglevelComboBox.Items.Add('2 - Info (Default)');
      loglevelComboBox.Items.Add('3 - Warning');
      loglevelComboBox.Items.Add('4 - Error');
      loglevelComboBox.ItemIndex := 2;
      loglevelComboBox.Hint := 'Verbosity level of OptiScaler logs. Higher verbosity (Trace / Debug) may impact gameplay performance. Default is 2 (Info).';
      loglevelComboBox.ShowHint := True;
      loglevelComboBox.OnChange := @loglevelComboBoxChange;
    end;
    loglevelComboBox.AnchorSideLeft.Control   := nil; loglevelComboBox.AnchorSideTop.Control    := nil;
    loglevelComboBox.AnchorSideRight.Control  := nil; loglevelComboBox.AnchorSideBottom.Control := nil;
    loglevelComboBox.Anchors := [akLeft, akTop];
    loglevelComboBox.Parent  := FOsMainSec;
    loglevelComboBox.Visible := False;

    optipatcherCheckBox.AnchorSideLeft.Control   := nil; optipatcherCheckBox.AnchorSideTop.Control    := nil;
    optipatcherCheckBox.AnchorSideRight.Control  := nil; optipatcherCheckBox.AnchorSideBottom.Control := nil;
    optipatcherCheckBox.Anchors := [akLeft, akTop]; optipatcherCheckBox.Parent  := FOsMainSec;
    if FOptiPatcherToggle = nil then
      FOptiPatcherToggle := PlaceOsToggle(optipatcherCheckBox, FOsMainSec);

    patcherlistLabel.Visible := False;

    if FOsPatcherListBtn = nil then
    begin
      FOsPatcherListBtn := TSpeedButton.Create(FForm);
      FOsPatcherListBtn.Name := 'FOsPatcherListBtn';
      FOsPatcherListBtn.Parent := FOsMainSec;
      FOsPatcherListBtn.Flat := True;
      FOsPatcherListBtn.Transparent := True;
      FOsPatcherListBtn.Caption := '🔗';
      FOsPatcherListBtn.Hint := 'Games supported';
      FOsPatcherListBtn.ShowHint := True;
      FOsPatcherListBtn.Cursor := crHandPoint;
      FOsPatcherListBtn.OnClick := @patcherlistLabelClick;
    end;
    FOsPatcherListBtn.AnchorSideLeft.Control   := nil; FOsPatcherListBtn.AnchorSideTop.Control    := nil;
    FOsPatcherListBtn.AnchorSideRight.Control  := nil; FOsPatcherListBtn.AnchorSideBottom.Control := nil;
    FOsPatcherListBtn.Anchors := [akLeft, akTop]; FOsPatcherListBtn.Parent := FOsMainSec;

    shortcutkeyLabel.AnchorSideLeft.Control   := nil; shortcutkeyLabel.AnchorSideTop.Control    := nil;
    shortcutkeyLabel.AnchorSideRight.Control  := nil; shortcutkeyLabel.AnchorSideBottom.Control := nil;
    shortcutkeyLabel.Anchors  := [akLeft, akTop]; shortcutkeyLabel.Caption  := 'Optiscaler toggle';
    shortcutkeyLabel.Parent   := FOsMainSec;

    shortcutkeyComboBox.Visible := False;
    shortcutkeyComboBox.Parent  := FOsMainSec;
    if (shortcutkeyComboBox.Text = '') or SameText(shortcutkeyComboBox.Text, 'auto') then
      shortcutkeyComboBox.Text := '0x2d';  // INSERT = default ShortcutKey

    if FOsShortcutCaptureBtn = nil then
      FOsShortcutCaptureBtn := TBitBtn.Create(FOsMainSec);
    FOsShortcutCaptureBtn.Parent   := FOsMainSec;
    FOsShortcutCaptureBtn.Tag      := 5;
    FOsShortcutCaptureBtn.Anchors  := [akLeft, akTop];
    FOsShortcutCaptureBtn.Cursor   := crHandPoint;
    FOsShortcutCaptureBtn.OnClick  := @CaptureBtnClick;
    FOsShortcutCaptureBtn.Width    := 100;
    FOsShortcutCaptureBtn.Height   := 28;
    FOsShortcutCaptureBtn.Caption  := '⌨ ' + OsHexToKeyStr(shortcutkeyComboBox.Text);

    if dlssenablerToggleLabel = nil then
    begin
      dlssenablerToggleLabel := TLabel.Create(FForm);
      dlssenablerToggleLabel.Name := 'dlssenablerToggleLabel';
    end;
    dlssenablerToggleLabel.AnchorSideLeft.Control   := nil; dlssenablerToggleLabel.AnchorSideTop.Control    := nil;
    dlssenablerToggleLabel.AnchorSideRight.Control  := nil; dlssenablerToggleLabel.AnchorSideBottom.Control := nil;
    dlssenablerToggleLabel.Anchors := [akLeft, akTop];
    dlssenablerToggleLabel.Caption := 'DLSS-Enabler toggle';
    dlssenablerToggleLabel.Parent  := FOsMainSec;

    if dlssenablerToggleBtn = nil then
    begin
      dlssenablerToggleBtn := TBitBtn.Create(FForm);
      dlssenablerToggleBtn.Name := 'dlssenablerToggleBtn';
    end;
    dlssenablerToggleBtn.AnchorSideLeft.Control   := nil; dlssenablerToggleBtn.AnchorSideTop.Control    := nil;
    dlssenablerToggleBtn.AnchorSideRight.Control  := nil; dlssenablerToggleBtn.AnchorSideBottom.Control := nil;
    dlssenablerToggleBtn.Anchors  := [akLeft, akTop];
    dlssenablerToggleBtn.Parent   := FOsMainSec;
    dlssenablerToggleBtn.Width    := 100;
    dlssenablerToggleBtn.Height   := 28;
    dlssenablerToggleBtn.Caption  := '⌨ `';
    dlssenablerToggleBtn.Enabled  := False;

    if FMainDlssNrToggleLabel = nil then
    begin
      FMainDlssNrToggleLabel := TLabel.Create(FForm);
      FMainDlssNrToggleLabel.Name := 'FMainDlssNrToggleLabel';
    end;
    FMainDlssNrToggleLabel.AnchorSideLeft.Control   := nil; FMainDlssNrToggleLabel.AnchorSideTop.Control    := nil;
    FMainDlssNrToggleLabel.AnchorSideRight.Control  := nil; FMainDlssNrToggleLabel.AnchorSideBottom.Control := nil;
    FMainDlssNrToggleLabel.Anchors := [akLeft, akTop];
    FMainDlssNrToggleLabel.Caption := 'DLSS-NR menu';
    FMainDlssNrToggleLabel.Parent  := FOsMainSec;
    FMainDlssNrToggleLabel.Visible := False;

    if FMainDlssNrToggleBtn = nil then
    begin
      FMainDlssNrToggleBtn := TBitBtn.Create(FForm);
      FMainDlssNrToggleBtn.Name := 'FMainDlssNrToggleBtn';
    end;
    FMainDlssNrToggleBtn.AnchorSideLeft.Control   := nil; FMainDlssNrToggleBtn.AnchorSideTop.Control    := nil;
    FMainDlssNrToggleBtn.AnchorSideRight.Control  := nil; FMainDlssNrToggleBtn.AnchorSideBottom.Control := nil;
    FMainDlssNrToggleBtn.Anchors  := [akLeft, akTop];
    FMainDlssNrToggleBtn.Parent   := FOsMainSec;
    FMainDlssNrToggleBtn.Width    := 100;
    FMainDlssNrToggleBtn.Height   := 28;
    FMainDlssNrToggleBtn.Caption  := '⌨ End';
    FMainDlssNrToggleBtn.Enabled  := False;
    FMainDlssNrToggleBtn.Hint     := 'In-game shortcut to toggle the DLSS-NR menu';
    FMainDlssNrToggleBtn.ShowHint := True;
    FMainDlssNrToggleBtn.Visible  := False;

    // --- Sub-card 2: Spatial Upscaler controls ---
    preferredUpscalerLabel.AnchorSideLeft.Control   := nil; preferredUpscalerLabel.AnchorSideTop.Control    := nil;
    preferredUpscalerLabel.AnchorSideRight.Control  := nil; preferredUpscalerLabel.AnchorSideBottom.Control := nil;
    preferredUpscalerLabel.Anchors := [akLeft, akTop]; preferredUpscalerLabel.Parent  := FOsSpatialSec;

    preferredUpscalerComboBox.AnchorSideLeft.Control   := nil; preferredUpscalerComboBox.AnchorSideTop.Control    := nil;
    preferredUpscalerComboBox.AnchorSideRight.Control  := nil; preferredUpscalerComboBox.AnchorSideBottom.Control := nil;
    preferredUpscalerComboBox.Anchors := [akLeft, akTop]; preferredUpscalerComboBox.Parent  := FOsSpatialSec;

    fsrversionLabel.AnchorSideLeft.Control   := nil; fsrversionLabel.AnchorSideTop.Control    := nil;
    fsrversionLabel.AnchorSideRight.Control  := nil; fsrversionLabel.AnchorSideBottom.Control := nil;
    fsrversionLabel.Anchors := [akLeft, akTop];
    fsrversionLabel.Parent  := FOsSpatialSec;
    fsrversionLabel.Caption := 'FSR Version';
    fsrversionLabel.Visible := True;

    fsrversionComboBox.AnchorSideLeft.Control   := nil; fsrversionComboBox.AnchorSideTop.Control    := nil;
    fsrversionComboBox.AnchorSideRight.Control  := nil; fsrversionComboBox.AnchorSideBottom.Control := nil;
    fsrversionComboBox.Anchors := [akLeft, akTop];
    fsrversionComboBox.Parent  := FOsSpatialSec;
    fsrversionComboBox.Visible := True;
    PopulateFsrVersionComboBox;

    if FFsrImportBtn = nil then
    begin
      FFsrImportBtn := TBitBtn.Create(FForm);
      FFsrImportBtn.Name := 'FFsrImportBtn';
      FFsrImportBtn.Caption := '+';
      FFsrImportBtn.Font.Name := UI_FONT_FAMILY;
      FFsrImportBtn.Font.Size := 10;
      FFsrImportBtn.Font.Style := [fsBold];
      FFsrImportBtn.Hint := 'Import Custom FSR Build' + LineEnding + 'Import a custom FSR DLL file or folder into GOverlay';
      FFsrImportBtn.ShowHint := True;
      FFsrImportBtn.OnClick := @FsrImportBtnClick;
      FFsrImportBtn.Parent := FOsSpatialSec;
      FFsrImportBtn.Cursor := crHandPoint;
      StyleBitBtnTheme(FFsrImportBtn, IfThen(CurrentTheme = tmLight, LightTextColor, clWhite), FOsSpatialSec.Color);
    end;

    spoofCheckBox.AnchorSideLeft.Control   := nil; spoofCheckBox.AnchorSideTop.Control    := nil;
    spoofCheckBox.AnchorSideRight.Control  := nil; spoofCheckBox.AnchorSideBottom.Control := nil;
    spoofCheckBox.Anchors := [akLeft, akTop]; spoofCheckBox.Parent  := FOsSpatialSec;
    if FSpoofToggle = nil then
      FSpoofToggle := PlaceOsToggle(spoofCheckBox, FOsSpatialSec);

    if forceFsr4Int8CheckBox = nil then
    begin
      forceFsr4Int8CheckBox := TCheckBox.Create(FForm);
      forceFsr4Int8CheckBox.Name := 'forceFsr4Int8CheckBox';
      forceFsr4Int8CheckBox.Caption := 'Force FSR4-i8';
      forceFsr4Int8CheckBox.Hint := 'Force FSR4-i8' + LineEnding + 'Force INT8 model on unsupported GPUs';
      forceFsr4Int8CheckBox.ShowHint := True;
      forceFsr4Int8CheckBox.AnchorSideLeft.Control   := nil; forceFsr4Int8CheckBox.AnchorSideTop.Control    := nil;
      forceFsr4Int8CheckBox.AnchorSideRight.Control  := nil; forceFsr4Int8CheckBox.AnchorSideBottom.Control := nil;
      forceFsr4Int8CheckBox.Anchors := [akLeft, akTop]; forceFsr4Int8CheckBox.Parent  := FOsSpatialSec;
    end;
    if FForceFsr4Toggle = nil then
      FForceFsr4Toggle := PlaceOsToggle(forceFsr4Int8CheckBox, FOsSpatialSec);

    if helixsrNativeDlssCheckBox = nil then
    begin
      helixsrNativeDlssCheckBox := TCheckBox.Create(FForm);
      helixsrNativeDlssCheckBox.Name := 'helixsrNativeDlssCheckBox';
      helixsrNativeDlssCheckBox.Caption := 'Native DLSS (Exp.)';
      helixsrNativeDlssCheckBox.Hint := 'Native DLSS (Experimental)' + LineEnding + 'Bypass OptiScaler using direct DLSS loader (Single-player only, anti-cheat ban risk)';
      helixsrNativeDlssCheckBox.ShowHint := True;
      helixsrNativeDlssCheckBox.OnChange := @FForm.helixsrNativeDlssCheckBoxChange;
      helixsrNativeDlssCheckBox.Anchors := [akLeft, akTop];
      helixsrNativeDlssCheckBox.Parent := FOsFakeSec;
    end;
    if FHelixSrNativeDlssToggle = nil then
      FHelixSrNativeDlssToggle := PlaceOsToggle(helixsrNativeDlssCheckBox, FOsFakeSec);
    helixsrNativeDlssCheckBox.Visible := False;

    if FHelixSrModeInfoLbl = nil then
    begin
      FHelixSrModeInfoLbl := TLabel.Create(FForm);
      FHelixSrModeInfoLbl.Name := 'FHelixSrModeInfoLbl';
      FHelixSrModeInfoLbl.Parent := FOsFakeSec;
      FHelixSrModeInfoLbl.Caption := '';
      FHelixSrModeInfoLbl.Font.Color := $999999;
      FHelixSrModeInfoLbl.Font.Size := 8;
      FHelixSrModeInfoLbl.WordWrap := True;
      FHelixSrModeInfoLbl.Transparent := True;
      FHelixSrModeInfoLbl.Visible := False;
    end;

    if FHelixsrSharpenerLabel = nil then
    begin
      FHelixsrSharpenerLabel := TLabel.Create(FForm);
      FHelixsrSharpenerLabel.Name := 'helixsrSharpenerLabel';
      FHelixsrSharpenerLabel.Caption := 'Sharpener';
      FHelixsrSharpenerLabel.Parent := FOsFakeSec;
      FHelixsrSharpenerLabel.Visible := False;
    end;

    if FHelixsrSharpenerComboBox = nil then
    begin
      FHelixsrSharpenerComboBox := TComboBox.Create(FForm);
      FHelixsrSharpenerComboBox.Name := 'helixsrSharpenerComboBox';
      FHelixsrSharpenerComboBox.Style := csDropDownList;
      FHelixsrSharpenerComboBox.Items.Add('Off');
      FHelixsrSharpenerComboBox.Items.Add('NVIDIA Image Sharpening');
      FHelixsrSharpenerComboBox.Items.Add('AMD RCAS');
      FHelixsrSharpenerComboBox.ItemIndex := 0;
      FHelixsrSharpenerComboBox.Parent := FOsFakeSec;
      FHelixsrSharpenerComboBox.Visible := False;
      FHelixsrSharpenerComboBox.OnChange := @HelixSrControlChange;
    end;

    if FHelixsrSharpnessLabel = nil then
    begin
      FHelixsrSharpnessLabel := TLabel.Create(FForm);
      FHelixsrSharpnessLabel.Name := 'helixsrSharpnessLabel';
      FHelixsrSharpnessLabel.Caption := 'Sharpness';
      FHelixsrSharpnessLabel.Parent := FOsFakeSec;
      FHelixsrSharpnessLabel.Visible := False;
    end;

    if FHelixsrSharpnessValLabel = nil then
    begin
      FHelixsrSharpnessValLabel := TLabel.Create(FForm);
      FHelixsrSharpnessValLabel.Name := 'helixsrSharpnessValLabel';
      FHelixsrSharpnessValLabel.Caption := '0.10';
      FHelixsrSharpnessValLabel.Font.Color := RGBToColor(48, 190, 240);
      FHelixsrSharpnessValLabel.Font.Style := [fsBold];
      FHelixsrSharpnessValLabel.Parent := FOsFakeSec;
      FHelixsrSharpnessValLabel.Visible := False;
    end;

    if FHelixsrSharpnessTrackBar = nil then
    begin
      FHelixsrSharpnessTrackBar := TTrackBar.Create(FForm);
      FHelixsrSharpnessTrackBar.Name := 'helixsrSharpnessTrackBar';
      FHelixsrSharpnessTrackBar.Min := 0;
      FHelixsrSharpnessTrackBar.Max := 100;
      FHelixsrSharpnessTrackBar.Position := 10;
      FHelixsrSharpnessTrackBar.TickStyle := tsNone;
      FHelixsrSharpnessTrackBar.Parent := FOsFakeSec;
      FHelixsrSharpnessTrackBar.Visible := False;
      FHelixsrSharpnessTrackBar.OnChange := @HelixSrSharpnessChange;
    end;

    if FHelixsrWaveSizeLabel = nil then
    begin
      FHelixsrWaveSizeLabel := TLabel.Create(FForm);
      FHelixsrWaveSizeLabel.Name := 'helixsrWaveSizeLabel';
      FHelixsrWaveSizeLabel.Caption := 'Wave size';
      FHelixsrWaveSizeLabel.Parent := FOsFakeSec;
      FHelixsrWaveSizeLabel.Visible := False;
      FHelixsrWaveSizeLabel.Hint := 'GPU compute subgroup/wave size for neural shader execution. Auto chooses the recommended wave size for your GPU (Wave32 on RDNA/NVIDIA, Wave64 on GCN).';
      FHelixsrWaveSizeLabel.ShowHint := True;
    end;

    if FHelixsrWaveSizeComboBox = nil then
    begin
      FHelixsrWaveSizeComboBox := TComboBox.Create(FForm);
      FHelixsrWaveSizeComboBox.Name := 'helixsrWaveSizeComboBox';
      FHelixsrWaveSizeComboBox.Style := csDropDownList;
      FHelixsrWaveSizeComboBox.Items.Add('Auto');
      FHelixsrWaveSizeComboBox.Items.Add('32 (Wave32)');
      FHelixsrWaveSizeComboBox.Items.Add('64 (Wave64)');
      FHelixsrWaveSizeComboBox.ItemIndex := 0;
      FHelixsrWaveSizeComboBox.Parent := FOsFakeSec;
      FHelixsrWaveSizeComboBox.Visible := False;
      FHelixsrWaveSizeComboBox.OnChange := @HelixSrControlChange;
      FHelixsrWaveSizeComboBox.Hint := 'GPU compute subgroup/wave size for neural shader execution. Auto chooses the recommended wave size for your GPU (Wave32 on RDNA/NVIDIA, Wave64 on GCN).';
      FHelixsrWaveSizeComboBox.ShowHint := True;
    end;

    if FHelixsrNetworkResolutionLabel = nil then
    begin
      FHelixsrNetworkResolutionLabel := TLabel.Create(FForm);
      FHelixsrNetworkResolutionLabel.Name := 'helixsrNetworkResolutionLabel';
      FHelixsrNetworkResolutionLabel.Caption := 'Network resolution';
      FHelixsrNetworkResolutionLabel.Parent := FOsFakeSec;
      FHelixsrNetworkResolutionLabel.Visible := False;
      FHelixsrNetworkResolutionLabel.Hint := 'Neural model reconstruction resolution. Fast uses 2x Lanczos upsampling for higher FPS; Full runs inference at native screen resolution for maximum sharpness.';
      FHelixsrNetworkResolutionLabel.ShowHint := True;
    end;

    if FHelixsrNetworkResolutionComboBox = nil then
    begin
      FHelixsrNetworkResolutionComboBox := TComboBox.Create(FForm);
      FHelixsrNetworkResolutionComboBox.Name := 'helixsrNetworkResolutionComboBox';
      FHelixsrNetworkResolutionComboBox.Style := csDropDownList;
      FHelixsrNetworkResolutionComboBox.Items.Add('Fast (2x Lanczos)');
      FHelixsrNetworkResolutionComboBox.Items.Add('Full (Screen resolution)');
      FHelixsrNetworkResolutionComboBox.ItemIndex := 0;
      FHelixsrNetworkResolutionComboBox.Parent := FOsFakeSec;
      FHelixsrNetworkResolutionComboBox.Visible := False;
      FHelixsrNetworkResolutionComboBox.OnChange := @HelixSrControlChange;
      FHelixsrNetworkResolutionComboBox.Hint := 'Neural model reconstruction resolution. Fast uses 2x Lanczos upsampling for higher FPS; Full runs inference at native screen resolution for maximum sharpness.';
      FHelixsrNetworkResolutionComboBox.ShowHint := True;
    end;

    if FHelixsrInt8Label = nil then
    begin
      FHelixsrInt8Label := TLabel.Create(FForm);
      FHelixsrInt8Label.Name := 'helixsrInt8Label';
      FHelixsrInt8Label.Caption := 'INT8 acceleration';
      FHelixsrInt8Label.Parent := FOsFakeSec;
      FHelixsrInt8Label.Visible := False;
      FHelixsrInt8Label.Hint := 'Hardware-accelerated INT8 quantization for neural shaders. On boosts FPS on modern GPUs; Off uses FP16 full precision.';
      FHelixsrInt8Label.ShowHint := True;
    end;

    if FHelixsrInt8ComboBox = nil then
    begin
      FHelixsrInt8ComboBox := TComboBox.Create(FForm);
      FHelixsrInt8ComboBox.Name := 'helixsrInt8ComboBox';
      FHelixsrInt8ComboBox.Style := csDropDownList;
      FHelixsrInt8ComboBox.Items.Add('Auto (Default)');
      FHelixsrInt8ComboBox.Items.Add('On (Force INT8)');
      FHelixsrInt8ComboBox.Items.Add('Off (Disable INT8)');
      FHelixsrInt8ComboBox.ItemIndex := 0;
      FHelixsrInt8ComboBox.Parent := FOsFakeSec;
      FHelixsrInt8ComboBox.Visible := False;
      FHelixsrInt8ComboBox.OnChange := @HelixSrControlChange;
      FHelixsrInt8ComboBox.Hint := 'Hardware-accelerated INT8 quantization for neural shaders. On boosts FPS on modern GPUs; Off uses FP16 full precision.';
      FHelixsrInt8ComboBox.ShowHint := True;
    end;

    if FHelixsrFgPresetLabel = nil then
    begin
      FHelixsrFgPresetLabel := TLabel.Create(FForm);
      FHelixsrFgPresetLabel.Name := 'helixsrFgPresetLabel';
      FHelixsrFgPresetLabel.Caption := 'Frame generation';
      FHelixsrFgPresetLabel.Parent := FOsFakeSec;
      FHelixsrFgPresetLabel.Visible := False;
      FHelixsrFgPresetLabel.Hint := 'DLSS Frame Generation model preset. Light uses preset c for lower latency and higher performance; Full uses DLSS FG 310.3 for maximum visual smoothness.';
      FHelixsrFgPresetLabel.ShowHint := True;
    end;

    if FHelixsrFgPresetComboBox = nil then
    begin
      FHelixsrFgPresetComboBox := TComboBox.Create(FForm);
      FHelixsrFgPresetComboBox.Name := 'helixsrFgPresetComboBox';
      FHelixsrFgPresetComboBox.Style := csDropDownList;
      FHelixsrFgPresetComboBox.Items.Add('Light (Faster, preset c)');
      FHelixsrFgPresetComboBox.Items.Add('Full (DLSS FG 310.3)');
      FHelixsrFgPresetComboBox.ItemIndex := 0;
      FHelixsrFgPresetComboBox.Parent := FOsFakeSec;
      FHelixsrFgPresetComboBox.Visible := False;
      FHelixsrFgPresetComboBox.OnChange := @HelixSrControlChange;
      FHelixsrFgPresetComboBox.Hint := 'DLSS Frame Generation model preset. Light uses preset c for lower latency and higher performance; Full uses DLSS FG 310.3 for maximum visual smoothness.';
      FHelixsrFgPresetComboBox.ShowHint := True;
    end;

    if FHelixsrDeepReuseLabel = nil then
    begin
      FHelixsrDeepReuseLabel := TLabel.Create(FForm);
      FHelixsrDeepReuseLabel.Name := 'helixsrDeepReuseLabel';
      FHelixsrDeepReuseLabel.Caption := 'DeepReuse';
      FHelixsrDeepReuseLabel.Parent := FOsSpatialSec;
      FHelixsrDeepReuseLabel.Visible := False;
      FHelixsrDeepReuseLabel.Hint := HINT_HELIXSR_DEEP_REUSE;
      FHelixsrDeepReuseLabel.ShowHint := True;
    end;

    if FHelixsrDeepReuseComboBox = nil then
    begin
      FHelixsrDeepReuseComboBox := TComboBox.Create(FForm);
      FHelixsrDeepReuseComboBox.Name := 'helixsrDeepReuseComboBox';
      FHelixsrDeepReuseComboBox.Style := csDropDownList;
      FHelixsrDeepReuseComboBox.Items.Add('Auto');
      FHelixsrDeepReuseComboBox.Items.Add('Exact (Default)');
      FHelixsrDeepReuseComboBox.Items.Add('1:2 (Faster)');
      FHelixsrDeepReuseComboBox.Items.Add('1:4 (Fastest)');
      FHelixsrDeepReuseComboBox.ItemIndex := 0;
      FHelixsrDeepReuseComboBox.Parent := FOsSpatialSec;
      FHelixsrDeepReuseComboBox.Visible := False;
      FHelixsrDeepReuseComboBox.OnChange := @HelixSrControlChange;
      FHelixsrDeepReuseComboBox.Hint := HINT_HELIXSR_DEEP_REUSE;
      FHelixsrDeepReuseComboBox.ShowHint := True;
    end;

    if FHelixsrPauseFgCheckBox = nil then
    begin
      FHelixsrPauseFgCheckBox := TCheckBox.Create(FForm);
      FHelixsrPauseFgCheckBox.Name := 'helixsrPauseFgCheckBox';
      FHelixsrPauseFgCheckBox.Caption := 'Pause FG in Menu';
      FHelixsrPauseFgCheckBox.Hint := HINT_HELIXSR_PAUSE_FG_MENU;
      FHelixsrPauseFgCheckBox.ShowHint := True;
      FHelixsrPauseFgCheckBox.Parent := FOsTemporalSec;
      FHelixsrPauseFgCheckBox.Visible := False;
      FHelixsrPauseFgCheckBox.OnChange := @HelixSrControlChange;
    end;
    if FHelixsrPauseFgToggle = nil then
      FHelixsrPauseFgToggle := PlaceOsToggle(FHelixsrPauseFgCheckBox, FOsTemporalSec);

    // DLSS-NR spatial controls
    if FDlssNrArchLabel = nil then
    begin
      FDlssNrArchLabel := TLabel.Create(FForm);
      FDlssNrArchLabel.Name := 'FDlssNrArchLabel';
      FDlssNrArchLabel.Caption := 'Architecture';
      FDlssNrArchLabel.Parent := FOsFakeSec;
      FDlssNrArchLabel.Visible := False;
      StdLbl(FDlssNrArchLabel);
    end;

    if FDlssNrArchComboBox = nil then
    begin
      FDlssNrArchComboBox := TComboBox.Create(FForm);
      FDlssNrArchComboBox.Name := 'FDlssNrArchComboBox';
      FDlssNrArchComboBox.Style := csDropDownList;
      FDlssNrArchComboBox.Items.Add('Auto-detect (' + RDNAArchitectureToString(DetectRDNAArchitecture) + ')');
      FDlssNrArchComboBox.Items.Add('RDNA 4');
      FDlssNrArchComboBox.Items.Add('RDNA 3');
      FDlssNrArchComboBox.ItemIndex := 0;
      FDlssNrArchComboBox.Hint := 'Target GPU architecture for the DLSS-NR runtime';
      FDlssNrArchComboBox.ShowHint := True;
      FDlssNrArchComboBox.Parent := FOsFakeSec;
      FDlssNrArchComboBox.Visible := False;
      FDlssNrArchComboBox.OnChange := @DlssNrControlChange;
      DarkCombo(FDlssNrArchComboBox);
    end;

    if FDlssNrRouteLabel = nil then
    begin
      FDlssNrRouteLabel := TLabel.Create(FForm);
      FDlssNrRouteLabel.Name := 'FDlssNrRouteLabel';
      FDlssNrRouteLabel.Caption := 'Route';
      FDlssNrRouteLabel.Parent := FOsFakeSec;
      FDlssNrRouteLabel.Visible := False;
      StdLbl(FDlssNrRouteLabel);
    end;

    if FDlssNrRouteComboBox = nil then
    begin
      FDlssNrRouteComboBox := TComboBox.Create(FForm);
      FDlssNrRouteComboBox.Name := 'FDlssNrRouteComboBox';
      FDlssNrRouteComboBox.Style := csDropDownList;
      FDlssNrRouteComboBox.Items.Add('OptiScaler');
      FDlssNrRouteComboBox.Items.Add('ReShade');
      FDlssNrRouteComboBox.Items.Add('Vulkan');
      FDlssNrRouteComboBox.Items.Add('DX9');
      FDlssNrRouteComboBox.ItemIndex := 0;
      FDlssNrRouteComboBox.Hint := 'Injection route used to feed the DLSS-NR pipeline';
      FDlssNrRouteComboBox.ShowHint := True;
      FDlssNrRouteComboBox.Parent := FOsFakeSec;
      FDlssNrRouteComboBox.Visible := False;
      FDlssNrRouteComboBox.OnChange := @DlssNrControlChange;
      DarkCombo(FDlssNrRouteComboBox);
    end;

    if FDlssNrModelVerLabel = nil then
    begin
      FDlssNrModelVerLabel := TLabel.Create(FForm);
      FDlssNrModelVerLabel.Name := 'FDlssNrModelVerLabel';
      FDlssNrModelVerLabel.Caption := 'Model Version';
      FDlssNrModelVerLabel.Parent := FOsFakeSec;
      FDlssNrModelVerLabel.Visible := False;
      StdLbl(FDlssNrModelVerLabel);
    end;

    if FDlssNrModelVerComboBox = nil then
    begin
      FDlssNrModelVerComboBox := TComboBox.Create(FForm);
      FDlssNrModelVerComboBox.Name := 'FDlssNrModelVerComboBox';
      FDlssNrModelVerComboBox.Style := csDropDownList;
      FDlssNrModelVerComboBox.Items.Add('CC_SMALL_FP8 (v310.9)');
      FDlssNrModelVerComboBox.Items.Add('CC_SMALL_FP8_OPTIMIZED');
      FDlssNrModelVerComboBox.Items.Add('CC_SILVER_AARDWOLD (v310.8)');
      FDlssNrModelVerComboBox.Items.Add('CC_SILVER_AARDWOLD_OPTIMIZED');
      FDlssNrModelVerComboBox.ItemIndex := 0;
      FDlssNrModelVerComboBox.Hint := 'Neural network model version used by DLSS-NR';
      FDlssNrModelVerComboBox.ShowHint := True;
      FDlssNrModelVerComboBox.Parent := FOsFakeSec;
      FDlssNrModelVerComboBox.Visible := False;
      FDlssNrModelVerComboBox.OnChange := @DlssNrControlChange;
      DarkCombo(FDlssNrModelVerComboBox);
    end;

    if FDlssNrScaleLabel = nil then
    begin
      FDlssNrScaleLabel := TLabel.Create(FForm);
      FDlssNrScaleLabel.Name := 'FDlssNrScaleLabel';
      FDlssNrScaleLabel.Caption := 'Model Scale';
      FDlssNrScaleLabel.Parent := FOsFakeSec;
      FDlssNrScaleLabel.Visible := False;
      StdLbl(FDlssNrScaleLabel);
    end;

    if FDlssNrScaleComboBox = nil then
    begin
      FDlssNrScaleComboBox := TComboBox.Create(FForm);
      FDlssNrScaleComboBox.Name := 'FDlssNrScaleComboBox';
      FDlssNrScaleComboBox.Style := csDropDownList;
      FDlssNrScaleComboBox.Items.Add('100% (Native)');
      FDlssNrScaleComboBox.Items.Add('67% (Quality)');
      FDlssNrScaleComboBox.Items.Add('50% (Performance)');
      FDlssNrScaleComboBox.Items.Add('33% (Ultra Perf)');
      if DetectRDNAArchitecture = rdna3 then
        FDlssNrScaleComboBox.ItemIndex := 2
      else
        FDlssNrScaleComboBox.ItemIndex := 0;
      FDlssNrScaleComboBox.Hint := 'Neural model resolution scale (lower is faster, essential on RDNA3)';
      FDlssNrScaleComboBox.ShowHint := True;
      FDlssNrScaleComboBox.Parent := FOsFakeSec;
      FDlssNrScaleComboBox.Visible := False;
      FDlssNrScaleComboBox.OnChange := @DlssNrControlChange;
      DarkCombo(FDlssNrScaleComboBox);
    end;

    if FDlssNrPassesLabel = nil then
    begin
      FDlssNrPassesLabel := TLabel.Create(FForm);
      FDlssNrPassesLabel.Name := 'FDlssNrPassesLabel';
      FDlssNrPassesLabel.Caption := 'Passes';
      FDlssNrPassesLabel.Parent := FOsFakeSec;
      FDlssNrPassesLabel.Visible := False;
      StdLbl(FDlssNrPassesLabel);
    end;

    if FDlssNrPassesComboBox = nil then
    begin
      FDlssNrPassesComboBox := TComboBox.Create(FForm);
      FDlssNrPassesComboBox.Name := 'FDlssNrPassesComboBox';
      FDlssNrPassesComboBox.Style := csDropDownList;
      FDlssNrPassesComboBox.Items.Add('1 (Default)');
      FDlssNrPassesComboBox.Items.Add('2 (Double)');
      FDlssNrPassesComboBox.Items.Add('3 (Triple)');
      FDlssNrPassesComboBox.ItemIndex := 0;
      FDlssNrPassesComboBox.Hint := 'Number of neural reconstruction passes';
      FDlssNrPassesComboBox.ShowHint := True;
      FDlssNrPassesComboBox.Parent := FOsFakeSec;
      FDlssNrPassesComboBox.Visible := False;
      FDlssNrPassesComboBox.OnChange := @DlssNrControlChange;
      DarkCombo(FDlssNrPassesComboBox);
    end;

    // --- Sub-card 3: Temporal Upscaler controls ---
    if fgInputLabel = nil then
    begin
      fgInputLabel := TLabel.Create(FForm);
      fgInputLabel.Name := 'fgInputLabel';
      fgInputLabel.Caption := 'FG Input';
    end;
    fgInputLabel.AnchorSideLeft.Control   := nil; fgInputLabel.AnchorSideTop.Control    := nil;
    fgInputLabel.AnchorSideRight.Control  := nil; fgInputLabel.AnchorSideBottom.Control := nil;
    fgInputLabel.Anchors := [akLeft, akTop]; fgInputLabel.Parent  := FOsTemporalSec;

    if fgInputComboBox = nil then
    begin
      fgInputComboBox := TComboBox.Create(FForm);
      fgInputComboBox.Name := 'fgInputComboBox';
      fgInputComboBox.Style := csDropDownList;
    end;
    fgInputComboBox.AnchorSideLeft.Control   := nil; fgInputComboBox.AnchorSideTop.Control    := nil;
    fgInputComboBox.AnchorSideRight.Control  := nil; fgInputComboBox.AnchorSideBottom.Control := nil;
    fgInputComboBox.Anchors := [akLeft, akTop]; fgInputComboBox.Parent  := FOsTemporalSec;

    if fgOutputLabel = nil then
    begin
      fgOutputLabel := TLabel.Create(FForm);
      fgOutputLabel.Name := 'fgOutputLabel';
      fgOutputLabel.Caption := 'FG Output';
    end;
    fgOutputLabel.AnchorSideLeft.Control   := nil; fgOutputLabel.AnchorSideTop.Control    := nil;
    fgOutputLabel.AnchorSideRight.Control  := nil; fgOutputLabel.AnchorSideBottom.Control := nil;
    fgOutputLabel.Anchors := [akLeft, akTop]; fgOutputLabel.Parent  := FOsTemporalSec;

    if fgOutputComboBox = nil then
    begin
      fgOutputComboBox := TComboBox.Create(FForm);
      fgOutputComboBox.Name := 'fgOutputComboBox';
      fgOutputComboBox.Style := csDropDownList;
    end;
    UpdateFrameGenOptionsUI;
    fgOutputComboBox.AnchorSideLeft.Control   := nil; fgOutputComboBox.AnchorSideTop.Control    := nil;
    fgOutputComboBox.AnchorSideRight.Control  := nil; fgOutputComboBox.AnchorSideBottom.Control := nil;
    fgOutputComboBox.Anchors := [akLeft, akTop]; fgOutputComboBox.Parent  := FOsTemporalSec;

    emufp8CheckBox.Caption := 'Force MLFG in RDNA3';
    emufp8CheckBox.Hint    := 'Emulate FP8 to active MLFG';
    emufp8CheckBox.ShowHint := True;
    emufp8CheckBox.AnchorSideLeft.Control   := nil; emufp8CheckBox.AnchorSideTop.Control    := nil;
    emufp8CheckBox.AnchorSideRight.Control  := nil; emufp8CheckBox.AnchorSideBottom.Control := nil;
    emufp8CheckBox.Anchors := [akLeft, akTop]; emufp8CheckBox.Parent  := FOsTemporalSec;
    if FForceMlfgToggle = nil then
      FForceMlfgToggle := PlaceOsToggle(emufp8CheckBox, FOsTemporalSec);

    if FDisableHudFixCheckBox = nil then
    begin
      FDisableHudFixCheckBox := TCheckBox.Create(FForm);
      FDisableHudFixCheckBox.Name := 'disableHudFixCheckBox';
      FDisableHudFixCheckBox.Caption := 'Disable HUDFix';
      FDisableHudFixCheckBox.Hint := HINT_OPTISCALER_DISABLE_HUDFIX;
      FDisableHudFixCheckBox.ShowHint := True;
      FDisableHudFixCheckBox.Parent := FOsTemporalSec;
      FDisableHudFixCheckBox.Visible := False;
      FDisableHudFixCheckBox.OnChange := @HelixSrControlChange;
    end;
    if FDisableHudFixToggle = nil then
      FDisableHudFixToggle := PlaceOsToggle(FDisableHudFixCheckBox, FOsTemporalSec);

    if FForceXeLLCheckBox = nil then
    begin
      FForceXeLLCheckBox := TCheckBox.Create(FForm);
      FForceXeLLCheckBox.Name := 'forceXeLLCheckBox';
      FForceXeLLCheckBox.Caption := 'Force XeLL';
      FForceXeLLCheckBox.Hint := HINT_OPTISCALER_FORCE_XELL;
      FForceXeLLCheckBox.ShowHint := True;
      FForceXeLLCheckBox.Parent := FOsFakeSec;
      FForceXeLLCheckBox.Visible := False;
      FForceXeLLCheckBox.OnChange := @HelixSrControlChange;
    end;
    if FForceXeLLToggle = nil then
      FForceXeLLToggle := PlaceOsToggle(FForceXeLLCheckBox, FOsFakeSec);

    if FDlssNrFrameReuseCheckBox = nil then
    begin
      FDlssNrFrameReuseCheckBox := TCheckBox.Create(FForm);
      FDlssNrFrameReuseCheckBox.Name := 'dlssNrFrameReuseCheckBox';
      FDlssNrFrameReuseCheckBox.Caption := 'Frame Reuse';
      FDlssNrFrameReuseCheckBox.Hint := HINT_DLSSNR_FRAME_REUSE;
      FDlssNrFrameReuseCheckBox.ShowHint := True;
      FDlssNrFrameReuseCheckBox.Parent := FOsFakeSec;
      FDlssNrFrameReuseCheckBox.Visible := False;
      FDlssNrFrameReuseCheckBox.OnChange := @DlssNrControlChange;
    end;
    if FDlssNrFrameReuseToggle = nil then
      FDlssNrFrameReuseToggle := PlaceOsToggle(FDlssNrFrameReuseCheckBox, FOsFakeSec);

    // DLSS-NR temporal/options controls
    if FDlssNrModelDllLabel = nil then
    begin
      FDlssNrModelDllLabel := TLabel.Create(FForm);
      FDlssNrModelDllLabel.Name := 'FDlssNrModelDllLabel';
      FDlssNrModelDllLabel.Caption := 'Model Weights';
      FDlssNrModelDllLabel.Parent := FOsFakeSec;
      FDlssNrModelDllLabel.Visible := False;
      StdLbl(FDlssNrModelDllLabel);
    end;

    if FDlssNrModelStatusLabel = nil then
    begin
      FDlssNrModelStatusLabel := TLabel.Create(FForm);
      FDlssNrModelStatusLabel.Name := 'FDlssNrModelStatusLabel';
      FDlssNrModelStatusLabel.Caption := 'Checking weights...';
      FDlssNrModelStatusLabel.Parent := FOsFakeSec;
      FDlssNrModelStatusLabel.Visible := False;
      StdLbl(FDlssNrModelStatusLabel);
    end;

    if FDlssNrInt4CheckBox = nil then
    begin
      FDlssNrInt4CheckBox := TCheckBox.Create(FForm);
      FDlssNrInt4CheckBox.Name := 'FDlssNrInt4CheckBox';
      FDlssNrInt4CheckBox.Caption := 'Int4 Mixed Precision';
      FDlssNrInt4CheckBox.Hint := 'Enable Int4 quantization for lower VRAM and higher throughput';
      FDlssNrInt4CheckBox.ShowHint := True;
      FDlssNrInt4CheckBox.Parent := FOsFakeSec;
      FDlssNrInt4CheckBox.Visible := False;
      FDlssNrInt4CheckBox.OnChange := @DlssNrControlChange;
      DarkCheck(FDlssNrInt4CheckBox);
      FDlssNrInt4Toggle := PlaceOsToggle(FDlssNrInt4CheckBox, FOsFakeSec);
      FDlssNrInt4Toggle.Visible := False;
    end;

    if FDlssNrRenoDxCheckBox = nil then
    begin
      FDlssNrRenoDxCheckBox := TCheckBox.Create(FForm);
      FDlssNrRenoDxCheckBox.Name := 'FDlssNrRenoDxCheckBox';
      FDlssNrRenoDxCheckBox.Caption := 'RenoDX Color Style';
      FDlssNrRenoDxCheckBox.Hint := 'Apply HDR color space handling tuned for RenoDX shaders';
      FDlssNrRenoDxCheckBox.ShowHint := True;
      FDlssNrRenoDxCheckBox.Parent := FOsFakeSec;
      FDlssNrRenoDxCheckBox.Visible := False;
      FDlssNrRenoDxCheckBox.OnChange := @DlssNrControlChange;
      DarkCheck(FDlssNrRenoDxCheckBox);
      FDlssNrRenoDxToggle := PlaceOsToggle(FDlssNrRenoDxCheckBox, FOsFakeSec);
      FDlssNrRenoDxToggle.Visible := False;
    end;

    if FDlssNrPreprocessCheckBox = nil then
    begin
      FDlssNrPreprocessCheckBox := TCheckBox.Create(FForm);
      FDlssNrPreprocessCheckBox.Name := 'FDlssNrPreprocessCheckBox';
      FDlssNrPreprocessCheckBox.Caption := 'Preprocess Auto-exposure';
      FDlssNrPreprocessCheckBox.Hint := 'Auto-exposure preprocessing before neural reconstruction';
      FDlssNrPreprocessCheckBox.ShowHint := True;
      FDlssNrPreprocessCheckBox.Parent := FOsFakeSec;
      FDlssNrPreprocessCheckBox.Visible := False;
      FDlssNrPreprocessCheckBox.OnChange := @DlssNrControlChange;
      DarkCheck(FDlssNrPreprocessCheckBox);
      FDlssNrPreprocessToggle := PlaceOsToggle(FDlssNrPreprocessCheckBox, FOsFakeSec);
      FDlssNrPreprocessToggle.Visible := False;
    end;

    if FDlssNrRunBeforeSrCheckBox = nil then
    begin
      FDlssNrRunBeforeSrCheckBox := TCheckBox.Create(FForm);
      FDlssNrRunBeforeSrCheckBox.Name := 'FDlssNrRunBeforeSrCheckBox';
      FDlssNrRunBeforeSrCheckBox.Caption := 'Run before SR';
      FDlssNrRunBeforeSrCheckBox.Hint := 'Execute DLSS-NR denoising pass before spatial super-resolution';
      FDlssNrRunBeforeSrCheckBox.ShowHint := True;
      FDlssNrRunBeforeSrCheckBox.Parent := FOsFakeSec;
      FDlssNrRunBeforeSrCheckBox.Visible := False;
      FDlssNrRunBeforeSrCheckBox.OnChange := @DlssNrControlChange;
      DarkCheck(FDlssNrRunBeforeSrCheckBox);
      FDlssNrRunBeforeSrToggle := PlaceOsToggle(FDlssNrRunBeforeSrCheckBox, FOsFakeSec);
      FDlssNrRunBeforeSrToggle.Visible := False;
    end;

    if FDlssNrAdvancedBtn = nil then
    begin
      FDlssNrAdvancedBtn := TBitBtn.Create(FForm);
      FDlssNrAdvancedBtn.Name := 'FDlssNrAdvancedBtn';
      FDlssNrAdvancedBtn.Caption := '⚙ Advanced Settings...';
      FDlssNrAdvancedBtn.Hint := 'Advanced DLSS-NR pipeline parameters (route, color style, filters)';
      FDlssNrAdvancedBtn.ShowHint := True;
      FDlssNrAdvancedBtn.Parent := FOsFakeSec;
      FDlssNrAdvancedBtn.Visible := False;
      FDlssNrAdvancedBtn.OnClick := @DlssNrAdvancedBtnClick;
      StyleBitBtnTheme(FDlssNrAdvancedBtn, IfThen(CurrentTheme = tmLight, LightTextColor, clWhite), FOsFakeSec.Color);
    end;

    // Hide legacy controls
    menuscaleTrackBar.Visible := False;
    menuscalevalueLabel.Visible := False;
    if Assigned(menuLabel) then
      menuLabel.Visible := False;
    if Assigned(menuscaleComboBox) then
      menuscaleComboBox.Visible := False;
    mark1Label.Visible := False;
    mark2Label.Visible := False;
    mark3Label.Visible := False;

    // Reparent FakeNVAPI controls → FOsFakeSec
    forcereflexCheckBox.AnchorSideLeft.Control   := nil; forcereflexCheckBox.AnchorSideTop.Control    := nil;
    forcereflexCheckBox.AnchorSideRight.Control  := nil; forcereflexCheckBox.AnchorSideBottom.Control := nil;
    forcereflexCheckBox.Anchors := [akLeft, akTop]; forcereflexCheckBox.Top := 45;
    forcereflexCheckBox.Parent  := FOsFakeSec;
    if FForceReflexToggle = nil then
      FForceReflexToggle := PlaceOsToggle(forcereflexCheckBox, FOsFakeSec);

    reflexComboBox.AnchorSideLeft.Control   := nil; reflexComboBox.AnchorSideTop.Control    := nil;
    reflexComboBox.AnchorSideRight.Control  := nil; reflexComboBox.AnchorSideBottom.Control := nil;
    reflexComboBox.Anchors := [akLeft, akTop]; reflexComboBox.Top := 70;
    reflexComboBox.Parent  := FOsFakeSec;

    forcelatencyflexCheckBox.AnchorSideLeft.Control   := nil; forcelatencyflexCheckBox.AnchorSideTop.Control    := nil;
    forcelatencyflexCheckBox.AnchorSideRight.Control  := nil; forcelatencyflexCheckBox.AnchorSideBottom.Control := nil;
    forcelatencyflexCheckBox.Anchors := [akLeft, akTop]; forcelatencyflexCheckBox.Top := 115;
    forcelatencyflexCheckBox.Parent  := FOsFakeSec;
    if FForceLatencyFlexToggle = nil then
      FForceLatencyFlexToggle := PlaceOsToggle(forcelatencyflexCheckBox, FOsFakeSec);

    latencyflexComboBox.AnchorSideLeft.Control   := nil; latencyflexComboBox.AnchorSideTop.Control    := nil;
    latencyflexComboBox.AnchorSideRight.Control  := nil; latencyflexComboBox.AnchorSideBottom.Control := nil;
    latencyflexComboBox.Anchors := [akLeft, akTop]; latencyflexComboBox.Top := 140;
    latencyflexComboBox.Parent  := FOsFakeSec;

    overrideCheckBox.AnchorSideLeft.Control   := nil; overrideCheckBox.AnchorSideTop.Control    := nil;
    overrideCheckBox.AnchorSideRight.Control  := nil; overrideCheckBox.AnchorSideBottom.Control := nil;
    overrideCheckBox.Anchors := [akLeft, akTop]; overrideCheckBox.Top := 190;
    overrideCheckBox.Parent  := FOsFakeSec;
    overrideCheckBox.Visible := False;

    tracelogCheckBox.AnchorSideLeft.Control   := nil; tracelogCheckBox.AnchorSideTop.Control    := nil;
    tracelogCheckBox.AnchorSideRight.Control  := nil; tracelogCheckBox.AnchorSideBottom.Control := nil;
    tracelogCheckBox.Anchors := [akLeft, akTop]; tracelogCheckBox.Top := 235;
    tracelogCheckBox.Parent  := FOsFakeSec;
    tracelogCheckBox.Visible := False;

    // DLL & Options section
    StdLbl(filenameLabel);
    StdLbl(loglevelLabel);
    DarkCombo(filenameComboBox);
    if Assigned(gpudriverLabel) then
      StdLbl(gpudriverLabel);
    if Assigned(gpudriverComboBox) then
      DarkCombo(gpudriverComboBox);
    DarkCheck(spoofCheckBox);
    DarkCheck(emufp8CheckBox);
    DarkCheck(forceFsr4Int8CheckBox);
    forceFsr4Int8CheckBox.Hint := 'Force FSR4-i8' + LineEnding + 'Force INT8 model on unsupported GPUs';
    forceFsr4Int8CheckBox.ShowHint := True;
    forceFsr4Int8CheckBox.Visible := False;
    DarkCheck(optipatcherCheckBox);
    StdLbl(fsrversionLabel);
    DarkCombo(fsrversionComboBox);
    StdLbl(preferredUpscalerLabel);
    DarkCombo(preferredUpscalerComboBox);
    if Assigned(FHelixsrSharpenerLabel) then StdLbl(FHelixsrSharpenerLabel);
    if Assigned(FHelixsrSharpenerComboBox) then DarkCombo(FHelixsrSharpenerComboBox);
    if Assigned(FHelixsrSharpnessLabel) then StdLbl(FHelixsrSharpnessLabel);
    if Assigned(FHelixsrWaveSizeLabel) then StdLbl(FHelixsrWaveSizeLabel);
    if Assigned(FHelixsrWaveSizeComboBox) then DarkCombo(FHelixsrWaveSizeComboBox);
    if Assigned(FHelixsrNetworkResolutionLabel) then StdLbl(FHelixsrNetworkResolutionLabel);
    if Assigned(FHelixsrNetworkResolutionComboBox) then DarkCombo(FHelixsrNetworkResolutionComboBox);
    if Assigned(FHelixsrInt8Label) then StdLbl(FHelixsrInt8Label);
    if Assigned(FHelixsrInt8ComboBox) then DarkCombo(FHelixsrInt8ComboBox);
    if Assigned(FHelixsrFgPresetLabel) then StdLbl(FHelixsrFgPresetLabel);
    if Assigned(FHelixsrFgPresetComboBox) then DarkCombo(FHelixsrFgPresetComboBox);
    if Assigned(FHelixsrDeepReuseLabel) then StdLbl(FHelixsrDeepReuseLabel);
    if Assigned(FHelixsrDeepReuseComboBox) then DarkCombo(FHelixsrDeepReuseComboBox);
    if Assigned(fgInputLabel) then
    begin
      StdLbl(fgInputLabel);
    end;
    if Assigned(fgInputComboBox) then
    begin
      DarkCombo(fgInputComboBox);
    end;
    if Assigned(fgOutputLabel) then
    begin
      StdLbl(fgOutputLabel);
    end;
    if Assigned(fgOutputComboBox) then
    begin
      DarkCombo(fgOutputComboBox);
    end;
    UpdateFrameGenOptionsUI;
    DarkLbl(patcherlistLabel, BLUELK); patcherlistLabel.Transparent := True;
    // In-Game Menu section
    StdLbl(menuLabel);
    menuscalevalueLabel.Font.Color := RGBToColor(48, 190, 240);
    menuscalevalueLabel.Font.Style := [fsBold];
    menuscaleTrackBar.TickStyle    := tsNone;
    menuLabel.Transparent          := True;
    menuscalevalueLabel.Transparent := True;
    DarkLbl(mark1Label,          GRAY); mark1Label.Transparent := True;
    DarkLbl(mark2Label,          GRAY); mark2Label.Transparent := True;
    DarkLbl(mark3Label,          GRAY); mark3Label.Transparent := True;
    StdLbl(shortcutkeyLabel);
    if Assigned(dlssenablerToggleLabel) then
      StdLbl(dlssenablerToggleLabel);
    if Assigned(FMainDlssNrToggleLabel) then
      StdLbl(FMainDlssNrToggleLabel);
    if Assigned(FDlssNrPassesLabel) then
      StdLbl(FDlssNrPassesLabel);
    DarkCombo(shortcutkeyComboBox);
    // FakeNVAPI section
    DarkCheck(forcereflexCheckBox);
    DarkCheck(overrideCheckBox);
    DarkCheck(forcelatencyflexCheckBox);
    DarkCheck(tracelogCheckBox);
    DarkCombo(reflexComboBox);
    DarkCombo(latencyflexComboBox);

    // ── Card 1b: Compact Build Bar (OptiScaler method only) ───────────────
    FOsBuildCard := TPanel.Create(FForm);
    FOsBuildCard.Parent := FOsBgPanel;
    FOsBuildCard.BevelOuter := bvNone;
    FOsBuildCard.Caption := '';
    FOsBuildCard.Color := DARK_CARD_BG;
    FOsBuildCard.OnPaint := @SubCardPaint;
    FOsBuildCard.Visible := False;

    FOsBuildLbl := TLabel.Create(FForm);
    FOsBuildLbl.Parent := FOsBuildCard;
    FOsBuildLbl.Caption := 'Build';
    FOsBuildLbl.Font.Name := UI_FONT_FAMILY;
    FOsBuildLbl.Font.Size := 9;
    FOsBuildLbl.Font.Style := [fsBold];
    FOsBuildLbl.Font.Color := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
    FOsBuildLbl.AutoSize := True;
    FOsBuildLbl.Transparent := True;

    // ── Card 2: Software Status (hidden; kept allocated for compatibility) ─
    MakeCard(FOsStatusCard, 'Software Status');
    FOsStatusCard.Visible := False;

    optversionComboBox.Parent  := FOsBuildCard;
    optversionComboBox.Anchors := [akLeft, akTop];
    optversionComboBox.Visible := True;
    DarkCombo(optversionComboBox);

    if unmanagedIniCheckBox = nil then
    begin
      unmanagedIniCheckBox := TCheckBox.Create(FForm);
      unmanagedIniCheckBox.Name := 'unmanagedIniCheckBox';
      unmanagedIniCheckBox.Caption := 'In-game menu configuration only';
      unmanagedIniCheckBox.Hint := 'Do not overwrite OptiScaler.ini from Goverlay (configure in-game instead)';
      unmanagedIniCheckBox.ShowHint := True;
      unmanagedIniCheckBox.Anchors := [akLeft, akTop];
      unmanagedIniCheckBox.Parent := FOsBuildCard;
      unmanagedIniCheckBox.OnChange := @UnmanagedIniToggleChange;
    end;
    DarkCheck(unmanagedIniCheckBox);
    unmanagedIniCheckBox.Visible := False;
    if FUnmanagedIniToggle = nil then
    begin
      FUnmanagedIniToggle := PlaceOsToggle(unmanagedIniCheckBox, FOsBuildCard);
      FUnmanagedIniToggle.Hint := 'Do not overwrite OptiScaler.ini from Goverlay (configure in-game instead)';
      FUnmanagedIniToggle.ShowHint := True;
      FUnmanagedIniToggle.Visible := False;
    end;

    if FOsCustomInfoLbl = nil then
    begin
      FOsCustomInfoLbl := TLabel.Create(FForm);
      FOsCustomInfoLbl.Parent := FOsBuildCard;
      FOsCustomInfoLbl.Caption := '* Missing companion libraries inherited from stable cache';
      FOsCustomInfoLbl.Font.Color := $888888;
      FOsCustomInfoLbl.Font.Size := 8;
      FOsCustomInfoLbl.AutoSize := True;
      FOsCustomInfoLbl.Transparent := True;
      FOsCustomInfoLbl.Visible := False;
    end;

    updateBitBtn.Parent      := FOsBuildCard;
    updateBitBtn.Anchors     := [akLeft, akTop];
    updateBitBtn.Visible     := True;
    updateBitBtn.Caption     := 'Update';
    updateBitBtn.Font.Color  := clWhite;
    updateBitBtn.Font.Size   := 9;
    updateBitBtn.Font.Style  := [fsBold];
    updateBitBtn.Glyph.Clear;
    updateBitBtn.Images      := nil;
    IconPath := GetAppBaseDir + 'data/icons/buttons/24x24/download.png';
    if FileExists(IconPath) then
    begin
      Png := TPortableNetworkGraphic.Create;
      try
        Png.LoadFromFile(IconPath);
        updateBitBtn.Glyph.Assign(Png);
      finally
        Png.Free;
      end;
    end;
    updateBitBtn.Layout  := blGlyphLeft;
    updateBitBtn.Spacing := 6;

    checkupdBitBtn.Parent    := FOsBuildCard;
    checkupdBitBtn.Anchors   := [akLeft, akTop];
    checkupdBitBtn.Visible   := True;
    checkupdBitBtn.Font.Color := clWhite;
    checkupdBitBtn.Font.Size := 9;
    checkupdBitBtn.Layout    := blGlyphLeft;
    checkupdBitBtn.Spacing   := 6;

    updateProgressBar.Parent  := FOsBuildCard;
    updateProgressBar.Anchors := [akLeft, akTop];
    updateProgressBar.Visible := False;   // shown only during update
    updatestatusLabel.Parent  := FOsBuildCard;
    updatestatusLabel.Anchors := [akLeft, akTop];
    updatestatusLabel.Visible := False;   // shown only during update
    DarkLbl(updatestatusLabel, $AAAAAA);
    updatestatusLabel.Transparent := True;

    // Build dot + name + version rows for each library
    for i := 0 to 5 do
    begin
      Dot := TShape.Create(FForm);
      Dot.Parent      := FOsStatusCard;
      Dot.Shape       := stEllipse;
      Dot.Brush.Color := $00888888;
      Dot.Pen.Style   := psClear;
      FOsStatDots[i]  := Dot;

      NLbl := TLabel.Create(FForm);
      NLbl.Parent      := FOsStatusCard;
      NLbl.Caption     := STAT_NAMES[i];
      NLbl.Font.Name   := UI_FONT_FAMILY;
      NLbl.Font.Color  := IfThen(CurrentTheme = tmLight, LightTextColor, clWhite);
      NLbl.Font.Style  := [fsBold];
      NLbl.Font.Size   := 9;
      NLbl.AutoSize    := True;
      NLbl.Transparent := True;
      FOsStatNameLbls[i] := NLbl;

      VLbl := TLabel.Create(FForm);
      VLbl.Parent      := FOsStatusCard;
      VLbl.Caption     := '—';
      VLbl.Font.Name   := UI_FONT_FAMILY;
      VLbl.Font.Color  := CYAN_VER;
      VLbl.Font.Style  := [];
      VLbl.Font.Size   := 9;
      VLbl.AutoSize    := True;
      VLbl.Transparent := True;
      FOsStatVerLbls[i] := VLbl;
    end;

    // License button — shown only in HelixSR options card header
    FOsHelixLicenseBtn := TBitBtn.Create(FForm);
    FOsHelixLicenseBtn.Parent  := FOsFakeSec;
    FOsHelixLicenseBtn.Name    := 'helixsrLicenseBtn';
    FOsHelixLicenseBtn.Caption := 'View License';
    FOsHelixLicenseBtn.Font.Size := 8;
    FOsHelixLicenseBtn.Font.Style := [fsBold];
    FOsHelixLicenseBtn.Cursor  := crHandPoint;
    FOsHelixLicenseBtn.Visible := False;
    FOsHelixLicenseBtn.OnClick := @HelixLicenseBtnClick;

    FDlssNrModelDllBrowseBtn := TBitBtn.Create(FForm);
    FDlssNrModelDllBrowseBtn.Name := 'FDlssNrModelDllBrowseBtn';
    FDlssNrModelDllBrowseBtn.Caption := 'Select nvngx_dlssnr.dll...';
    FDlssNrModelDllBrowseBtn.Parent := FOsFakeSec;
    FDlssNrModelDllBrowseBtn.Font.Size := 8;
    FDlssNrModelDllBrowseBtn.Font.Style := [fsBold];
    FDlssNrModelDllBrowseBtn.Cursor := crHandPoint;
    FDlssNrModelDllBrowseBtn.ShowHint := True;
    FDlssNrModelDllBrowseBtn.Visible := False;
    FDlssNrModelDllBrowseBtn.OnClick := @DlssNrModelDllBrowseClick;

    RefreshOsStatusDots;
  end;
end;

procedure TOptiScalerTabHelper.PopulateFsrVersionComboBox;
var
  Combo: TComboBox;
  SR: TSearchRec;
  BasePath, PrevText, Tmp, DirName: string;
  Versions: TStringList;
  I, J, Idx: Integer;

  function NormalizeChar(C: Char): Char;
  begin
    if (C >= 'a') and (C <= 'z') then
      Result := Chr(Ord(C) - 32)
    else
      Result := C;
  end;

  function CompareVersionDesc(const A, B: string): Integer;
  var
    IA, IB, LA, LB, NA, NB: Integer;
    CA, CB: Char;
  begin
    IA := 1;
    IB := 1;
    while (IA <= Length(A)) and (IB <= Length(B)) do
    begin
      if (A[IA] >= '0') and (A[IA] <= '9') and (B[IB] >= '0') and (B[IB] <= '9') then
      begin
        LA := IA;
        while (LA <= Length(A)) and (A[LA] >= '0') and (A[LA] <= '9') do
          Inc(LA);
        LB := IB;
        while (LB <= Length(B)) and (B[LB] >= '0') and (B[LB] <= '9') do
          Inc(LB);
        NA := StrToIntDef(Copy(A, IA, LA - IA), 0);
        NB := StrToIntDef(Copy(B, IB, LB - IB), 0);
        if NA <> NB then
        begin
          if NA > NB then Result := -1 else Result := 1;
          Exit;
        end;
        IA := LA;
        IB := LB;
      end
      else
      begin
        CA := NormalizeChar(A[IA]);
        CB := NormalizeChar(B[IB]);
        if CA <> CB then
        begin
          if CA > CB then Result := -1 else Result := 1;
          Exit;
        end;
        Inc(IA);
        Inc(IB);
      end;
    end;
    if IA <= Length(A) then
      Result := -1
    else if IB <= Length(B) then
      Result := 1
    else
      Result := 0;
  end;

begin
  if (FForm = nil) or (FForm.fsrversionComboBox = nil) then
    Exit;

  Combo := FForm.fsrversionComboBox;
  if Combo.ItemIndex >= 0 then
    PrevText := Combo.Items[Combo.ItemIndex]
  else
    PrevText := Combo.Text;

  Versions := TStringList.Create;
  try
    BasePath := IncludeTrailingPathDelimiter(GetFSR4BasePath);
    if DirectoryExists(BasePath) and (FindFirst(BasePath + '*', faDirectory, SR) = 0) then
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and ((SR.Attr and faDirectory) <> 0) then
        begin
          DirName := SR.Name;
          if not (SameText(DirName, 'Latest') or SameText(DirName, 'FSR4_LATEST') or
                  SameText(DirName, 'FSR4_INT8')) and
             HasDllFilesInDir(BasePath + DirName) then
            Versions.Add(DirName);
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;

    for I := 1 to Versions.Count - 1 do
    begin
      Tmp := Versions[I];
      J := I - 1;
      while (J >= 0) and (CompareVersionDesc(Tmp, Versions[J]) < 0) do
      begin
        Versions[J + 1] := Versions[J];
        Dec(J);
      end;
      Versions[J + 1] := Tmp;
    end;

    Combo.Items.BeginUpdate;
    try
      Combo.Items.Clear;
      Combo.Items.Add('Latest');
      for I := 0 to Versions.Count - 1 do
        Combo.Items.Add(Versions[I]);
    finally
      Combo.Items.EndUpdate;
    end;
  finally
    Versions.Free;
  end;

  Idx := -1;
  if PrevText <> '' then
    Idx := Combo.Items.IndexOf(PrevText);
  if Idx < 0 then
    Idx := 0;
  Combo.ItemIndex := Idx;
end;

procedure TOptiScalerTabHelper.RefreshOsStatusDots;
const
  CLR_OK     = $0044BB44;   // green — library found
  CLR_NONE   = $00666666;   // gray  — not installed
  CYAN_VER   = $00F0BE30; // cyan — version with no pending update
  CLR_UPDATE = $0044AAFF;   // blue highlight — update available
var
  i: Integer;
  Ver, NewTag, VerCaption: string;
  DlssV, FsrV, XessV: string;
  HasAnyUpscaler: Boolean;
  IsDlssEnablerActive, IsHelixSrActive, IsDlssNrActive: Boolean;
  HelixDir: string;
  HelixVars: TStringList;
  Arch: TRDNAArchitecture;
begin
  with FForm do
  begin
    if not Assigned(FOsStatDots[0]) then Exit;

    IsDlssEnablerActive := Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked;
    IsHelixSrActive := Assigned(helixsrRadioButton) and helixsrRadioButton.Checked;
    IsDlssNrActive := Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked;

    if Assigned(FOsHelixLicenseBtn) then
      FOsHelixLicenseBtn.Visible := IsHelixSrActive;

    for i := 0 to 5 do
    begin
      FOsStatVerLbls[i].Transparent := True;
      case i of
        0: // OptiScaler
          begin
            Ver := optlabel1.Caption;
            VerCaption := IfThen(Ver <> '', Ver, '—');

            if (not IsDlssEnablerActive) and (not IsDlssNrActive) and optLabel2.Visible and (optLabel2.Caption <> '') then
            begin
              // The update notice stores the bare tag in Hint; its caption is
              // a sentence and must not be taken apart to recover the tag.
              NewTag := optLabel2.Hint;
              if NewTag <> '' then
              begin
                VerCaption := VerCaption + ' → ' + NewTag;
                FOsStatVerLbls[0].Caption    := VerCaption;
                FOsStatVerLbls[0].Font.Color := CLR_UPDATE;
                FOsStatDots[0].Brush.Color   := CLR_OK;
                Continue;
              end;
            end;

            FOsStatVerLbls[0].Caption    := VerCaption;
            FOsStatVerLbls[0].Font.Color := CYAN_VER;
            if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
              FOsStatDots[0].Brush.Color := CLR_OK
            else
              FOsStatDots[0].Brush.Color := CLR_NONE;
          end;

        1: // DLSS / FSR / XeSS
          begin
            DlssV := dlssLabel1.Caption;
            FsrV  := fsrLabel1.Caption;
            XessV := xessLabel1.Caption;

            if (DlssV = '') or (DlssV = '--') then DlssV := '—';
            if (FsrV  = '') or (FsrV  = '--') then FsrV  := '—';
            if (XessV = '') or (XessV = '--') then XessV := '—';

            VerCaption := DlssV + ' / ' + FsrV + ' / ' + XessV;
            FOsStatVerLbls[1].Caption    := VerCaption;
            FOsStatVerLbls[1].Font.Color := CYAN_VER;

            HasAnyUpscaler := (DlssV <> '—') or (FsrV <> '—') or (XessV <> '—');
            if HasAnyUpscaler then
              FOsStatDots[1].Brush.Color := CLR_OK
            else
              FOsStatDots[1].Brush.Color := CLR_NONE;
          end;

        2: // DLSS Enabler, HelixSR, or DLSS-NR
          begin
            if IsDlssNrActive then
            begin
              FOsStatNameLbls[2].Caption := 'DLSS-NR';
              Arch := DetectRDNAArchitecture;
              if Assigned(FDlssNrArchComboBox) then
              begin
                if FDlssNrArchComboBox.ItemIndex = 1 then Arch := rdna4
                else if FDlssNrArchComboBox.ItemIndex = 2 then Arch := rdna3;
              end;
              Ver := GetDlssNrVersion(RDNAArchitectureToString(Arch));
              VerCaption := IfThen(Ver <> '', Ver, '—');
              FOsStatVerLbls[2].Caption    := VerCaption;
              FOsStatVerLbls[2].Font.Color := CYAN_VER;
              if IsDlssNrModelReady then
                FOsStatDots[2].Brush.Color := CLR_OK
              else if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
                FOsStatDots[2].Brush.Color := RGBToColor(230, 160, 40)
              else
                FOsStatDots[2].Brush.Color := CLR_NONE;

              if optLabel2.Visible and (optLabel2.Caption <> '') then
              begin
                NewTag := optLabel2.Hint;
                if NewTag <> '' then
                begin
                  VerCaption := VerCaption + ' → ' + NewTag;
                  FOsStatVerLbls[2].Caption    := VerCaption;
                  FOsStatVerLbls[2].Font.Color := CLR_UPDATE;
                  FOsStatDots[2].Brush.Color   := CLR_UPDATE;
                end;
              end;
            end
            else if IsHelixSrActive then
            begin
              FOsStatNameLbls[2].Caption := 'HelixSR';
              HelixDir := GetBGModOriginalHelixSRPath;
              Ver := '';
              if FileExists(IncludeTrailingPathDelimiter(HelixDir) + 'goverlay.vars') then
              begin
                HelixVars := TStringList.Create;
                try
                  HelixVars.LoadFromFile(IncludeTrailingPathDelimiter(HelixDir) + 'goverlay.vars');
                  Ver := HelixVars.Values['OPTISCALER_HELIXSR_VERSION'];
                finally
                  HelixVars.Free;
                end;
              end;
              if (Ver = '') and (FileExists(IncludeTrailingPathDelimiter(HelixDir) + 'amd_fidelityfx_dx12.dll') or
                                 FileExists(GetHelixSRDx12DllPath(HelixDir)) or
                                 FileExists(IncludeTrailingPathDelimiter(HelixDir) + 'helixsr_setup.json')) then
                Ver := FALLBACK_HELIXSR_VERSION;

              VerCaption := IfThen(Ver <> '', Ver, '—');
              FOsStatVerLbls[2].Caption    := VerCaption;
              FOsStatVerLbls[2].Font.Color := CYAN_VER;
              if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
                FOsStatDots[2].Brush.Color := CLR_OK
              else
                FOsStatDots[2].Brush.Color := CLR_NONE;
            end
            else
            begin
              FOsStatNameLbls[2].Caption := 'DLSS Enabler';
              if not IsDlssEnablerActive then
              begin
                FOsStatVerLbls[2].Caption    := '--';
                FOsStatVerLbls[2].Font.Color := CYAN_VER;
                FOsStatDots[2].Brush.Color   := CLR_NONE;
              end
              else
              begin
                Ver := dlssEnablerVersionLabel.Caption;
                VerCaption := IfThen(Ver <> '', Ver, '—');

                if optLabel2.Visible and (optLabel2.Caption <> '') then
                begin
                  NewTag := optLabel2.Hint;
                  if NewTag <> '' then
                  begin
                    VerCaption := VerCaption + ' → ' + NewTag;
                    FOsStatVerLbls[2].Caption    := VerCaption;
                    FOsStatVerLbls[2].Font.Color := CLR_UPDATE;
                    FOsStatDots[2].Brush.Color   := CLR_OK;
                    Continue;
                  end;
                end;

                FOsStatVerLbls[2].Caption    := VerCaption;
                FOsStatVerLbls[2].Font.Color := CYAN_VER;
                if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
                  FOsStatDots[2].Brush.Color := CLR_OK
                else
                  FOsStatDots[2].Brush.Color := CLR_NONE;
              end;
            end;
          end;

        3: // FakeNVAPI
          begin
            Ver := fakenvapi1.Caption;
            VerCaption := IfThen(Ver <> '', Ver, '—');
            FOsStatVerLbls[3].Caption    := VerCaption;
            FOsStatVerLbls[3].Font.Color := CYAN_VER;
            if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
              FOsStatDots[3].Brush.Color := CLR_OK
            else
              FOsStatDots[3].Brush.Color := CLR_NONE;
          end;

        4: // Streamline SDK
          begin
            if Assigned(streamlineVersionLabel) then
              Ver := streamlineVersionLabel.Caption
            else
              Ver := '';
            VerCaption := IfThen(Ver <> '', Ver, '—');
            FOsStatVerLbls[4].Caption    := VerCaption;
            FOsStatVerLbls[4].Font.Color := CYAN_VER;
            if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
              FOsStatDots[4].Brush.Color := CLR_OK
            else
              FOsStatDots[4].Brush.Color := CLR_NONE;
          end;

        5: // OptiPatcher
          begin
            Ver := optipatcherLabel1.Caption;
            VerCaption := IfThen(Ver <> '', Ver, '—');
            FOsStatVerLbls[5].Caption    := VerCaption;
            FOsStatVerLbls[5].Font.Color := CYAN_VER;
            if (Ver <> '') and (Ver <> '—') and (Ver <> '--') then
              FOsStatDots[5].Brush.Color := CLR_OK
            else
              FOsStatDots[5].Brush.Color := CLR_NONE;
          end;
      end;
    end;

    if Assigned(FOsHelixLicenseBtn) and IsHelixSrActive then
    begin
      FOsStatVerLbls[2].AdjustSize;
      FOsHelixLicenseBtn.Left := FOsStatVerLbls[2].Left + FOsStatVerLbls[2].Width + 8;
      FOsHelixLicenseBtn.Top  := FOsStatVerLbls[2].Top + (FOsStatVerLbls[2].Height - FOsHelixLicenseBtn.Height) div 2;
    end;

    if Assigned(FDlssNrModelDllBrowseBtn) and IsDlssNrActive then
    begin
      FOsStatVerLbls[2].AdjustSize;
      FDlssNrModelDllBrowseBtn.Left := FOsStatVerLbls[2].Left + FOsStatVerLbls[2].Width + 8;
      FDlssNrModelDllBrowseBtn.Top  := FOsStatVerLbls[2].Top + (FOsStatVerLbls[2].Height - FDlssNrModelDllBrowseBtn.Height) div 2;
    end;

    ReflowOptiScalerTabNew(0);
  end;
end;

procedure TOptiScalerTabHelper.ReflowOptiScalerTabNew(AContentW: Integer);
const
  MARGIN  = 4;    // outer margin inside scroll box
  GAP     = 6;    // gap between cards
  HDR     = 34;   // accent bar (3) + title area (31)
  PAD     = 14;   // inner horizontal padding
  GPU_GH  = 98;   // 36 header + 82 card + 14 bottom
  GPU_H   = HDR + GPU_GH;    // 132
  DOT_SZ    = 10;
  ROW_H     = 26;   // standard row height
  STAT_ROWS = 3;    // 3 rows × 2 columns
  CB_H      = 26;   // combo height
  BTN_H     = 32;   // update buttons height
  PB_H      = 16;   // progress bar height
  BOX_TOP = 6;
  IMARGIN = 4;
  IGAP    = 6;
var
  W, CW, CardW, CardTop, Y, Row, DotY, TotalH, ItemW, LogoW: Integer;
  StatH, BannerH, TopOffset, BuildH: Integer;
  IsCustom, IsUnmanaged, ShowBuildBar, HasBuildRow2: Boolean;
  IsHelixSrActive, IsDlssNrActive: Boolean;
  IsNoneActive: Boolean;
  IsNativeDlss: Boolean;
  MesaW, NvW: Integer;
  ColX, MaxNameW: array[0..1] of Integer;
  ColW, i, Col, RowIdx: Integer;
  InnerW, SubCardW, OptH, BoxH, MinOptH: Integer;
  OptW, FakeW, HalfW, ColM, X1, X2, X3, X4, X5, Y0: Integer;
  ComboW, CheckW, PB_W: Integer;
  SliderW, TotalW, StartX: Integer;
  TBarMargin, TrackL: Integer;
  LogoH, LogoW_None, LogoW_Opti, LogoW_De, LogoW_Helix, LogoW_DlssNr: Integer;
  GroupW_None, GroupW_Opti, GroupW_De, GroupW_Helix, GroupW_DlssNr, TotalGroupW, GapBetween, SlotW: Integer;
begin
  with FForm do
  begin
    if not Assigned(FOsScrollBox) then Exit;

    W := FOsScrollBox.ClientWidth;
    if AContentW > 100 then
      W := AContentW
    else if W < 500 then
      W := 500;

    CW := W - 2 * MARGIN;
    if CW < 100 then Exit;
    FLastReflowW := W;

    if Assigned(FOsBgPanel) then
    begin
      FOsBgPanel.DisableAutoSizing;
      {$IFDEF LCLqt6}
      if FOsBgPanel.HandleAllocated then
        QWidget_setUpdatesEnabled(TQtWidget(FOsBgPanel.Handle).Widget, False);
      {$ENDIF}
    end;
    try

    TotalH := FOsScrollBox.ClientHeight;
    if TotalH < 400 then
    begin
      if Assigned(optiscalerTabSheet) and (optiscalerTabSheet.ClientHeight > 150) then
        TotalH := optiscalerTabSheet.ClientHeight
      else if Assigned(FForm) and (FForm.ClientHeight > 150) then
        TotalH := FForm.ClientHeight - 35
      else
        TotalH := 648;
    end;

    IsCustom := Assigned(optversionComboBox) and (optversionComboBox.ItemIndex = 2);
    IsUnmanaged := IsCustom and Assigned(unmanagedIniCheckBox) and unmanagedIniCheckBox.Checked;
    IsHelixSrActive := Assigned(helixsrRadioButton) and helixsrRadioButton.Checked;
    IsDlssNrActive := Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked;
    IsNoneActive := Assigned(noneUpscalerRadioButton) and noneUpscalerRadioButton.Checked;
    ShowBuildBar := Assigned(optiscalerRadioButton) and optiscalerRadioButton.Checked;

    // Software Status card hidden across all modes; versions live on Home tab.
    StatH := 0;
    if Assigned(FOsStatusCard) then
      FOsStatusCard.Visible := False;

    HasBuildRow2 := ShowBuildBar and (IsCustom or (Assigned(updateProgressBar) and updateProgressBar.Visible));
    if ShowBuildBar then
      BuildH := IfThen(HasBuildRow2, 68, 46)
    else
      BuildH := 0;

    MinOptH := 295;
    if IsNoneActive then
      MinOptH := 84
    else if IsHelixSrActive then
      MinOptH := 325
    else if IsDlssNrActive then
      MinOptH := 354;

    if Assigned(FOptiMissingBanner) and FOptiMissingBanner.Visible then
    begin
      BannerH := 72 + GAP;
      FOptiMissingBanner.SetBounds(MARGIN, MARGIN, CW, 72);
      FOptiMissingBanner.BringToFront;
    end
    else if Assigned(FDlssNrMissingBanner) and FDlssNrMissingBanner.Visible then
    begin
      BannerH := 72 + GAP;
      FDlssNrMissingBanner.SetBounds(MARGIN, MARGIN, CW, 72);
      FDlssNrMissingBanner.BringToFront;
    end
    else
      BannerH := 0;
    TopOffset := MARGIN + BannerH;

    Y := TopOffset + GPU_H + GAP;
    if ShowBuildBar then
      Y := Y + BuildH + GAP;

    if Y + MinOptH + MARGIN > TotalH then
    begin
      OptH := MinOptH;
      TotalH := Y + OptH + MARGIN;
    end
    else
      OptH := TotalH - MARGIN - Y;
    CardTop := TotalH;

    FOsBgPanel.SetBounds(0, 0, W, Max(FOsScrollBox.ClientHeight, TotalH));

    // ── Card 0: Upscaler Method (Full Width, 4 Selectable Cards + Header Toggle) ──
    if Assigned(FOsUpscalerCard) then
    begin
      FOsUpscalerCard.SetBounds(MARGIN, TopOffset, CW, GPU_H);

      if Assigned(FOsMethodToggle) then
      begin
        InnerW := FOsMethodToggle.GetOptimalWidth;
        if InnerW < 40 then InnerW := 44;
        FOsMethodToggle.SetBounds(CW - 16 - InnerW, 8, InnerW, 22);
      end;

      SlotW := Max(72, (CW - 32 - 10 * 3) div 4);
      for i := 0 to 3 do
        if Assigned(FOsMethodCards[i]) then
          FOsMethodCards[i].SetBounds(16 + i * (SlotW + 10), 36, SlotW, 82);

      if Assigned(optiscalerLogoImage) then
      begin
        CalcOpticalLogoSize(FOsLogoMetrics[0].ImgW, FOsLogoMetrics[0].ImgH,
          FOsLogoMetrics[0].ContentW, FOsLogoMetrics[0].ContentH,
          Max(32, SlotW - 16), 52, LogoW_Opti, LogoH);
        optiscalerLogoImage.SetBounds((SlotW - LogoW_Opti) div 2, (82 - LogoH) div 2, LogoW_Opti, LogoH);
      end;

      if Assigned(dlssEnablerLogoImage) then
      begin
        CalcOpticalLogoSize(FOsLogoMetrics[1].ImgW, FOsLogoMetrics[1].ImgH,
          FOsLogoMetrics[1].ContentW, FOsLogoMetrics[1].ContentH,
          Max(32, SlotW - 16), 52, LogoW_De, LogoH);
        dlssEnablerLogoImage.SetBounds((SlotW - LogoW_De) div 2, (82 - LogoH) div 2, LogoW_De, LogoH);
      end;

      if Assigned(helixsrLogoImage) then
      begin
        CalcOpticalLogoSize(FOsLogoMetrics[2].ImgW, FOsLogoMetrics[2].ImgH,
          FOsLogoMetrics[2].ContentW, FOsLogoMetrics[2].ContentH,
          Max(32, SlotW - 16), 52, LogoW_Helix, LogoH);
        helixsrLogoImage.SetBounds((SlotW - LogoW_Helix) div 2, (82 - LogoH) div 2, LogoW_Helix, LogoH);
      end;

      if Assigned(dlssnrLogoImage) then
      begin
        CalcOpticalLogoSize(FOsLogoMetrics[3].ImgW, FOsLogoMetrics[3].ImgH,
          FOsLogoMetrics[3].ContentW, FOsLogoMetrics[3].ContentH,
          Max(32, SlotW - 16), 52, LogoW_DlssNr, LogoH);
        dlssnrLogoImage.SetBounds((SlotW - LogoW_DlssNr) div 2, (82 - LogoH) div 2, LogoW_DlssNr, LogoH);
      end;

      for i := 0 to 3 do
        if Assigned(FOsMethodCards[i]) then
          FOsMethodCards[i].Invalidate;
    end;

    // ── Card 0b: Standalone GPU Driver Card (Hidden) ─────────────────────
    if Assigned(FOsGpuCard) then
      FOsGpuCard.Visible := False;

    // ── Card 1b: Compact Build Bar (OptiScaler method only) ───────────────
    if Assigned(FOsBuildCard) then
    begin
      if ShowBuildBar then
      begin
        FOsBuildCard.Visible := True;
        FOsBuildCard.SetBounds(MARGIN, TopOffset + GPU_H + GAP, CW, BuildH);

        if Assigned(FOsBuildLbl) then
        begin
          FOsBuildLbl.Visible := True;
          FOsBuildLbl.SetBounds(PAD, 14, 42, 18);
        end;

        CheckW := 104;
        ComboW := Min(280, Max(140, CW div 3));
        optversionComboBox.Visible := True;
        optversionComboBox.SetBounds(PAD + 46, 9, ComboW, 28);
        checkupdBitBtn.SetBounds(PAD + 46 + ComboW + 8, 9, CheckW, 28);
        updateBitBtn.SetBounds(PAD + 46 + ComboW + 8, 9, CheckW, 28);

        if Assigned(FUnmanagedIniToggle) then
        begin
          FUnmanagedIniToggle.Visible := IsCustom;
          ItemW := FUnmanagedIniToggle.GetOptimalWidth;
          if ItemW < 120 then ItemW := 180;
          X5 := Max(PAD + 46 + ComboW + 8 + CheckW + 16, CW - PAD - ItemW);
          FUnmanagedIniToggle.SetBounds(X5, 13, ItemW, 20);
        end;

        if Assigned(updateProgressBar) and updateProgressBar.Visible then
        begin
          PB_W := Min(320, Max(160, (CW - 2 * PAD) div 2));
          updateProgressBar.SetBounds(PAD, 43, PB_W, PB_H);
          updatestatusLabel.SetBounds(PAD + PB_W + 12, 43, (CW - 2 * PAD) - PB_W - 12, PB_H);
          if Assigned(FOsCustomInfoLbl) then
            FOsCustomInfoLbl.Visible := False;
        end
        else if IsCustom and Assigned(FOsCustomInfoLbl) then
        begin
          FOsCustomInfoLbl.Visible := True;
          FOsCustomInfoLbl.SetBounds(PAD + 46, 43, CW - PAD - (PAD + 46), 16);
        end
        else if Assigned(FOsCustomInfoLbl) then
          FOsCustomInfoLbl.Visible := False;
      end
      else
        FOsBuildCard.Visible := False;
    end;

    // ── Card 1: Options (4 Equal Columns: Main 25%, Spatial 25%, Temporal 25%, Reflex/Antilag 25%) ──
    FOsOptionsCard.SetBounds(MARGIN, Y, CW, OptH);

    if IsNoneActive then
    begin
      if Assigned(FOsDisabledNoticeLbl) then
      begin
        FOsDisabledNoticeLbl.Visible := True;
        FOsDisabledNoticeLbl.SetBounds(PAD, HDR + 14, CW - 2 * PAD, 20);
      end;
      if Assigned(FOsMainSec) then FOsMainSec.Visible := False;
      if Assigned(FOsSpatialSec) then FOsSpatialSec.Visible := False;
      if Assigned(FOsTemporalSec) then FOsTemporalSec.Visible := False;
      if Assigned(FOsFakeSec) then FOsFakeSec.Visible := False;
      if Assigned(FOsImgSec) then FOsImgSec.Visible := False;
    end
    else
    begin
      if Assigned(FOsDisabledNoticeLbl) then
        FOsDisabledNoticeLbl.Visible := False;
      if Assigned(FOsMainSec) then FOsMainSec.Visible := True;
      if Assigned(FOsSpatialSec) then FOsSpatialSec.Visible := True;
      if Assigned(FOsTemporalSec) then FOsTemporalSec.Visible := True;
      if Assigned(FOsFakeSec) then FOsFakeSec.Visible := True;
    end;

    InnerW := CW - 2 * IMARGIN;
    ColW   := (InnerW - 3 * IGAP) div 4;
    if ColW < 100 then ColW := 100;

    BoxH   := OptH - HDR - 12;
    if BoxH < 240 then BoxH := 240;

    X1 := IMARGIN;
    X2 := IMARGIN + ColW + IGAP;
    X3 := IMARGIN + 2 * (ColW + IGAP);
    X4 := IMARGIN + 3 * (ColW + IGAP);

    if Assigned(FOsMainSec) then
      FOsMainSec.SetBounds(X1, HDR + BOX_TOP, ColW, BoxH);
    if Assigned(FOsSpatialSec) then
      FOsSpatialSec.SetBounds(X2, HDR + BOX_TOP, ColW, BoxH);
    if Assigned(FOsTemporalSec) then
      FOsTemporalSec.SetBounds(X3, HDR + BOX_TOP, ColW, BoxH);
    if Assigned(FOsFakeSec) then
      FOsFakeSec.SetBounds(X4, HDR + BOX_TOP, InnerW - 3 * (ColW + IGAP), BoxH);

    if Assigned(FOsImgSec) then
      FOsImgSec.Visible := False;

    Y0 := 36;
    ComboW := ColW - 20;

    // Reflow Sub-card 1: Main
    if Assigned(FOsMainSec) then
    begin
      if Assigned(FOsMainLbl) then FOsMainLbl.SetBounds(10, 6, ColW - 20, 16);

      if Assigned(gpudriverLabel) then
      begin
        gpudriverLabel.Visible := True;
        gpudriverLabel.SetBounds(10, Y0, ColW - 20, 16);
      end;
      if Assigned(gpudriverComboBox) then
      begin
        gpudriverComboBox.Visible := True;
        gpudriverComboBox.SetBounds(10, Y0 + 22, ComboW, 26);
      end;

      filenameLabel.SetBounds(10, Y0 + 56, ColW - 20, 16);
      filenameComboBox.SetBounds(10, Y0 + 78, ComboW, 26);

      if Assigned(menuLabel) then
        menuLabel.Visible := False;
      if Assigned(menuscaleComboBox) then
        menuscaleComboBox.Visible := False;

      if Assigned(loglevelLabel) then
        loglevelLabel.Visible := False;
      if Assigned(loglevelComboBox) then
        loglevelComboBox.Visible := False;

      if Assigned(FOptiPatcherToggle) then
      begin
        FOptiPatcherToggle.Visible := True;
        FOptiPatcherToggle.SetBounds(10, Y0 + 116, FOptiPatcherToggle.GetOptimalWidth, 20);
        if Assigned(FOsPatcherListBtn) then
        begin
          FOsPatcherListBtn.Visible := True;
          FOsPatcherListBtn.SetBounds(FOptiPatcherToggle.Left + FOptiPatcherToggle.Width + 4, Y0 + 114, 22, 22);
        end;
      end
      else
      begin
        optipatcherCheckBox.Visible := True;
        optipatcherCheckBox.SetBounds(10, Y0 + 116, 95, 20);
        if Assigned(FOsPatcherListBtn) then
        begin
          FOsPatcherListBtn.Visible := True;
          FOsPatcherListBtn.SetBounds(108, Y0 + 114, 22, 22);
        end;
      end;

      shortcutkeyLabel.Visible := True;
      shortcutkeyLabel.SetBounds(10, Y0 + 142, ColW - 20, 16);
      if Assigned(FOsShortcutCaptureBtn) then
      begin
        FOsShortcutCaptureBtn.Visible := True;
        FOsShortcutCaptureBtn.SetBounds(10, Y0 + 160, Min(ColW - 20, 120), 24);
      end;

      if IsDlssNrActive then
      begin
        if Assigned(dlssenablerToggleLabel) then dlssenablerToggleLabel.Visible := False;
        if Assigned(dlssenablerToggleBtn) then dlssenablerToggleBtn.Visible := False;
        if Assigned(FMainDlssNrToggleLabel) then
        begin
          FMainDlssNrToggleLabel.Visible := True;
          FMainDlssNrToggleLabel.SetBounds(10, Y0 + 188, ColW - 20, 16);
        end;
        if Assigned(FMainDlssNrToggleBtn) then
        begin
          FMainDlssNrToggleBtn.Visible := True;
          FMainDlssNrToggleBtn.Enabled := False;
          FMainDlssNrToggleBtn.SetBounds(10, Y0 + 206, Min(ColW - 20, 120), 24);
        end;
      end
      else
      begin
        if Assigned(FMainDlssNrToggleLabel) then FMainDlssNrToggleLabel.Visible := False;
        if Assigned(FMainDlssNrToggleBtn) then FMainDlssNrToggleBtn.Visible := False;
        if Assigned(dlssenablerToggleLabel) then
        begin
          dlssenablerToggleLabel.Visible := Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked;
          dlssenablerToggleLabel.SetBounds(10, Y0 + 188, ColW - 20, 16);
        end;
        if Assigned(dlssenablerToggleBtn) then
        begin
          dlssenablerToggleBtn.Visible := Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked;
          dlssenablerToggleBtn.SetBounds(10, Y0 + 206, Min(ColW - 20, 120), 24);
        end;
      end;
    end;

    // Reflow Sub-card 2: Spatial Upscaler
    if Assigned(FOsSpatialSec) then
    begin
      if Assigned(FOsSpatialLbl) then FOsSpatialLbl.SetBounds(10, 6, ColW - 20, 16);

      if Assigned(FOsSpatialLbl) then FOsSpatialLbl.Caption := 'Upscaler';

      // Hide DLSS-NR controls
      if Assigned(FDlssNrArchLabel) then FDlssNrArchLabel.Visible := False;
      if Assigned(FDlssNrArchComboBox) then FDlssNrArchComboBox.Visible := False;
      if Assigned(FDlssNrRouteLabel) then FDlssNrRouteLabel.Visible := False;
      if Assigned(FDlssNrRouteComboBox) then FDlssNrRouteComboBox.Visible := False;
      if Assigned(FDlssNrModelVerLabel) then FDlssNrModelVerLabel.Visible := False;
      if Assigned(FDlssNrModelVerComboBox) then FDlssNrModelVerComboBox.Visible := False;
      if Assigned(FDlssNrScaleLabel) then FDlssNrScaleLabel.Visible := False;
      if Assigned(FDlssNrScaleComboBox) then FDlssNrScaleComboBox.Visible := False;

      // Hide HelixSR controls from Column 2 (they reside in Column 4)
      if Assigned(FHelixSrNativeDlssToggle) then FHelixSrNativeDlssToggle.Visible := False;
      if Assigned(helixsrNativeDlssCheckBox) then helixsrNativeDlssCheckBox.Visible := False;
      if Assigned(FHelixsrSharpenerLabel) then FHelixsrSharpenerLabel.Visible := False;
      if Assigned(FHelixsrSharpenerComboBox) then FHelixsrSharpenerComboBox.Visible := False;
      if Assigned(FHelixsrSharpnessLabel) then FHelixsrSharpnessLabel.Visible := False;
      if Assigned(FHelixsrSharpnessValLabel) then FHelixsrSharpnessValLabel.Visible := False;
      if Assigned(FHelixsrSharpnessTrackBar) then FHelixsrSharpnessTrackBar.Visible := False;
      if Assigned(FHelixsrWaveSizeLabel) then FHelixsrWaveSizeLabel.Visible := False;
      if Assigned(FHelixsrWaveSizeComboBox) then FHelixsrWaveSizeComboBox.Visible := False;
      if Assigned(FHelixsrNetworkResolutionLabel) then FHelixsrNetworkResolutionLabel.Visible := False;
      if Assigned(FHelixsrNetworkResolutionComboBox) then FHelixsrNetworkResolutionComboBox.Visible := False;
      if Assigned(FHelixsrInt8Label) then FHelixsrInt8Label.Visible := False;
      if Assigned(FHelixsrInt8ComboBox) then FHelixsrInt8ComboBox.Visible := False;
      if Assigned(FHelixsrFgPresetLabel) then FHelixsrFgPresetLabel.Visible := False;
      if Assigned(FHelixsrFgPresetComboBox) then FHelixsrFgPresetComboBox.Visible := False;
      if Assigned(FHelixSrModeInfoLbl) then FHelixSrModeInfoLbl.Visible := False;

      // Show and position standard Upscaler controls
      preferredUpscalerLabel.Visible := True;
      preferredUpscalerComboBox.Visible := True;
      preferredUpscalerLabel.SetBounds(10, Y0, ColW - 20, 16);
      preferredUpscalerComboBox.SetBounds(10, Y0 + 22, ComboW, 26);

      fsrversionLabel.Visible := True;
      fsrversionComboBox.Visible := True;
      fsrversionLabel.SetBounds(10, Y0 + 56, ColW - 20, 16);
      fsrversionComboBox.SetBounds(10, Y0 + 78, ComboW - 32, 26);
      if Assigned(FFsrImportBtn) then
      begin
        FFsrImportBtn.Visible := True;
        FFsrImportBtn.SetBounds(10 + ComboW - 28, fsrversionComboBox.Top, 28, fsrversionComboBox.Height);
      end;

      if Assigned(spoofCheckBox) then
      begin
        if IsHelixSrActive then
        begin
          IsNativeDlss := Assigned(helixsrNativeDlssCheckBox) and helixsrNativeDlssCheckBox.Checked;
          spoofCheckBox.Enabled := not (IsNativeDlss or (Assigned(nvidiaRadioButton) and nvidiaRadioButton.Checked));
        end
        else
          spoofCheckBox.Enabled := not (Assigned(nvidiaRadioButton) and nvidiaRadioButton.Checked);
      end;

      if Assigned(FSpoofToggle) then
      begin
        FSpoofToggle.Visible := True;
        FSpoofToggle.SetBounds(10, Y0 + 116, ColW - 20, 20);
        FSpoofToggle.Enabled := spoofCheckBox.Enabled;
      end
      else
      begin
        spoofCheckBox.Visible := True;
        spoofCheckBox.SetBounds(10, Y0 + 116, ColW - 20, 20);
      end;

      if Assigned(FForceFsr4Toggle) then
      begin
        FForceFsr4Toggle.Visible := True;
        FForceFsr4Toggle.SetBounds(10, Y0 + 146, ColW - 20, 20);
      end
      else
      begin
        forceFsr4Int8CheckBox.Visible := True;
        forceFsr4Int8CheckBox.SetBounds(10, Y0 + 146, ColW - 20, 20);
      end;

      if IsHelixSrActive then
      begin
        if Assigned(FHelixsrDeepReuseLabel) then
        begin
          FHelixsrDeepReuseLabel.Visible := True;
          FHelixsrDeepReuseLabel.SetBounds(10, Y0 + 174, ColW - 20, 16);
        end;
        if Assigned(FHelixsrDeepReuseComboBox) then
        begin
          FHelixsrDeepReuseComboBox.Visible := True;
          FHelixsrDeepReuseComboBox.SetBounds(10, Y0 + 194, ComboW, 26);
        end;
      end
      else
      begin
        if Assigned(FHelixsrDeepReuseLabel) then FHelixsrDeepReuseLabel.Visible := False;
        if Assigned(FHelixsrDeepReuseComboBox) then FHelixsrDeepReuseComboBox.Visible := False;
      end;
    end;

    // Reflow Sub-card 3: Temporal Upscaler
    if Assigned(FOsTemporalSec) then
    begin
      if Assigned(FOsTemporalLbl) then FOsTemporalLbl.SetBounds(10, 6, ColW - 20, 16);

      if Assigned(FOsTemporalLbl) then FOsTemporalLbl.Caption := 'Frame generation';

      if Assigned(FDlssNrModelDllLabel) then FDlssNrModelDllLabel.Visible := False;
      if Assigned(FDlssNrModelDllBrowseBtn) then FDlssNrModelDllBrowseBtn.Visible := False;
      if Assigned(FDlssNrModelStatusLabel) then FDlssNrModelStatusLabel.Visible := False;
      if Assigned(FDlssNrInt4Toggle) then FDlssNrInt4Toggle.Visible := False;
      if Assigned(FDlssNrRenoDxToggle) then FDlssNrRenoDxToggle.Visible := False;
      if Assigned(FDlssNrPreprocessToggle) then FDlssNrPreprocessToggle.Visible := False;

      fgInputLabel.Visible := True;
      fgInputLabel.Enabled := True;
      fgInputLabel.SetBounds(10, Y0, ColW - 20, 16);
      fgInputComboBox.Visible := True;
      fgInputComboBox.Enabled := True;
      fgInputComboBox.SetBounds(10, Y0 + 22, ComboW, 26);

      fgOutputLabel.Visible := True;
      fgOutputLabel.Enabled := True;
      fgOutputLabel.SetBounds(10, Y0 + 56, ColW - 20, 16);
      fgOutputComboBox.Visible := True;
      fgOutputComboBox.Enabled := True;
      fgOutputComboBox.SetBounds(10, Y0 + 78, ComboW, 26);

      if Assigned(FForceMlfgToggle) then
      begin
        FForceMlfgToggle.Visible := True;
        FForceMlfgToggle.Enabled := True;
        FForceMlfgToggle.SetBounds(10, Y0 + 116, ColW - 20, 20);
      end
      else
      begin
        emufp8CheckBox.Visible := True;
        emufp8CheckBox.Enabled := True;
        emufp8CheckBox.SetBounds(10, Y0 + 116, ColW - 20, 20);
      end;

      if Assigned(FDisableHudFixToggle) then
      begin
        FDisableHudFixToggle.Visible := True;
        FDisableHudFixToggle.Enabled := True;
        FDisableHudFixToggle.SetBounds(10, Y0 + 146, ColW - 20, 20);
      end;

      if IsHelixSrActive and Assigned(FHelixsrPauseFgToggle) then
      begin
        FHelixsrPauseFgToggle.Visible := True;
        FHelixsrPauseFgToggle.Enabled := True;
        FHelixsrPauseFgToggle.SetBounds(10, Y0 + 174, ColW - 20, 20);
      end
      else if Assigned(FHelixsrPauseFgToggle) then
        FHelixsrPauseFgToggle.Visible := False;
    end;

    // Reflow Sub-card 4: Reflex / Antilag or DLSS-NR
    if Assigned(FOsFakeSec) then
    begin
      if Assigned(FOsFakeLbl) then FOsFakeLbl.SetBounds(10, 6, FOsFakeSec.Width - 20, 16);
      FakeW := FOsFakeSec.Width - 20;

      if IsDlssNrActive then
      begin
        if Assigned(FOsFakeLbl) then FOsFakeLbl.Caption := 'DLSS-NR';

        // Hide Reflex / LatencyFlex controls
        if Assigned(FForceReflexToggle) then FForceReflexToggle.Visible := False
        else forcereflexCheckBox.Visible := False;
        reflexComboBox.Visible := False;
        if Assigned(FForceLatencyFlexToggle) then FForceLatencyFlexToggle.Visible := False
        else forcelatencyflexCheckBox.Visible := False;
        latencyflexComboBox.Visible := False;
        if Assigned(FForceXeLLToggle) then FForceXeLLToggle.Visible := False;
        overrideCheckBox.Visible := False;
        tracelogCheckBox.Visible := False;

        // Show and layout DLSS-NR controls (2-column grid matching other columns)
        HalfW := (FakeW - 8) div 2;
        if HalfW < 60 then HalfW := 60;

        // Hide HelixSR controls
        if Assigned(FHelixsrSharpenerLabel) then FHelixsrSharpenerLabel.Visible := False;
        if Assigned(FHelixsrSharpenerComboBox) then FHelixsrSharpenerComboBox.Visible := False;
        if Assigned(FHelixsrSharpnessLabel) then FHelixsrSharpnessLabel.Visible := False;
        if Assigned(FHelixsrSharpnessValLabel) then FHelixsrSharpnessValLabel.Visible := False;
        if Assigned(FHelixsrSharpnessTrackBar) then FHelixsrSharpnessTrackBar.Visible := False;
        if Assigned(FHelixsrWaveSizeLabel) then FHelixsrWaveSizeLabel.Visible := False;
        if Assigned(FHelixsrWaveSizeComboBox) then FHelixsrWaveSizeComboBox.Visible := False;
        if Assigned(FHelixSrNativeDlssToggle) then FHelixSrNativeDlssToggle.Visible := False;
        if Assigned(helixsrNativeDlssCheckBox) then helixsrNativeDlssCheckBox.Visible := False;
        if Assigned(FHelixSrModeInfoLbl) then FHelixSrModeInfoLbl.Visible := False;
        if Assigned(FHelixsrNetworkResolutionLabel) then FHelixsrNetworkResolutionLabel.Visible := False;
        if Assigned(FHelixsrNetworkResolutionComboBox) then FHelixsrNetworkResolutionComboBox.Visible := False;
        if Assigned(FHelixsrInt8Label) then FHelixsrInt8Label.Visible := False;
        if Assigned(FHelixsrInt8ComboBox) then FHelixsrInt8ComboBox.Visible := False;
        if Assigned(FHelixsrFgPresetLabel) then FHelixsrFgPresetLabel.Visible := False;
        if Assigned(FHelixsrFgPresetComboBox) then FHelixsrFgPresetComboBox.Visible := False;

        // Hide dialog-only and status controls
        if Assigned(FDlssNrRouteLabel) then FDlssNrRouteLabel.Visible := False;
        if Assigned(FDlssNrRouteComboBox) then FDlssNrRouteComboBox.Visible := False;
        if Assigned(FDlssNrRenoDxToggle) then FDlssNrRenoDxToggle.Visible := False;
        if Assigned(FDlssNrPreprocessToggle) then FDlssNrPreprocessToggle.Visible := False;
        if Assigned(FDlssNrModelDllLabel) then FDlssNrModelDllLabel.Visible := False;
        if Assigned(FDlssNrModelStatusLabel) then FDlssNrModelStatusLabel.Visible := False;
        if Assigned(FOsHelixLicenseBtn) then FOsHelixLicenseBtn.Visible := False;

        // Relocated Model DLL selector button at top of DLSS-NR card
        if Assigned(FDlssNrModelDllBrowseBtn) then
        begin
          FDlssNrModelDllBrowseBtn.Parent := FOsFakeSec;
          FDlssNrModelDllBrowseBtn.Visible := True;
          FDlssNrModelDllBrowseBtn.SetBounds(10, Y0, FakeW, 26);
        end;

        // Show and layout DLSS-NR controls shifted below Model DLL button
        // Row 1: Architecture
        if Assigned(FDlssNrArchLabel) then
        begin
          FDlssNrArchLabel.Visible := True;
          FDlssNrArchLabel.SetBounds(10, Y0 + 34, FakeW, 16);
        end;
        if Assigned(FDlssNrArchComboBox) then
        begin
          FDlssNrArchComboBox.Visible := True;
          FDlssNrArchComboBox.SetBounds(10, Y0 + 56, FakeW, 26);
        end;

        // Row 2: Model Version
        if Assigned(FDlssNrModelVerLabel) then
        begin
          FDlssNrModelVerLabel.Visible := True;
          FDlssNrModelVerLabel.SetBounds(10, Y0 + 90, FakeW, 16);
        end;
        if Assigned(FDlssNrModelVerComboBox) then
        begin
          FDlssNrModelVerComboBox.Visible := True;
          FDlssNrModelVerComboBox.SetBounds(10, Y0 + 112, FakeW, 26);
        end;

        // Row 3: Model Scale
        if Assigned(FDlssNrScaleLabel) then
        begin
          FDlssNrScaleLabel.Visible := True;
          FDlssNrScaleLabel.SetBounds(10, Y0 + 146, FakeW, 16);
        end;
        if Assigned(FDlssNrScaleComboBox) then
        begin
          FDlssNrScaleComboBox.Visible := True;
          FDlssNrScaleComboBox.SetBounds(10, Y0 + 168, FakeW, 26);
        end;

        // Row 4: Passes
        if Assigned(FDlssNrPassesLabel) then
        begin
          FDlssNrPassesLabel.Visible := True;
          FDlssNrPassesLabel.SetBounds(10, Y0 + 202, FakeW, 16);
        end;
        if Assigned(FDlssNrPassesComboBox) then
        begin
          FDlssNrPassesComboBox.Visible := True;
          FDlssNrPassesComboBox.SetBounds(10, Y0 + 224, FakeW, 26);
        end;

        // Int4 mixed Precision, Run before SR, and Advanced Settings are hidden
        if Assigned(FDlssNrInt4Toggle) then FDlssNrInt4Toggle.Visible := False;
        if Assigned(FDlssNrInt4CheckBox) then FDlssNrInt4CheckBox.Visible := False;
        if Assigned(FDlssNrRunBeforeSrToggle) then FDlssNrRunBeforeSrToggle.Visible := False;
        if Assigned(FDlssNrRunBeforeSrCheckBox) then FDlssNrRunBeforeSrCheckBox.Visible := False;
        if Assigned(FDlssNrAdvancedBtn) then FDlssNrAdvancedBtn.Visible := False;
        if Assigned(FDlssNrFrameReuseToggle) then
        begin
          FDlssNrFrameReuseToggle.Visible := True;
          FDlssNrFrameReuseToggle.SetBounds(10, Y0 + 258, FakeW, 20);
        end;
      end
      else if IsHelixSrActive then
      begin
        if Assigned(FOsFakeLbl) then FOsFakeLbl.Caption := 'HelixSR';

        // Hide Reflex / LatencyFlex controls
        if Assigned(FForceReflexToggle) then FForceReflexToggle.Visible := False
        else forcereflexCheckBox.Visible := False;
        reflexComboBox.Visible := False;
        if Assigned(FForceLatencyFlexToggle) then FForceLatencyFlexToggle.Visible := False
        else forcelatencyflexCheckBox.Visible := False;
        latencyflexComboBox.Visible := False;
        if Assigned(FForceXeLLToggle) then FForceXeLLToggle.Visible := False;
        overrideCheckBox.Visible := False;
        tracelogCheckBox.Visible := False;

        // Hide DLSS-NR controls
        if Assigned(FDlssNrArchLabel) then FDlssNrArchLabel.Visible := False;
        if Assigned(FDlssNrArchComboBox) then FDlssNrArchComboBox.Visible := False;
        if Assigned(FDlssNrRouteLabel) then FDlssNrRouteLabel.Visible := False;
        if Assigned(FDlssNrRouteComboBox) then FDlssNrRouteComboBox.Visible := False;
        if Assigned(FDlssNrModelVerLabel) then FDlssNrModelVerLabel.Visible := False;
        if Assigned(FDlssNrModelVerComboBox) then FDlssNrModelVerComboBox.Visible := False;
        if Assigned(FDlssNrScaleLabel) then FDlssNrScaleLabel.Visible := False;
        if Assigned(FDlssNrScaleComboBox) then FDlssNrScaleComboBox.Visible := False;
        if Assigned(FDlssNrPassesLabel) then FDlssNrPassesLabel.Visible := False;
        if Assigned(FDlssNrPassesComboBox) then FDlssNrPassesComboBox.Visible := False;
        if Assigned(FDlssNrInt4Toggle) then FDlssNrInt4Toggle.Visible := False;
        if Assigned(FDlssNrRunBeforeSrToggle) then FDlssNrRunBeforeSrToggle.Visible := False;
        if Assigned(FDlssNrRenoDxToggle) then FDlssNrRenoDxToggle.Visible := False;
        if Assigned(FDlssNrPreprocessToggle) then FDlssNrPreprocessToggle.Visible := False;
        if Assigned(FDlssNrFrameReuseToggle) then FDlssNrFrameReuseToggle.Visible := False;
        if Assigned(FForceXeLLToggle) then FForceXeLLToggle.Visible := False;
        if Assigned(FDlssNrAdvancedBtn) then FDlssNrAdvancedBtn.Visible := False;
        if Assigned(FDlssNrModelDllLabel) then FDlssNrModelDllLabel.Visible := False;
        if Assigned(FDlssNrModelDllBrowseBtn) then FDlssNrModelDllBrowseBtn.Visible := False;
        if Assigned(FDlssNrModelStatusLabel) then FDlssNrModelStatusLabel.Visible := False;
        if Assigned(FOsHelixLicenseBtn) then
        begin
          FOsHelixLicenseBtn.Parent := FOsFakeSec;
          FOsHelixLicenseBtn.Visible := True;
          FOsHelixLicenseBtn.SetBounds(Max(68, FOsFakeSec.Width - 10 - 92), 3, 92, 22);
        end;

        // Show and layout HelixSR controls inside FOsFakeSec
        // Row 1: Wave size (aligned with Row 1 of other cards: Label Y0, Combo Y0+22)
        if Assigned(FHelixsrWaveSizeLabel) then
        begin
          FHelixsrWaveSizeLabel.Parent := FOsFakeSec;
          FHelixsrWaveSizeLabel.Visible := True;
          FHelixsrWaveSizeLabel.SetBounds(10, Y0, FakeW, 16);
        end;
        if Assigned(FHelixsrWaveSizeComboBox) then
        begin
          FHelixsrWaveSizeComboBox.Parent := FOsFakeSec;
          FHelixsrWaveSizeComboBox.Visible := True;
          FHelixsrWaveSizeComboBox.SetBounds(10, Y0 + 22, FakeW, 26);
        end;

        // Hide Sharpener and Sharpness controls
        if Assigned(FHelixsrSharpenerLabel) then FHelixsrSharpenerLabel.Visible := False;
        if Assigned(FHelixsrSharpenerComboBox) then FHelixsrSharpenerComboBox.Visible := False;
        if Assigned(FHelixsrSharpnessLabel) then FHelixsrSharpnessLabel.Visible := False;
        if Assigned(FHelixsrSharpnessValLabel) then FHelixsrSharpnessValLabel.Visible := False;
        if Assigned(FHelixsrSharpnessTrackBar) then FHelixsrSharpnessTrackBar.Visible := False;

        // Row 2: Network Resolution (Label Y0+56, Combo Y0+78)
        if Assigned(FHelixsrNetworkResolutionLabel) then
        begin
          FHelixsrNetworkResolutionLabel.Parent := FOsFakeSec;
          FHelixsrNetworkResolutionLabel.Visible := True;
          FHelixsrNetworkResolutionLabel.SetBounds(10, Y0 + 56, FakeW, 16);
        end;
        if Assigned(FHelixsrNetworkResolutionComboBox) then
        begin
          FHelixsrNetworkResolutionComboBox.Parent := FOsFakeSec;
          FHelixsrNetworkResolutionComboBox.Visible := True;
          FHelixsrNetworkResolutionComboBox.SetBounds(10, Y0 + 78, FakeW, 26);
        end;

        // Row 3: INT8 Acceleration (Label Y0+112, Combo Y0+134)
        if Assigned(FHelixsrInt8Label) then
        begin
          FHelixsrInt8Label.Parent := FOsFakeSec;
          FHelixsrInt8Label.Visible := True;
          FHelixsrInt8Label.SetBounds(10, Y0 + 112, FakeW, 16);
        end;
        if Assigned(FHelixsrInt8ComboBox) then
        begin
          FHelixsrInt8ComboBox.Parent := FOsFakeSec;
          FHelixsrInt8ComboBox.Visible := True;
          FHelixsrInt8ComboBox.SetBounds(10, Y0 + 134, FakeW, 26);
        end;

        // Row 4: Frame Generation (Label Y0+168, Combo Y0+190)
        if Assigned(FHelixsrFgPresetLabel) then
        begin
          FHelixsrFgPresetLabel.Parent := FOsFakeSec;
          FHelixsrFgPresetLabel.Visible := True;
          FHelixsrFgPresetLabel.SetBounds(10, Y0 + 168, FakeW, 16);
        end;
        if Assigned(FHelixsrFgPresetComboBox) then
        begin
          FHelixsrFgPresetComboBox.Parent := FOsFakeSec;
          FHelixsrFgPresetComboBox.Visible := True;
          FHelixsrFgPresetComboBox.SetBounds(10, Y0 + 190, FakeW, 26);
        end;

        // Row 5: Native DLSS toggle (Y0+224)
        if Assigned(FHelixSrNativeDlssToggle) then
        begin
          FHelixSrNativeDlssToggle.Parent := FOsFakeSec;
          FHelixSrNativeDlssToggle.Visible := True;
          FHelixSrNativeDlssToggle.SetBounds(10, Y0 + 224, FakeW, 20);
        end
        else if Assigned(helixsrNativeDlssCheckBox) then
        begin
          helixsrNativeDlssCheckBox.Parent := FOsFakeSec;
          helixsrNativeDlssCheckBox.Visible := True;
          helixsrNativeDlssCheckBox.SetBounds(10, Y0 + 224, FakeW, 20);
        end;

        if Assigned(FHelixSrModeInfoLbl) then
          FHelixSrModeInfoLbl.Visible := False;
      end
      else
      begin
        if Assigned(FOsFakeLbl) then FOsFakeLbl.Caption := 'Reflex / Antilag';

        // Hide all DLSS-NR controls
        if Assigned(FDlssNrArchLabel) then FDlssNrArchLabel.Visible := False;
        if Assigned(FDlssNrArchComboBox) then FDlssNrArchComboBox.Visible := False;
        if Assigned(FDlssNrRouteLabel) then FDlssNrRouteLabel.Visible := False;
        if Assigned(FDlssNrRouteComboBox) then FDlssNrRouteComboBox.Visible := False;
        if Assigned(FDlssNrModelVerLabel) then FDlssNrModelVerLabel.Visible := False;
        if Assigned(FDlssNrModelVerComboBox) then FDlssNrModelVerComboBox.Visible := False;
        if Assigned(FDlssNrScaleLabel) then FDlssNrScaleLabel.Visible := False;
        if Assigned(FDlssNrScaleComboBox) then FDlssNrScaleComboBox.Visible := False;
        if Assigned(FDlssNrPassesLabel) then FDlssNrPassesLabel.Visible := False;
        if Assigned(FDlssNrPassesComboBox) then FDlssNrPassesComboBox.Visible := False;
        if Assigned(FDlssNrInt4Toggle) then FDlssNrInt4Toggle.Visible := False;
        if Assigned(FDlssNrRunBeforeSrToggle) then FDlssNrRunBeforeSrToggle.Visible := False;
        if Assigned(FDlssNrRenoDxToggle) then FDlssNrRenoDxToggle.Visible := False;
        if Assigned(FDlssNrPreprocessToggle) then FDlssNrPreprocessToggle.Visible := False;
        if Assigned(FDlssNrFrameReuseToggle) then FDlssNrFrameReuseToggle.Visible := False;
        if Assigned(FForceXeLLToggle) then FForceXeLLToggle.Visible := False;
        if Assigned(FDlssNrAdvancedBtn) then FDlssNrAdvancedBtn.Visible := False;
        if Assigned(FDlssNrModelDllLabel) then FDlssNrModelDllLabel.Visible := False;
        if Assigned(FDlssNrModelDllBrowseBtn) then FDlssNrModelDllBrowseBtn.Visible := False;
        if Assigned(FDlssNrModelStatusLabel) then FDlssNrModelStatusLabel.Visible := False;
        if Assigned(FOsHelixLicenseBtn) then FOsHelixLicenseBtn.Visible := False;

        // Hide HelixSR controls
        if Assigned(FHelixsrSharpenerLabel) then FHelixsrSharpenerLabel.Visible := False;
        if Assigned(FHelixsrSharpenerComboBox) then FHelixsrSharpenerComboBox.Visible := False;
        if Assigned(FHelixsrSharpnessLabel) then FHelixsrSharpnessLabel.Visible := False;
        if Assigned(FHelixsrSharpnessValLabel) then FHelixsrSharpnessValLabel.Visible := False;
        if Assigned(FHelixsrSharpnessTrackBar) then FHelixsrSharpnessTrackBar.Visible := False;
        if Assigned(FHelixsrWaveSizeLabel) then FHelixsrWaveSizeLabel.Visible := False;
        if Assigned(FHelixsrWaveSizeComboBox) then FHelixsrWaveSizeComboBox.Visible := False;
        if Assigned(FHelixSrNativeDlssToggle) then FHelixSrNativeDlssToggle.Visible := False;
        if Assigned(helixsrNativeDlssCheckBox) then helixsrNativeDlssCheckBox.Visible := False;
        if Assigned(FHelixSrModeInfoLbl) then FHelixSrModeInfoLbl.Visible := False;
        if Assigned(FHelixsrNetworkResolutionLabel) then FHelixsrNetworkResolutionLabel.Visible := False;
        if Assigned(FHelixsrNetworkResolutionComboBox) then FHelixsrNetworkResolutionComboBox.Visible := False;
        if Assigned(FHelixsrInt8Label) then FHelixsrInt8Label.Visible := False;
        if Assigned(FHelixsrInt8ComboBox) then FHelixsrInt8ComboBox.Visible := False;
        if Assigned(FHelixsrFgPresetLabel) then FHelixsrFgPresetLabel.Visible := False;
        if Assigned(FHelixsrFgPresetComboBox) then FHelixsrFgPresetComboBox.Visible := False;

        // Show Reflex / LatencyFlex controls
        if Assigned(FForceReflexToggle) then
        begin
          FForceReflexToggle.Visible := True;
          FForceReflexToggle.SetBounds(10, Y0, FakeW, 20);
        end
        else
        begin
          forcereflexCheckBox.Visible := True;
          forcereflexCheckBox.SetBounds(10, Y0, FakeW, 20);
        end;
        reflexComboBox.Visible := True;
        reflexComboBox.SetBounds(10, Y0 + 22, FakeW, 26);

        if Assigned(FForceLatencyFlexToggle) then
        begin
          FForceLatencyFlexToggle.Visible := True;
          FForceLatencyFlexToggle.SetBounds(10, Y0 + 56, FakeW, 20);
        end
        else
        begin
          forcelatencyflexCheckBox.Visible := True;
          forcelatencyflexCheckBox.SetBounds(10, Y0 + 56, FakeW, 20);
        end;
        latencyflexComboBox.Visible := True;
        latencyflexComboBox.SetBounds(10, Y0 + 78, FakeW, 26);

        if Assigned(FForceXeLLToggle) then
        begin
          FForceXeLLToggle.Visible := True;
          FForceXeLLToggle.SetBounds(10, Y0 + 116, FakeW, 20);
        end;
        if Assigned(FDlssNrFrameReuseToggle) then FDlssNrFrameReuseToggle.Visible := False;

        overrideCheckBox.Visible := False;
        tracelogCheckBox.Visible := False;
      end;
    end;

    Self.SyncAllToggles;

    // ── Card 2: Software Status (Hidden; versions live on Home tab) ──────
    if Assigned(FOsStatusCard) then
      FOsStatusCard.Visible := False;

    if IsUnmanaged then
    begin
      preferredUpscalerComboBox.Enabled := False;
      preferredUpscalerComboBox.Hint := 'Upscaler is configured via in-game menu (unmanaged mode)';
      if Assigned(fgInputComboBox) then fgInputComboBox.Enabled := False;
      if Assigned(fgOutputComboBox) then fgOutputComboBox.Enabled := False;
    end
    else
    begin
      preferredUpscalerComboBox.Enabled := True;
      preferredUpscalerComboBox.Hint := '';
      if Assigned(fgInputComboBox) then fgInputComboBox.Enabled := True;
      if Assigned(fgOutputComboBox) then fgOutputComboBox.Enabled := True;
    end;
    ColW    := (CW - 2 * PAD) div 2;
    ColX[0] := PAD;
    ColX[1] := PAD + ColW;

    MaxNameW[0] := 0;
    MaxNameW[1] := 0;
    for i := 0 to 5 do
    begin
      Col := i mod 2;
      if FOsStatNameLbls[i].Width > MaxNameW[Col] then
        MaxNameW[Col] := FOsStatNameLbls[i].Width;
    end;

    for i := 0 to 5 do
    begin
      Col    := i mod 2;
      RowIdx := i div 2;
      Row    := Y + RowIdx * ROW_H;
      DotY   := Row + (ROW_H - DOT_SZ) div 2;

      FOsStatDots[i].SetBounds(ColX[Col], DotY, DOT_SZ, DOT_SZ);
      FOsStatNameLbls[i].Left := ColX[Col] + DOT_SZ + 6;
      FOsStatNameLbls[i].Top  := Row + (ROW_H - 16) div 2;

      FOsStatVerLbls[i].Left := ColX[Col] + DOT_SZ + 6 + MaxNameW[Col] + 12;
      FOsStatVerLbls[i].Top  := Row + (ROW_H - 16) div 2;
    end;
    if IsHelixSrActive and Assigned(FOsHelixLicenseBtn) and ((not FHasStyledReflowBtns) or (FLastStyledTheme <> CurrentTheme)) then
      StyleBitBtnTheme(FOsHelixLicenseBtn,
        IfThen(CurrentTheme = tmLight, LightTextColor, clWhite), FOsFakeSec.Color);
    if IsDlssNrActive and Assigned(FDlssNrModelDllBrowseBtn) and ((not FHasStyledReflowBtns) or (FLastStyledTheme <> CurrentTheme)) then
      StyleBitBtnTheme(FDlssNrModelDllBrowseBtn,
        IfThen(CurrentTheme = tmLight, LightTextColor, clWhite), FOsFakeSec.Color);
    if IsHelixSrActive or IsDlssNrActive then
    begin
      FHasStyledReflowBtns := True;
      FLastStyledTheme := CurrentTheme;
    end;
    finally
      if Assigned(FOsBgPanel) then
      begin
        {$IFDEF LCLqt6}
        if FOsBgPanel.HandleAllocated then
          QWidget_setUpdatesEnabled(TQtWidget(FOsBgPanel.Handle).Widget, True);
        {$ENDIF}
        FOsBgPanel.EnableAutoSizing;
      end;
    end;
  end;
end;

procedure TOptiScalerTabHelper.OsScrollBoxResize(Sender: TObject);
begin
  if GSuppressLayoutReflow then Exit;
  if Assigned(FForm) and Assigned(FForm.FTabAnimator) and FForm.FTabAnimator.Active then
  begin
    if Assigned(FForm.FOsScrollBox) and (Abs(FForm.FOsScrollBox.ClientWidth - FLastReflowW) <= 24) then
      Exit;
    FForm.FTabAnimator.CancelAndSnap;
  end;
  ReflowOptiScalerTabNew(0);
end;

procedure TOptiScalerTabHelper.LoadOptiScalerConfig;
var
  Settings: TOptiScalerSettings;
  SavedFsrOnChange: TNotifyEvent;
  SavedOptOnChange: TNotifyEvent;
  SavedPreferredUpscalerOnChange: TNotifyEvent;
  SavedLogLevelOnChange: TNotifyEvent;
  SavedFilenameOnChange: TNotifyEvent;
  SavedOptiRadioOnClick: TNotifyEvent;
  SavedDlssEnablerRadioOnClick: TNotifyEvent;
  SavedNoneRadioOnClick: TNotifyEvent;
  SavedHelixSrRadioOnClick: TNotifyEvent;
  SavedDlssNrRadioOnClick: TNotifyEvent;
  Idx: Integer;
begin
  with FForm do
  begin
    if not overlay_config.LoadOptiScalerConfig(GetEffectiveGameName, Settings) then
      Exit;

    // Temporarily disable OnChange/OnClick handlers to prevent event trigger loops,
    // threads, and unintended SaveOptiScalerConfig calls during load
    SavedFsrOnChange := fsrversionComboBox.OnChange;
    SavedOptOnChange := optversionComboBox.OnChange;
    SavedPreferredUpscalerOnChange := preferredUpscalerComboBox.OnChange;
    if Assigned(loglevelComboBox) then
      SavedLogLevelOnChange := loglevelComboBox.OnChange
    else
      SavedLogLevelOnChange := nil;
    SavedFilenameOnChange := filenameComboBox.OnChange;

    if Assigned(optiscalerRadioButton) then SavedOptiRadioOnClick := optiscalerRadioButton.OnClick else SavedOptiRadioOnClick := nil;
    if Assigned(dlssenablerRadioButton) then SavedDlssEnablerRadioOnClick := dlssenablerRadioButton.OnClick else SavedDlssEnablerRadioOnClick := nil;
    if Assigned(noneUpscalerRadioButton) then SavedNoneRadioOnClick := noneUpscalerRadioButton.OnClick else SavedNoneRadioOnClick := nil;
    if Assigned(helixsrRadioButton) then SavedHelixSrRadioOnClick := helixsrRadioButton.OnClick else SavedHelixSrRadioOnClick := nil;
    if Assigned(dlssnrRadioButton) then SavedDlssNrRadioOnClick := dlssnrRadioButton.OnClick else SavedDlssNrRadioOnClick := nil;

    fsrversionComboBox.OnChange := nil;
    optversionComboBox.OnChange := nil;
    preferredUpscalerComboBox.OnChange := nil;
    if Assigned(loglevelComboBox) then
      loglevelComboBox.OnChange := nil;
    filenameComboBox.OnChange := nil;
    if Assigned(optiscalerRadioButton) then optiscalerRadioButton.OnClick := nil;
    if Assigned(dlssenablerRadioButton) then dlssenablerRadioButton.OnClick := nil;
    if Assigned(noneUpscalerRadioButton) then noneUpscalerRadioButton.OnClick := nil;
    if Assigned(helixsrRadioButton) then helixsrRadioButton.OnClick := nil;
    if Assigned(dlssnrRadioButton) then dlssnrRadioButton.OnClick := nil;
    try
      filenameComboBox.ItemIndex := Settings.FilenameItemIndex;
      FPreviousFilenameIndex := filenameComboBox.ItemIndex;
      emufp8CheckBox.Checked := Settings.EmuFp8Checked;
      forceFsr4Int8CheckBox.Checked := Settings.ForceFsr4Int8Checked;
      shortcutkeyComboBox.Text := Settings.ShortcutKey;
      if Assigned(FOsShortcutCaptureBtn) then
        FOsShortcutCaptureBtn.Caption := '⌨ ' + OsHexToKeyStr(shortcutkeyComboBox.Text);

      menuscaleTrackBar.Position := Settings.MenuScalePosition;
      if Settings.MenuScalePosition <= 0 then
        menuscalevalueLabel.Caption := 'auto'
      else
        menuscalevalueLabel.Caption := FormatFloat('#0.0', menuscaleTrackBar.Position / 10);
      if Assigned(menuscaleComboBox) then
      begin
        if Settings.MenuScalePosition <= 0 then
          menuscaleComboBox.ItemIndex := 0
        else
        begin
          Idx := Settings.MenuScalePosition - 9; // 10 -> 1 ('1.0'), 20 -> 11 ('2.0')
          if Idx < 1 then Idx := 1;
          if Idx > 11 then Idx := 11;
          menuscaleComboBox.ItemIndex := Idx;
        end;
      end;

      if Assigned(loglevelComboBox) then
      begin
        if (Settings.LogLevelItemIndex >= 0) and (Settings.LogLevelItemIndex < loglevelComboBox.Items.Count) then
          loglevelComboBox.ItemIndex := Settings.LogLevelItemIndex
        else
          loglevelComboBox.ItemIndex := 2;
      end;

      overrideCheckBox.Checked := Settings.OverrideChecked;
      optipatcherCheckBox.Checked := Settings.OptipatcherChecked;

      PopulateFsrVersionComboBox;
      if Settings.FsrVersionName <> '' then
      begin
        Idx := fsrversionComboBox.Items.IndexOf(Settings.FsrVersionName);
        if Idx >= 0 then
          fsrversionComboBox.ItemIndex := Idx
        else
          fsrversionComboBox.ItemIndex := 0;
      end
      else if (Settings.FsrversionItemIndex >= 0) and
              (Settings.FsrversionItemIndex < fsrversionComboBox.Items.Count) then
        fsrversionComboBox.ItemIndex := Settings.FsrversionItemIndex
      else
        fsrversionComboBox.ItemIndex := 0;
      spoofCheckBox.Checked := Settings.SpoofChecked;

      forcereflexCheckBox.Checked := Settings.ForceReflexChecked;
      reflexComboBox.ItemIndex := Settings.ReflexItemIndex;
      reflexComboBox.Enabled := forcereflexCheckBox.Checked;

      if nvidiaRadioButton.Checked then
      begin
        forcereflexCheckBox.Enabled := False;
        spoofCheckBox.Enabled := False;
        reflexComboBox.Enabled := False;
      end;

      forcelatencyflexCheckBox.Checked := Settings.ForceLatencyFlexChecked;
      latencyflexComboBox.ItemIndex := Settings.LatencyFlexItemIndex;
      latencyflexComboBox.Enabled := forcelatencyflexCheckBox.Checked;

      tracelogCheckBox.Checked := Settings.TraceLogChecked;
      preferredUpscalerComboBox.ItemIndex := Settings.PreferredUpscalerItemIndex;
      if Assigned(fgInputComboBox) then
        fgInputComboBox.ItemIndex := Settings.FGInputItemIndex;
      if Assigned(fgOutputComboBox) then
      begin
        if Settings.FGOutputItemIndex = 7 then
        begin
          Idx := fgOutputComboBox.Items.IndexOf('flipmeter');
          if Idx >= 0 then fgOutputComboBox.ItemIndex := Idx else fgOutputComboBox.ItemIndex := 0;
        end
        else if (Settings.FGOutputItemIndex >= 0) and (Settings.FGOutputItemIndex < fgOutputComboBox.Items.Count) then
          fgOutputComboBox.ItemIndex := Settings.FGOutputItemIndex
        else
          fgOutputComboBox.ItemIndex := 0;
      end;

      if Assigned(FDisableHudFixCheckBox) then
      begin
        FDisableHudFixCheckBox.Checked := Settings.DisableHudFixChecked;
        if Assigned(FDisableHudFixToggle) then
          FDisableHudFixToggle.Checked := Settings.DisableHudFixChecked;
      end;
      if Assigned(FForceXeLLCheckBox) then
      begin
        FForceXeLLCheckBox.Checked := Settings.ForceXeLLChecked;
        if Assigned(FForceXeLLToggle) then
          FForceXeLLToggle.Checked := Settings.ForceXeLLChecked;
      end;

      if Assigned(unmanagedIniCheckBox) then
        unmanagedIniCheckBox.Checked := Settings.UnmanagedIniChecked;

      if Settings.UpscalerTypeItemIndex = 0 then
      begin
        optiscalerRadioButton.Checked := True;
        dlssenablerRadioButton.Checked := False;
        if Assigned(noneUpscalerRadioButton) then
          noneUpscalerRadioButton.Checked := False;
        if Assigned(helixsrRadioButton) then
          helixsrRadioButton.Checked := False;
        if Assigned(dlssnrRadioButton) then
          dlssnrRadioButton.Checked := False;
        optversionComboBox.Enabled := True;
        if Settings.OptVersionItemIndex in [0, 1, 2] then
          optversionComboBox.ItemIndex := Settings.OptVersionItemIndex
        else
          optversionComboBox.ItemIndex := 0;
      end
      else if Settings.UpscalerTypeItemIndex = 1 then
      begin
        dlssenablerRadioButton.Checked := True;
        optiscalerRadioButton.Checked := False;
        if Assigned(noneUpscalerRadioButton) then
          noneUpscalerRadioButton.Checked := False;
        optversionComboBox.Enabled := True;
        if Settings.OptVersionItemIndex in [0, 1, 2] then
          optversionComboBox.ItemIndex := Settings.OptVersionItemIndex
        else
          optversionComboBox.ItemIndex := 0;
      end
      else if Settings.UpscalerTypeItemIndex = 3 then
      begin
        if Assigned(helixsrRadioButton) then
          helixsrRadioButton.Checked := True;
        optiscalerRadioButton.Checked := False;
        dlssenablerRadioButton.Checked := False;
        if Assigned(noneUpscalerRadioButton) then
          noneUpscalerRadioButton.Checked := False;
        if Assigned(dlssnrRadioButton) then
          dlssnrRadioButton.Checked := False;
        optversionComboBox.Enabled := False;
      end
      else if Settings.UpscalerTypeItemIndex = 4 then
      begin
        if Assigned(dlssnrRadioButton) then
          dlssnrRadioButton.Checked := True;
        optiscalerRadioButton.Checked := False;
        dlssenablerRadioButton.Checked := False;
        if Assigned(helixsrRadioButton) then
          helixsrRadioButton.Checked := False;
        if Assigned(noneUpscalerRadioButton) then
          noneUpscalerRadioButton.Checked := False;
        optversionComboBox.Enabled := False;
      end
      else
      begin
        if Assigned(noneUpscalerRadioButton) then
          noneUpscalerRadioButton.Checked := True;
        optiscalerRadioButton.Checked := False;
        dlssenablerRadioButton.Checked := False;
        if Assigned(helixsrRadioButton) then
          helixsrRadioButton.Checked := False;
        if Assigned(dlssnrRadioButton) then
          dlssnrRadioButton.Checked := False;
        optversionComboBox.Enabled := False;
      end;
      if Assigned(helixsrNativeDlssCheckBox) then
      begin
        helixsrNativeDlssCheckBox.Checked := Settings.HelixSrNativeDlssChecked;
        if Assigned(FHelixSrNativeDlssToggle) then
          FHelixSrNativeDlssToggle.Checked := Settings.HelixSrNativeDlssChecked;
      end;
      if Assigned(FHelixsrSharpenerComboBox) then
      begin
        if (Settings.HelixSrSharpenerIndex >= 0) and
           (Settings.HelixSrSharpenerIndex < FHelixsrSharpenerComboBox.Items.Count) then
          FHelixsrSharpenerComboBox.ItemIndex := Settings.HelixSrSharpenerIndex
        else
          FHelixsrSharpenerComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrSharpnessTrackBar) then
      begin
        FHelixsrSharpnessTrackBar.Position := Settings.HelixSrSharpness;
        if Assigned(FHelixsrSharpnessValLabel) then
          FHelixsrSharpnessValLabel.Caption := FormatFloat('0.00', FHelixsrSharpnessTrackBar.Position / 100.0);
      end;
      if Assigned(FHelixsrWaveSizeComboBox) then
      begin
        if (Settings.HelixSrWaveSizeIndex >= 0) and
           (Settings.HelixSrWaveSizeIndex < FHelixsrWaveSizeComboBox.Items.Count) then
          FHelixsrWaveSizeComboBox.ItemIndex := Settings.HelixSrWaveSizeIndex
        else
          FHelixsrWaveSizeComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrNetworkResolutionComboBox) then
      begin
        if (Settings.HelixSrNetworkResolutionIndex >= 0) and
           (Settings.HelixSrNetworkResolutionIndex < FHelixsrNetworkResolutionComboBox.Items.Count) then
          FHelixsrNetworkResolutionComboBox.ItemIndex := Settings.HelixSrNetworkResolutionIndex
        else
          FHelixsrNetworkResolutionComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrInt8ComboBox) then
      begin
        if (Settings.HelixSrInt8Index >= 0) and
           (Settings.HelixSrInt8Index < FHelixsrInt8ComboBox.Items.Count) then
          FHelixsrInt8ComboBox.ItemIndex := Settings.HelixSrInt8Index
        else
          FHelixsrInt8ComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrFgPresetComboBox) then
      begin
        if (Settings.HelixSrFgPresetIndex >= 0) and
           (Settings.HelixSrFgPresetIndex < FHelixsrFgPresetComboBox.Items.Count) then
          FHelixsrFgPresetComboBox.ItemIndex := Settings.HelixSrFgPresetIndex
        else
          FHelixsrFgPresetComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrDeepReuseComboBox) then
      begin
        if (Settings.HelixSrDeepReuseIndex >= 0) and
           (Settings.HelixSrDeepReuseIndex < FHelixsrDeepReuseComboBox.Items.Count) then
          FHelixsrDeepReuseComboBox.ItemIndex := Settings.HelixSrDeepReuseIndex
        else
          FHelixsrDeepReuseComboBox.ItemIndex := 0;
      end;
      if Assigned(FHelixsrPauseFgCheckBox) then
      begin
        FHelixsrPauseFgCheckBox.Checked := Settings.HelixSrPauseFgInMenuChecked;
        if Assigned(FHelixsrPauseFgToggle) then
          FHelixsrPauseFgToggle.Checked := Settings.HelixSrPauseFgInMenuChecked;
      end;
      if Assigned(FDlssNrArchComboBox) then
      begin
        if (Settings.DlssNrArchIndex >= 0) and (Settings.DlssNrArchIndex < FDlssNrArchComboBox.Items.Count) then
          FDlssNrArchComboBox.ItemIndex := Settings.DlssNrArchIndex
        else
          FDlssNrArchComboBox.ItemIndex := 0;
      end;
      if Assigned(FDlssNrRouteComboBox) then
      begin
        if (Settings.DlssNrRouteIndex >= 0) and (Settings.DlssNrRouteIndex < FDlssNrRouteComboBox.Items.Count) then
          FDlssNrRouteComboBox.ItemIndex := Settings.DlssNrRouteIndex
        else
          FDlssNrRouteComboBox.ItemIndex := 0;
      end;
      if Assigned(FDlssNrModelVerComboBox) then
      begin
        if (Settings.DlssNrModelIndex >= 0) and (Settings.DlssNrModelIndex < FDlssNrModelVerComboBox.Items.Count) then
          FDlssNrModelVerComboBox.ItemIndex := Settings.DlssNrModelIndex
        else
          FDlssNrModelVerComboBox.ItemIndex := 0;
      end;
      if Assigned(FDlssNrScaleComboBox) then
      begin
        if (Settings.DlssNrScaleIndex >= 0) and (Settings.DlssNrScaleIndex < FDlssNrScaleComboBox.Items.Count) then
          FDlssNrScaleComboBox.ItemIndex := Settings.DlssNrScaleIndex
        else if DetectRDNAArchitecture = rdna3 then
          FDlssNrScaleComboBox.ItemIndex := 2
        else
          FDlssNrScaleComboBox.ItemIndex := 0;
      end;
      if Assigned(FDlssNrInt4CheckBox) then
      begin
        FDlssNrInt4CheckBox.Checked := Settings.DlssNrInt4Checked;
        if Assigned(FDlssNrInt4Toggle) then
          FDlssNrInt4Toggle.Checked := Settings.DlssNrInt4Checked;
      end;
      if Assigned(FDlssNrRenoDxCheckBox) then
      begin
        FDlssNrRenoDxCheckBox.Checked := Settings.DlssNrRenoDxChecked;
        if Assigned(FDlssNrRenoDxToggle) then
          FDlssNrRenoDxToggle.Checked := Settings.DlssNrRenoDxChecked;
      end;
      if Assigned(FDlssNrPreprocessCheckBox) then
      begin
        FDlssNrPreprocessCheckBox.Checked := Settings.DlssNrPreprocessChecked;
        if Assigned(FDlssNrPreprocessToggle) then
          FDlssNrPreprocessToggle.Checked := Settings.DlssNrPreprocessChecked;
      end;
      if Assigned(FDlssNrFrameReuseCheckBox) then
      begin
        FDlssNrFrameReuseCheckBox.Checked := Settings.DlssNrFrameReuseChecked;
        if Assigned(FDlssNrFrameReuseToggle) then
          FDlssNrFrameReuseToggle.Checked := Settings.DlssNrFrameReuseChecked;
      end;
      if Assigned(FDlssNrPassesComboBox) then
      begin
        if (Settings.DlssNrPassesIndex >= 0) and (Settings.DlssNrPassesIndex < FDlssNrPassesComboBox.Items.Count) then
          FDlssNrPassesComboBox.ItemIndex := Settings.DlssNrPassesIndex
        else
          FDlssNrPassesComboBox.ItemIndex := 0;
      end;
      if Assigned(FDlssNrRunBeforeSrCheckBox) then
      begin
        FDlssNrRunBeforeSrCheckBox.Checked := Settings.DlssNrRunBeforeSrChecked;
        if Assigned(FDlssNrRunBeforeSrToggle) then
          FDlssNrRunBeforeSrToggle.Checked := Settings.DlssNrRunBeforeSrChecked;
      end;
      FDlssNrRouteIndex := Settings.DlssNrRouteIndex;
      FDlssNrPassesModeIndex := Settings.DlssNrPassesModeIndex;
      FDlssNrOptimizedLayersIndex := Settings.DlssNrOptimizedLayersIndex;
      FDlssNrFinishedPictureChecked := Settings.DlssNrFinishedPictureChecked;
      FDlssNrRenoDxChecked := Settings.DlssNrRenoDxChecked;
      FDlssNrPreprocessChecked := Settings.DlssNrPreprocessChecked;
      FDlssNrSkinProtectionChecked := Settings.DlssNrSkinProtectionChecked;
      FDlssNrModelDllPath := Settings.DlssNrModelDllPath;
      UpdateDlssNrStatusUI;
      UpdateUpscalerImageOpacity;
      UpdateFrameGenOptionsUI;
    finally
      // Restore OnChange and OnClick handlers
      fsrversionComboBox.OnChange := SavedFsrOnChange;
      optversionComboBox.OnChange := SavedOptOnChange;
      preferredUpscalerComboBox.OnChange := SavedPreferredUpscalerOnChange;
      if Assigned(loglevelComboBox) then
        loglevelComboBox.OnChange := SavedLogLevelOnChange;
      filenameComboBox.OnChange := SavedFilenameOnChange;
      if Assigned(optiscalerRadioButton) then optiscalerRadioButton.OnClick := SavedOptiRadioOnClick;
      if Assigned(dlssenablerRadioButton) then dlssenablerRadioButton.OnClick := SavedDlssEnablerRadioOnClick;
      if Assigned(noneUpscalerRadioButton) then noneUpscalerRadioButton.OnClick := SavedNoneRadioOnClick;
      if Assigned(helixsrRadioButton) then helixsrRadioButton.OnClick := SavedHelixSrRadioOnClick;
      if Assigned(dlssnrRadioButton) then dlssnrRadioButton.OnClick := SavedDlssNrRadioOnClick;
    end;

    if Assigned(FOptiscalerUpdate) then
      FOptiscalerUpdate.UpdateCustomBuildUI;

    // Manually trigger the sync updates once after loading to ensure UI matches the loaded state
    fsrversionComboBoxChange(nil);
    Self.SyncAllToggles;
    Self.UpdateDlssNrBanner;
    Self.ReflowOptiScalerTabNew(0);
  end;
end;

procedure TOptiScalerTabHelper.SaveOptiScalerConfig(ASilent: Boolean);
var
  Settings: TOptiScalerSettings;
  ErrMsg: string;
  LaunchCommand: string;
begin
  with FForm do
  begin
    if not ASilent then
      EnsureActiveGameProfilePromoted;
    Settings.ActiveGameName := FActiveGameName;
    Settings.Version := GVERSION;
    Settings.Channel := GCHANNEL;
    Settings.FilenameItemIndex := filenameComboBox.ItemIndex;
    Settings.EmuFp8Checked := emufp8CheckBox.Checked;
    Settings.ForceFsr4Int8Checked := forceFsr4Int8CheckBox.Checked;
    Settings.ShortcutKey := shortcutkeyComboBox.Text;
    if Assigned(menuscaleComboBox) and (menuscaleComboBox.ItemIndex >= 0) then
    begin
      if menuscaleComboBox.ItemIndex = 0 then
        Settings.MenuScalePosition := 0
      else
        Settings.MenuScalePosition := 9 + menuscaleComboBox.ItemIndex;
      menuscaleTrackBar.Position := Settings.MenuScalePosition;
    end
    else
      Settings.MenuScalePosition := menuscaleTrackBar.Position;
    if Assigned(loglevelComboBox) and (loglevelComboBox.ItemIndex >= 0) then
      Settings.LogLevelItemIndex := loglevelComboBox.ItemIndex
    else
      Settings.LogLevelItemIndex := 2;
    Settings.OverrideChecked := overrideCheckBox.Checked;
    Settings.SpoofChecked := spoofCheckBox.Checked;
    Settings.FsrversionItemIndex := fsrversionComboBox.ItemIndex;
    if (fsrversionComboBox.ItemIndex >= 0) and
       (fsrversionComboBox.ItemIndex < fsrversionComboBox.Items.Count) then
      Settings.FsrVersionName := fsrversionComboBox.Items[fsrversionComboBox.ItemIndex]
    else
      Settings.FsrVersionName := Trim(fsrversionComboBox.Text);
    Settings.OptipatcherChecked := optipatcherCheckBox.Checked;
    Settings.OptVersionItemIndex := optversionComboBox.ItemIndex;
    if Assigned(unmanagedIniCheckBox) then
      Settings.UnmanagedIniChecked := unmanagedIniCheckBox.Checked
    else
      Settings.UnmanagedIniChecked := False;
    Settings.ForceReflexChecked := forcereflexCheckBox.Checked;
    Settings.ReflexItemIndex := reflexComboBox.ItemIndex;
    Settings.ForceLatencyFlexChecked := forcelatencyflexCheckBox.Checked;
    Settings.LatencyFlexItemIndex := latencyflexComboBox.ItemIndex;
    Settings.TraceLogChecked := tracelogCheckBox.Checked;
    Settings.PreferredUpscalerItemIndex := preferredUpscalerComboBox.ItemIndex;
    if Assigned(fgInputComboBox) then
      Settings.FGInputItemIndex := fgInputComboBox.ItemIndex
    else
      Settings.FGInputItemIndex := 0;
    if Assigned(fgOutputComboBox) then
    begin
      if SameText(fgOutputComboBox.Text, 'flipmeter') then
        Settings.FGOutputItemIndex := 7
      else
        Settings.FGOutputItemIndex := fgOutputComboBox.ItemIndex;
    end
    else
      Settings.FGOutputItemIndex := 0;
    if Assigned(FDisableHudFixCheckBox) then
      Settings.DisableHudFixChecked := FDisableHudFixCheckBox.Checked
    else
      Settings.DisableHudFixChecked := False;
    if Assigned(FForceXeLLCheckBox) then
      Settings.ForceXeLLChecked := FForceXeLLCheckBox.Checked
    else
      Settings.ForceXeLLChecked := False;
    Settings.Fsr4PresetItemIndex := 0;
    Settings.FgNvngxItemIndex := 0;
    if Assigned(noneUpscalerRadioButton) and noneUpscalerRadioButton.Checked then
      Settings.UpscalerTypeItemIndex := 2
    else if Assigned(dlssenablerRadioButton) and dlssenablerRadioButton.Checked then
      Settings.UpscalerTypeItemIndex := 1
    else if Assigned(helixsrRadioButton) and helixsrRadioButton.Checked then
      Settings.UpscalerTypeItemIndex := 3
    else if Assigned(dlssnrRadioButton) and dlssnrRadioButton.Checked then
      Settings.UpscalerTypeItemIndex := 4
    else
      Settings.UpscalerTypeItemIndex := 0;

    if Assigned(helixsrNativeDlssCheckBox) then
      Settings.HelixSrNativeDlssChecked := helixsrNativeDlssCheckBox.Checked
    else
      Settings.HelixSrNativeDlssChecked := False;

    if Assigned(FHelixsrSharpenerComboBox) then
      Settings.HelixSrSharpenerIndex := FHelixsrSharpenerComboBox.ItemIndex
    else
      Settings.HelixSrSharpenerIndex := 0;
    if Assigned(FHelixsrSharpnessTrackBar) then
      Settings.HelixSrSharpness := FHelixsrSharpnessTrackBar.Position
    else
      Settings.HelixSrSharpness := 10;
    if Assigned(FHelixsrWaveSizeComboBox) then
      Settings.HelixSrWaveSizeIndex := FHelixsrWaveSizeComboBox.ItemIndex
    else
      Settings.HelixSrWaveSizeIndex := 0;

    if Assigned(FHelixsrNetworkResolutionComboBox) then
      Settings.HelixSrNetworkResolutionIndex := FHelixsrNetworkResolutionComboBox.ItemIndex
    else
      Settings.HelixSrNetworkResolutionIndex := 0;

    if Assigned(FHelixsrInt8ComboBox) then
      Settings.HelixSrInt8Index := FHelixsrInt8ComboBox.ItemIndex
    else
      Settings.HelixSrInt8Index := 0;

    if Assigned(FHelixsrFgPresetComboBox) then
      Settings.HelixSrFgPresetIndex := FHelixsrFgPresetComboBox.ItemIndex
    else
      Settings.HelixSrFgPresetIndex := 0;
    if Assigned(FHelixsrDeepReuseComboBox) then
      Settings.HelixSrDeepReuseIndex := FHelixsrDeepReuseComboBox.ItemIndex
    else
      Settings.HelixSrDeepReuseIndex := 0;
    if Assigned(FHelixsrPauseFgCheckBox) then
      Settings.HelixSrPauseFgInMenuChecked := FHelixsrPauseFgCheckBox.Checked
    else
      Settings.HelixSrPauseFgInMenuChecked := False;

    if Assigned(FDlssNrArchComboBox) then
      Settings.DlssNrArchIndex := FDlssNrArchComboBox.ItemIndex
    else
      Settings.DlssNrArchIndex := 0;

    if Settings.DlssNrArchIndex = 1 then
      Settings.DlssNrResolvedArch := 1
    else if Settings.DlssNrArchIndex = 2 then
      Settings.DlssNrResolvedArch := 2
    else if DetectRDNAArchitecture = rdna4 then
      Settings.DlssNrResolvedArch := 1
    else
      Settings.DlssNrResolvedArch := 2;

    if Assigned(FDlssNrRouteComboBox) then
      Settings.DlssNrRouteIndex := FDlssNrRouteComboBox.ItemIndex
    else
      Settings.DlssNrRouteIndex := 0;
    if Assigned(FDlssNrModelVerComboBox) then
      Settings.DlssNrModelIndex := FDlssNrModelVerComboBox.ItemIndex
    else
      Settings.DlssNrModelIndex := 0;
    if Assigned(FDlssNrScaleComboBox) then
      Settings.DlssNrScaleIndex := FDlssNrScaleComboBox.ItemIndex
    else
      Settings.DlssNrScaleIndex := 0;
    if Assigned(FDlssNrInt4CheckBox) then
      Settings.DlssNrInt4Checked := FDlssNrInt4CheckBox.Checked
    else
      Settings.DlssNrInt4Checked := False;
    if Assigned(FDlssNrRenoDxCheckBox) then
      Settings.DlssNrRenoDxChecked := FDlssNrRenoDxCheckBox.Checked
    else
      Settings.DlssNrRenoDxChecked := False;
    if Assigned(FDlssNrPreprocessCheckBox) then
      Settings.DlssNrPreprocessChecked := FDlssNrPreprocessCheckBox.Checked
    else
      Settings.DlssNrPreprocessChecked := False;
    if Assigned(FDlssNrPassesComboBox) then
      Settings.DlssNrPassesIndex := FDlssNrPassesComboBox.ItemIndex
    else
      Settings.DlssNrPassesIndex := 0;
    if Assigned(FDlssNrRunBeforeSrCheckBox) then
      Settings.DlssNrRunBeforeSrChecked := FDlssNrRunBeforeSrCheckBox.Checked
    else
      Settings.DlssNrRunBeforeSrChecked := False;
    Settings.DlssNrRouteIndex := FDlssNrRouteIndex;
    Settings.DlssNrPassesModeIndex := FDlssNrPassesModeIndex;
    Settings.DlssNrOptimizedLayersIndex := FDlssNrOptimizedLayersIndex;
    Settings.DlssNrFinishedPictureChecked := FDlssNrFinishedPictureChecked;
    Settings.DlssNrRenoDxChecked := FDlssNrRenoDxChecked;
    Settings.DlssNrPreprocessChecked := FDlssNrPreprocessChecked;
    Settings.DlssNrSkinProtectionChecked := FDlssNrSkinProtectionChecked;
    if Assigned(FDlssNrFrameReuseCheckBox) then
      Settings.DlssNrFrameReuseChecked := FDlssNrFrameReuseCheckBox.Checked
    else
      Settings.DlssNrFrameReuseChecked := False;
    Settings.DlssNrModelDllPath := FDlssNrModelDllPath;

    try
      if not SaveOptiScalerConfigCore(Settings, ENV_GAMEMODERUN, LAUNCH_COMMAND_SUFFIX, GetPerformanceCheckBox(0).Checked, FActiveGameIsNonSteam, FActiveGameIsNonSteam, ErrMsg, LaunchCommand, FRuntimeProfile, Settings.UpscalerTypeItemIndex <> 2) then
      begin
        if ErrMsg <> '' then
          ShowMessage(ErrMsg);
        Exit;
      end;
    except
      on E: Exception do
      begin
        WriteLn('[OPTISCALER] Error saving OptiScaler config: ', E.Message);
        Exit;
      end;
    end;
    if not FLoadingConfig then
      LoadGameToggleStates;

    // Sync assets (DLLs, plugins, configs) when saving profile if needed.
    // For global mode, asset directories are initialized at startup and during updates;
    // skip running heavy rsync and SyncAllGameConfigBinaries on routine toggle changes.
    if FActiveGameName <> '' then
      CopyOptiScalerGameFiles(GetGameConfigDir(FActiveGameName));

    if ErrMsg <> '' then
      ShowMessage(ErrMsg);

    // if not ASilent then
    //   SendNotification('OptiScaler', 'Configuration saved', GetIconFile);

    if Assigned(FOptiscalerUpdate) then
    begin
      FOptiscalerUpdate.LoadVersionsFromFile;
      RefreshOsStatusDots;
    end;

    if not ASilent then
    begin
      notificationLabel.Visible := False;
      FLaunchCommand := GetLaunchCommand;
      commandPaintBox.Invalidate;
    end;
  end;
end;

procedure TOptiScalerTabHelper.UpdateFrameGenOptionsUI;
var
  IsDLSSEnabler: Boolean;
  PrevInputText, PrevOutputText: string;
  Idx: Integer;
begin
  if (FForm = nil) or (FForm.fgInputComboBox = nil) or (FForm.fgOutputComboBox = nil) then Exit;

  IsDLSSEnabler := Assigned(FForm.dlssenablerRadioButton) and FForm.dlssenablerRadioButton.Checked;

  if Assigned(FForm.dlssenablerToggleLabel) then
    FForm.dlssenablerToggleLabel.Visible := IsDLSSEnabler;
  if Assigned(FForm.dlssenablerToggleBtn) then
    FForm.dlssenablerToggleBtn.Visible := IsDLSSEnabler;

  PrevInputText := FForm.fgInputComboBox.Text;
  PrevOutputText := FForm.fgOutputComboBox.Text;

  if IsDLSSEnabler and SameText(PrevInputText, 'nukems') then
    PrevInputText := 'nvngxfg'
  else if (not IsDLSSEnabler) and SameText(PrevInputText, 'nvngxfg') then
    PrevInputText := 'nukems';

  if IsDLSSEnabler and SameText(PrevOutputText, 'nukems') then
    PrevOutputText := 'nvngxfg'
  else if (not IsDLSSEnabler) and SameText(PrevOutputText, 'nvngxfg') then
    PrevOutputText := 'nukems';

  // 1. FG Input Items & Hint
  FForm.fgInputComboBox.Items.BeginUpdate;
  try
    FForm.fgInputComboBox.Items.Clear;
    FForm.fgInputComboBox.Items.Add('auto');
    FForm.fgInputComboBox.Items.Add('nofg');
    FForm.fgInputComboBox.Items.Add('dlssg');
    if IsDLSSEnabler then
      FForm.fgInputComboBox.Items.Add('nvngxfg')
    else
      FForm.fgInputComboBox.Items.Add('nukems');
    FForm.fgInputComboBox.Items.Add('fsrfg');
    FForm.fgInputComboBox.Items.Add('upscaler');
    FForm.fgInputComboBox.Items.Add('fsrfg30');
    FForm.fgInputComboBox.Items.Add('xefg');
  finally
    FForm.fgInputComboBox.Items.EndUpdate;
  end;

  Idx := FForm.fgInputComboBox.Items.IndexOf(PrevInputText);
  if Idx >= 0 then
    FForm.fgInputComboBox.ItemIndex := Idx
  else
    FForm.fgInputComboBox.ItemIndex := 0;

  if IsDLSSEnabler then
  begin
    FForm.fgInputComboBox.Hint := 'Selected FG Input/Source:' + LineEnding +
      'dlssg - Can be used with any FG Output. Supports Hudless out of the box. Limited to games that use Streamline and DLSSG' + LineEnding +
      'nvngxfg - Limited to FSR 3 FG (MFG with DLSS Enabler''s dll). Requires DLSSG in the game. Supports Hudless out of the box. Uses Streamline swapchain for pacing.' + LineEnding +
      'fsrfg - Can be used with any FG Output. Supports Hudless out of the box.' + LineEnding +
      'upscaler - Upscaler must be enabled. Can be used with any FG Output, but might be imperfect with some. To prevent UI glitching, Hudfix is required' + LineEnding +
      'fsrfg30 - Can be used with any FG Output. Supports Hudless out of the box.';
  end
  else
  begin
    FForm.fgInputComboBox.Hint := 'Selected FG Input/Source:' + LineEnding +
      'dlssg - Can be used with any FG Output. Supports Hudless out of the box. Limited to games that use Streamline v2 and DLSSG' + LineEnding +
      'nukems - Limited to FSR 3 FG. Requires DLSSG in the game. Supports Hudless out of the box. Uses Streamline swapchain for pacing.' + LineEnding +
      'fsrfg - Can be used with any FG Output. Supports Hudless out of the box.' + LineEnding +
      'upscaler - Upscaler must be enabled. Can be used with any FG Output, but might be imperfect with some. To prevent UI glitching, Hudfix is required' + LineEnding +
      'fsrfg30 - Can be used with any FG Output. Supports Hudless out of the box.';
  end;
  FForm.fgInputComboBox.ShowHint := True;

  // 2. FG Output Items & Hint
  FForm.fgOutputComboBox.Items.BeginUpdate;
  try
    FForm.fgOutputComboBox.Items.Clear;
    FForm.fgOutputComboBox.Items.Add('auto');
    FForm.fgOutputComboBox.Items.Add('nofg');
    FForm.fgOutputComboBox.Items.Add('fsrfg');
    FForm.fgOutputComboBox.Items.Add('xefg');
    if IsDLSSEnabler then
    begin
      FForm.fgOutputComboBox.Items.Add('nvngxfg');
      FForm.fgOutputComboBox.Items.Add('dlssg');
      FForm.fgOutputComboBox.Items.Add('dlssgwithnvngx');
    end
    else
    begin
      FForm.fgOutputComboBox.Items.Add('nukems');
    end;
    FForm.fgOutputComboBox.Items.Add('flipmeter');
  finally
    FForm.fgOutputComboBox.Items.EndUpdate;
  end;

  Idx := FForm.fgOutputComboBox.Items.IndexOf(PrevOutputText);
  if Idx >= 0 then
    FForm.fgOutputComboBox.ItemIndex := Idx
  else
    FForm.fgOutputComboBox.ItemIndex := 0;

  if IsDLSSEnabler then
  begin
    FForm.fgOutputComboBox.Hint := 'Selected FG Output:' + LineEnding +
      'fsrfg - requires amd_fidelityfx_dx12.dll OR amd_fidelityfx_loader_dx12.dll + amd_fidelityfx_framegeneration_dx12.dll' + LineEnding +
      'xefg - requires libxess_fg.dll and libxell.dll' + LineEnding +
      'nvngxfg - requires dlssg_to_fsr3_amd_is_better.dll OR dlss-enabler-headless.dll' + LineEnding +
      'dlssg - requires streamline dlls inside ''OptiScaler/streamline'' folder + nvngx_dlssg.dll' + LineEnding +
      'dlssgwithnvngx - requires dlssg_to_fsr3_amd_is_better.dll OR dlss-enabler-headless.dll + streamline dlls inside ''OptiScaler/streamline'' folder';
  end
  else
  begin
    FForm.fgOutputComboBox.Hint := 'Selected FG Output:' + LineEnding +
      'fsrfg - requires amd_fidelityfx_dx12.dll or amd_fidelityfx_loader_dx12.dll + amd_fidelityfx_framegeneration_dx12.dll' + LineEnding +
      'xefg - requires libxess_fg.dll, libxell.dll and latest fakenvapi dll' + LineEnding +
      'nukems - requires dlssg_to_fsr3_amd_is_better.dll, AMD/Intel GPU users need to add fakenvapi as well';
  end;
  FForm.fgOutputComboBox.ShowHint := True;
end;

end.
