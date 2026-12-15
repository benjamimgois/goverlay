unit urlutils;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LazHelpHTML, UTF8Process, LazLogger;

/// <summary>
/// Opens a URL in the system's default web browser
/// </summary>
/// <param name="URL">The URL to open (e.g., 'https://github.com/example')</param>
/// <returns>True if successful, False otherwise</returns>
function OpenURLInBrowser(const URL: string): Boolean;

implementation

function OpenURLInBrowser(const URL: string): Boolean;
var
  v: THTMLBrowserHelpViewer;
  BrowserPath, BrowserParams: string;
  p: LongInt;
begin
  Result := False;
  v := THTMLBrowserHelpViewer.Create(nil);
  try
    try
      v.FindDefaultBrowser(BrowserPath, BrowserParams);
      DebugLogger.DebugLn(['Browser Path=', BrowserPath, ' Params=', BrowserParams]);

      // Replace %s placeholder with actual URL
      p := System.Pos('%s', BrowserParams);
      if p > 0 then
      begin
        System.Delete(BrowserParams, p, 2);
        System.Insert(URL, BrowserParams, p);
      end;

      // Launch browser
      RunCmdFromPath(BrowserPath, BrowserParams);
      Result := True;
    except
      on E: Exception do
      begin
        DebugLogger.DebugLn(['Error opening URL: ', E.Message]);
        Result := False;
      end;
    end;
  finally
    v.Free;
  end;
end;

end.
