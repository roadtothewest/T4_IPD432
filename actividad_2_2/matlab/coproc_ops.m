function ops = coproc_ops()
% Codigos de comando del coprocesador: byte = opcode*16 + sel (sel: 0 = A, 1 = B).
% Deben coincidir con opcode_t de coproc_pkg.sv.
ops = struct('WRITE', 1, 'READ', 2, 'EUC', 6, 'DOT', 7);
end
