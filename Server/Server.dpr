program Server;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  ipwcore,
  ipwTCPServer;

type
  TServerEvents = class
    class procedure OnConnected(Sender: TObject; ConnectionId: Integer;
      StatusCode: Integer; const Description: String);
    class procedure OnDisconnected(Sender: TObject; ConnectionId: Integer;
      StatusCode: Integer; const Description: String);
    class procedure OnDataIn(Sender: TObject; ConnectionId: Integer;
      const Text: String; const TextB: TBytes; EOL: Boolean);
  end;

var
  TCPServer: TipwTCPServer;

class procedure TServerEvents.OnConnected(Sender: TObject; ConnectionId: Integer;
  StatusCode: Integer; const Description: String);
begin
  Writeln('>>> CLIENT CONNECTED: ID=' + IntToStr(ConnectionId) +
          ', Status=' + IntToStr(StatusCode) + ', ' + Description);
end;

class procedure TServerEvents.OnDisconnected(Sender: TObject; ConnectionId: Integer;
  StatusCode: Integer; const Description: String);
begin
  Writeln('<<< CLIENT DISCONNECTED: ID=' + IntToStr(ConnectionId) +
          ', Status=' + IntToStr(StatusCode) + ', ' + Description);
end;

class procedure TServerEvents.OnDataIn(Sender: TObject; ConnectionId: Integer;
  const Text: String; const TextB: TBytes; EOL: Boolean);
var
  I: Integer;
begin
  Writeln('--- DATA RECEIVED ---');
  Writeln('Connection: ' + IntToStr(ConnectionId));
  Writeln('Text length: ' + IntToStr(Length(Text)));
  Writeln('Binary length: ' + IntToStr(Length(TextB)));
  Writeln('EOL: ' + BoolToStr(EOL, True));

  if Length(TextB) > 0 then
  begin
    Write('Hex: ');
    for I := 0 to Length(TextB) - 1 do
      Write(IntToHex(TextB[I], 2) + ' ');
    Writeln;
  end;

  if Length(Text) > 0 then
  begin
    Writeln('Text: ' + Text);
  end;
  Writeln;
end;

begin
  Writeln('=========================================');
  Writeln('        BINARY DATA SERVER');
  Writeln('=========================================');
  Writeln;

  try
    TCPServer := TipwTCPServer.Create(nil);
    try
      TCPServer.LocalPort := 5000;
      TCPServer.OnConnected := TServerEvents.OnConnected;
      TCPServer.OnDisconnected := TServerEvents.OnDisconnected;
      TCPServer.OnDataIn := TServerEvents.OnDataIn;

      Writeln('Starting server on port 5000...');
      TCPServer.StartListening;

      if TCPServer.Listening then
      begin
        Writeln('✅ SERVER IS LISTENING ON PORT 5000');
        Writeln('✅ Ready to accept connections');
      end
      else
      begin
        Writeln('❌ ERROR: Server failed to start listening');
        Writeln('Press Enter to exit');
        Readln;
        Exit;
      end;

      Writeln;
      Writeln('Waiting for client connections...');
      Writeln('Press Enter to stop server');
      Writeln;

      // SIMPLE SOLUTION: Just process events in a loop
      // User can stop with Ctrl+C or close console
      while True do
      begin
        TCPServer.DoEvents;
        Sleep(100);
      end;

    finally
      TCPServer.Free;
    end;

  except
    on E: Exception do
    begin
      Writeln('❌ FATAL ERROR: ' + E.ClassName + ' - ' + E.Message);
      Writeln('Press Enter to exit');
      Readln;
    end;
  end;
end.
