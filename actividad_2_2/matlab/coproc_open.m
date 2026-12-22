function port = coproc_open(port_name, N, W)
% Abre el puerto serie del coprocesador (115200 baud, 8N1) y guarda N y W,
% que usan write2dev y command2dev para el formato de las tramas.
%   COM_port = coproc_open('COM4', 1024, 10);   % Windows
%   COM_port = coproc_open('/dev/ttyUSB1', 1024, 10);   % Linux
port = serialport(port_name, 115200, 'Timeout', 10);
port.UserData = struct('N', N, 'W', W);
flush(port);
end
