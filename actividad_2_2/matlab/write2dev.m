function write2dev(file, bram, port)
% Escribe en la memoria 'BRAMA' o 'BRAMB' el vector del archivo (un entero por linea).
% Trama: byte de comando + N palabras de ceil(W/8) bytes, LSB primero.
% Si el archivo trae menos de N elementos, se completa con ceros (el device siempre opera sobre N).
cfg = port.UserData;
ops = coproc_ops();
d = load(file);
x = d(1:min(cfg.N, numel(d)));
assert(all(x >= 0 & x < 2^cfg.W & x == round(x)), ...
    'write2dev: los elementos deben ser enteros en [0, 2^%d)', cfg.W);
v = zeros(cfg.N, 1);
v(1:numel(x)) = x;
nb = ceil(cfg.W / 8);
bytes = zeros(cfg.N, nb);
for k = 1:nb
    bytes(:, k) = bitand(bitshift(v, -8*(k-1)), 255);
end
sel = strcmpi(bram, 'BRAMB');
write(port, [ops.WRITE*16 + sel; reshape(bytes.', [], 1)], 'uint8');
end
