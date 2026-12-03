%% GRAFICOS_DIAMETROS  Circulos concentricos (tangentes por abajo) con los
%  diametros interiores de tuberia de cada refrigerante, por aplicacion y
%  por linea (aspiracion, descarga y liquido). El diametro de cada circulo es
%  proporcional al de la tuberia y la escala es comun a las tres lineas de
%  una aplicacion, para poder comparar tambien las lineas entre si.
%
%  Lee resultados/comparativa_R290.mat (comparativa_R290.m) y guarda:
%    resultados/figuras/diametros/<aplicacion>.png / .fig
%    diametros_tuberia.pdf   (una pagina por aplicacion, vectorial)

clear; clc;
here = fileparts(mfilename('fullpath'));
matFile = fullfile(here, 'resultados', 'comparativa_R290.mat');
if ~exist(matFile, 'file'), run(fullfile(here, 'comparativa_R290.m')); end
S = load(matFile, 'apps', 'w', 'Qref');
apps = S.apps;  w = S.w;  Qref = S.Qref;

outDir = fullfile(here, 'resultados', 'figuras', 'diametros');
if ~exist(outDir, 'dir'), mkdir(outDir); end
pdfFile = fullfile(here, 'diametros_tuberia.pdf');
if exist(pdfFile, 'file'), delete(pdfFile); end

% colores por refrigerante (los mismos que en escala_PT.m)
C = containers.Map( ...
  {'R290','R410A','R32','R407C','R22','R454B','R452B','R134a','R454C','R455A', ...
   'R513A','R1234ze(E)','R404A','R507A','R407A','R407F','R448A','R449A','R450A','R452A'}, ...
  {'#e0571f','#2a6fc9','#12855c','#5a46c8','#8d5524','#c43f74','#2f7d1f','#c62f3e','#6b7d00','#93348f', ...
   '#b07400','#4f6683','#2a6fc9','#5a46c8','#8d5524','#c43f74','#2f7d1f','#1f3a5f','#4f6683','#12855c'});

lineas = {'d_asp', 'Aspiración', w(1)
          'd_des', 'Descarga',   w(2)
          'd_liq', 'Líquido',    w(3)};

for a = 1:numel(apps)
    A = apps(a);  T = A.T;
    if strcmp(A.base, 'frio'), qtxt = 'frigorífica'; else, qtxt = 'calorífica'; end

    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'centimeters', ...
                 'Position', [1 1 42 17], 'PaperUnits', 'centimeters', 'PaperSize', [42 17]);
    tl = tiledlayout(fig, 1, 3, 'TileSpacing', 'loose', 'Padding', 'loose');
    title(tl, sprintf('%s · diámetro interior de tubería [mm]', A.nombre), ...
          'FontSize', 15, 'FontWeight', 'bold', 'Color', [0.12 0.23 0.37]);
    subtitle(tl, sprintf('Potencia %s de %g kW · velocidad: aspiración %s m/s, descarga %s m/s, líquido %s m/s', ...
             qtxt, Qref, num2es(w(1)), num2es(w(2)), num2es(w(3))), 'FontSize', 11, 'Color', [0.32 0.32 0.30]);

    Dapp = max([T.d_asp; T.d_des; T.d_liq]);          % escala comun a las tres lineas
    for k = 1:size(lineas, 1)
        ax = nexttile(tl);
        circulos(ax, T.Refrigerante, T.(lineas{k,1}), C, Dapp);
        title(ax, sprintf('%s (w = %s m/s)', lineas{k,2}, num2es(lineas{k,3})), ...
              'FontSize', 13, 'FontWeight', 'bold');
    end

    base = fullfile(outDir, A.id);
    exportgraphics(fig, [base '.png'], 'Resolution', 200);
    exportgraphics(fig, pdfFile, 'ContentType', 'vector', 'Append', a > 1);
    set(fig, 'CreateFcn', 'set(gcbo, ''Visible'', ''on'')');
    savefig(fig, [base '.fig']);
    close(fig);
    fprintf('%s: figura generada\n', A.nombre);
end
fprintf('PDF generado: %s\n', pdfFile);


