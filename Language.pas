unit Language;

interface

function L(const German, English: string): string;
function IsGerman(ID: Word): Boolean;

implementation

uses Winapi.Windows;

function IsGerman(ID: Word): Boolean;
begin
  Result := (ID and $3FF) = LANG_GERMAN;
end;

function L(const German, English: string): string;
begin
  if IsGerman(GetUserDefaultUILanguage) then Result := German
  else Result := English;
end;
end.
