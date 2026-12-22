clear all; % borra el workspace

%% Configuracion de entorno global
N_ELEMENTS = 1024;  % numero de elementos de cada vector (fijo en el device)
BIT_WIDTH  = 10;    % bits por elemento

% Configurar puerto serial
COM_port = coproc_open('COM4', N_ELEMENTS, BIT_WIDTH);   % en Linux: '/dev/ttyUSB1'

%% Para las pruebas dinamicas, se recomienda incluir el codigo en un loop que le permita probar varias iteraciones de operaciones

% Genera vectores A y B de N_ELEMENTS elementos sin signo de BIT_WIDTH bits, en [0, 2^BIT_WIDTH - 1]
A = floor(rand(N_ELEMENTS,1)*2^BIT_WIDTH);
B = floor(rand(N_ELEMENTS,1)*2^BIT_WIDTH);

% Guarda vectores A y B (cada uno de una columna) en un archivo de texto. Cada linea contiene un elemento.
h = fopen('VectorA.txt', 'w');
fprintf(h, '%i\n', A);
fclose(h);

h = fopen('VectorB.txt', 'w');
fprintf(h, '%i\n', B);
fclose(h);

% Calcula valores de referencia para las operaciones, realizadas en forma local en el host
euc_host = sqrt(sum((A-B).^2));
dot_host = sum(A.*B);

%% A partir de aca se realizan las operaciones por medio de comandos al coprocesador

% write2dev escribe un vector almacenado en un archivo de texto en la memoria indicada por medio de la UART
write2dev('VectorA.txt','BRAMA',COM_port);
write2dev('VectorB.txt','BRAMB',COM_port);

% readVec lee el contenido de la memoria indicada por medio de la UART
VecA_device = command2dev('readVec', 'BRAMA', COM_port);
VecB_device = command2dev('readVec', 'BRAMB', COM_port);

euc_device = command2dev('eucDist', COM_port);  % distancia Euclideana, al entero mas cercano
dot_device = command2dev('dotProd', COM_port);  % producto punto

%% Validacion.
% readA_diff, readB_diff y dot_diff deben ser 0. El device redondea eucDist al entero mas cercano,
% por lo que |euc_diff| <= 0.5.
readA_diff = sum(A - VecA_device)
readB_diff = sum(B - VecB_device)
euc_diff = euc_host - euc_device
dot_diff = dot_host - dot_device

clear COM_port;  % cierra el puerto
