function out = command2dev(cmd, varargin)
% Ejecuta un comando en el coprocesador y devuelve el resultado (columna de doubles).
%   command2dev('readVec', 'BRAMA' | 'BRAMB', port)   -> N elementos
%   command2dev('eucDist' | 'dotProd', port)          -> escalar
% Cada palabra llega en ceil(bits/8) bytes, LSB primero, con bits = ancho del resultado.
port = varargin{end};
cfg  = port.UserData;
ops  = coproc_ops();
W = cfg.W; LOGN = log2(cfg.N); sel = 0;
switch cmd
    case 'readVec', op = ops.READ; nw = cfg.N; bits = W; sel = strcmpi(varargin{1}, 'BRAMB');
    case 'eucDist', op = ops.EUC;  nw = 1;     bits = W + LOGN/2;
    case 'dotProd', op = ops.DOT;  nw = 1;     bits = 2*W + LOGN;
    otherwise, error('command2dev: el device no soporta "%s"', cmd);
end
nb = ceil(bits / 8);
flush(port);
write(port, op*16 + sel, 'uint8');
b = double(read(port, nw*nb, 'uint8'));
assert(numel(b) == nw*nb, 'command2dev: timeout, llegaron %d de %d bytes', numel(b), nw*nb);
out = reshape(b, nb, nw).' * (256.^(0:nb-1)).';
end