%% =========================================================================
function circulos(ax, nom, d, C, Dapp)
% Dibuja los circulos de mayor a menor, tangentes en el punto (0,0), con la
% escala comun Dapp (diametro mayor de la aplicacion) en los tres paneles.
% Etiqueta dentro de la corona si cabe; si no, fuera, a la derecha, con
% linea guia.
    FS = 10.5;
    [d, o] = sort(d, 'descend');  nom = nom(o);
    D = Dapp;  Dloc = d(1);  n = numel(d);
    hold(ax, 'on');  axis(ax, 'equal');  axis(ax, 'off');
    xlim(ax, [-0.56 1.20] * D);  ylim(ax, [-0.03 1.06] * D);

    for i = 1:n
        r = d(i) / 2;
        col = hex2rgb(C(nom{i}));
        rectangle(ax, 'Position', [-r 0 2*r 2*r], 'Curvature', [1 1], ...
                  'FaceColor', 0.42 * col + 0.58, 'EdgeColor', [0.1 0.1 0.1], 'LineWidth', 1.1);
    end

    % altura de texto en unidades de datos (para decidir si cabe en la corona)
    drawnow;
    pos = getpixelposition(ax);
    xl = xlim(ax);  yl = ylim(ax);
    escala = min(pos(3) / diff(xl), pos(4) / diff(yl));      % px por mm
    hTxt = 1.45 * FS * (96/72) / escala;                     % mm

    ext = [];                                                % etiquetas exteriores
    for i = 1:n
        etiqueta = sprintf('%s  %s', nom{i}, num2es1(d(i)));
        peso = 'normal';
        if strcmp(nom{i}, 'R290'), peso = 'bold'; end
        if i == n
            hueco = d(i);  yLab = d(i) / 2;                  % circulo interior: al centro
        else
            hueco = d(i) - d(i+1);  yLab = (d(i) + d(i+1)) / 2;
        end
        anchoTxt = 0.60 * FS * (96/72) * numel(etiqueta) / escala;   % mm
        cabe = hueco >= hTxt;
        if i == n, cabe = cabe && 0.92 * d(i) >= anchoTxt; end
        if cabe
            text(ax, 0, yLab, etiqueta, 'HorizontalAlignment', 'center', ...
                 'VerticalAlignment', 'middle', 'FontSize', FS, 'FontWeight', peso);
        else
            ext(end+1, :) = [i, d(i)]; %#ok<AGROW>
        end
    end
    if isempty(ext), return, end

    % etiquetas exteriores: columna a la derecha, separadas al menos hTxt
    sep = 1.05 * hTxt;
    ang = deg2rad(40);                                       % punto de anclaje en el circulo
    yObj = ext(:,2) / 2 + ext(:,2) / 2 * cos(ang);
    [yObj, o] = sort(yObj, 'descend');  ext = ext(o, :);
    yL = yObj;
    for k = 2:numel(yL), yL(k) = min(yL(k), yL(k-1) - sep); end
    if yL(end) < 0.02 * D, yL = yL + (0.02 * D - yL(end)); end
    for k = 2:numel(yL), yL(k) = min(yL(k), yL(k-1) - sep); end
    xL = Dloc / 2 + 0.10 * D;
    for k = 1:size(ext, 1)
        i = ext(k, 1);  r = d(i) / 2;
        xa = r * sin(ang);  ya = r + r * cos(ang);
        plot(ax, [xa xL - 0.02 * D], [ya yL(k)], '-', 'Color', [0.35 0.35 0.35], 'LineWidth', 0.6);
        plot(ax, xa, ya, 'o', 'MarkerSize', 3, 'MarkerFaceColor', [0.2 0.2 0.2], 'MarkerEdgeColor', 'none');
        peso = 'normal';
        if strcmp(nom{i}, 'R290'), peso = 'bold'; end
        text(ax, xL, yL(k), sprintf('%s  %s', nom{i}, num2es1(d(i))), 'FontSize', FS, ...
             'FontWeight', peso, 'VerticalAlignment', 'middle', 'Color', 0.75 * hex2rgb(C(nom{i})));
    end
end

function s = num2es(v)
    s = strrep(sprintf('%g', v), '.', ',');
end

function s = num2es1(v)
    s = strrep(sprintf('%.1f', v), '.', ',');
end

function rgb = hex2rgb(h)
    rgb = sscanf(h(2:end), '%2x%2x%2x', [1 3]) / 255;
end
