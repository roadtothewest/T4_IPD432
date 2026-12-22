function pruebas_repetidas(puerto, n)
% Repite la prueba de coprocessortesting.m con 4 pares extremos y n pares aleatorios.
%   pruebas_repetidas('COM4', 200)      % en Linux: '/dev/ttyUSB1'
N = 1024; MAX = 1023;
port = coproc_open(puerto, N, 10);
rng(432);   % semilla fija: los mismos vectores en cada corrida
fallas = 0; peor = 0;
for t = 1:n+4
    switch t
        case 1, A = zeros(N,1);     B = zeros(N,1);
        case 2, A = MAX*ones(N,1);  B = MAX*ones(N,1);   % producto punto maximo
        case 3, A = MAX*ones(N,1);  B = zeros(N,1);      % distancia maxima
        case 4, A = zeros(N,1);     B = MAX*ones(N,1);
        otherwise, A = floor(rand(N,1)*1024); B = floor(rand(N,1)*1024);
    end
    writematrix(A, 'VectorA.txt'); write2dev('VectorA.txt', 'BRAMA', port);
    writematrix(B, 'VectorB.txt'); write2dev('VectorB.txt', 'BRAMB', port);
    okA = isequal(A, command2dev('readVec', 'BRAMA', port));
    okB = isequal(B, command2dev('readVec', 'BRAMB', port));
    euc_diff = sqrt(sum((A-B).^2)) - command2dev('eucDist', port);
    dot_diff = sum(A.*B) - command2dev('dotProd', port);
    peor = max(peor, abs(euc_diff));
    if ~(okA && okB && abs(euc_diff) <= 0.5 && dot_diff == 0)
        fallas = fallas + 1;
        fprintf('Falla en el par %d: readA %d, readB %d, euc_diff %g, dot_diff %g\n', t, okA, okB, euc_diff, dot_diff);
    end
end
fprintf('%d pares, %d fallas, max |euc_diff| = %.4f\n', n+4, fallas, peor);
end
