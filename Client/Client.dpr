program BinaryClient;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  ipwcore,
  ipwTCPClient;

type
  TClientEvents = class
    class procedure OnConnected(Sender: TObject; StatusCode: Integer;
      const Description: String);
    class procedure OnDisconnected(Sender: TObject; StatusCode: Integer;
      const Description: String);
    class procedure OnDataIn(Sender: TObject; const Text: String;
      const TextB: TBytes; EOL: Boolean);
  end;

var
  TCPClient: TipwTCPClient;

class procedure TClientEvents.OnConnected(Sender: TObject; StatusCode: Integer;
  const Description: String);
begin
  Writeln('>>> Connected to server: ' + Description);
end;

class procedure TClientEvents.OnDisconnected(Sender: TObject; StatusCode: Integer;
  const Description: String);
begin
  Writeln('<<< Disconnected from server: ' + Description);
end;

class procedure TClientEvents.OnDataIn(Sender: TObject; const Text: String;
  const TextB: TBytes; EOL: Boolean);
begin
  Writeln('Received from server: ' + IntToStr(Length(TextB)) + ' bytes');
end;

procedure SendBinaryData(const Data: TBytes);
begin
  if TCPClient.Connected then
  begin
    TCPClient.SendBytes(Data);
    Writeln('✅ Sent: ' + IntToStr(Length(Data)) + ' bytes');
  end
  else
  begin
    Writeln('❌ ERROR: Not connected to server');
  end;
end;

begin
  Writeln('=== Binary Data Client ===');
  Writeln('Starting client...');

  try
    TCPClient := TipwTCPClient.Create(nil);
    try
      // Use 127.0.0.1 instead of localhost to be more specific
      TCPClient.RemoteHost := '127.0.0.1';
      TCPClient.RemotePort := 5000;

      TCPClient.OnConnected := TClientEvents.OnConnected;
      TCPClient.OnDisconnected := TClientEvents.OnDisconnected;
      TCPClient.OnDataIn := TClientEvents.OnDataIn;

      Writeln('Connecting to 127.0.0.1:5000...');
      TCPClient.Connect;

      if TCPClient.Connected then
      begin
        Writeln('✅ SUCCESS: Connected to server!');
        Writeln('Sending test data...');

        // Send test binary data
        SendBinaryData([$01, $02, $03, $04, $05]);  // Test pattern 1
        SendBinaryData([$48, $65, $6C, $6C, $6F]);  // "Hello" in hex

        Writeln('Test data sent!');
      end
      else
      begin
        Writeln('❌ FAILED: Not connected to server');
      end;

      Writeln('Press Enter to disconnect...');
      Readln;

      TCPClient.Disconnect;
      Writeln('Disconnected');

    finally
      TCPClient.Free;
    end;

  except
    on E: Exception do
      Writeln('❌ CONNECTION ERROR: ' + E.ClassName + ' - ' + E.Message);
  end;

  Writeln('Press Enter to exit');
  Readln;
end.
