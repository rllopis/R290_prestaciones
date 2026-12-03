%% ESCALA_PT  Escalas presion - temperatura de saturacion por aplicacion
%  Dos variantes por aplicacion, con el R290 primero y despues sus sustitutos:
%   * P->T: eje comun de presion manometrica bar(g) (logaritmico en presion
%           absoluta) a la izquierda y una columna de temperaturas de
%           saturacion [°C] por refrigerante.
%   * T->P: eje comun de temperatura [°C] (lineal) a la izquierda y una
%           columna de presiones de saturacion bar(g) por refrigerante.
%  En mezclas con glide >= GLIDE_MIN se dibujan dos columnas: rocio (vapor
%  saturado, Q=1) y burbuja (liquido saturado, Q=0).
%
%  Genera:
%    escalas_PT.pdf   escalas P->T, una pagina por aplicacion (vectorial)
%    escalas_TP.pdf   escalas T->P, una pagina por aplicacion (vectorial)
%    resultados/escalas_PT/<aplicacion>_PT.png / .fig
%    resultados/escalas_PT/<aplicacion>_TP.png / .fig
%
%  Requiere refpropm.m y REFPROP (C:\REFPROPGIT).

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(here);
if exist('C:\REFPROPGIT', 'dir'), addpath('C:\REFPROPGIT'); end
warning('off', 'all');

outDir = fullfile(here, 'resultados', 'escalas_PT');
if ~exist(outDir, 'dir'), mkdir(outDir); end
old = [dir(fullfile(outDir, '*.png')); dir(fullfile(outDir, '*.fig'))];
for k = 1:numel(old), delete(fullfile(outDir, old(k).name)); end
pdf.PT = fullfile(here, 'escalas_PT.pdf');
pdf.TP = fullfile(here, 'escalas_TP.pdf');
if exist(pdf.PT, 'file'), delete(pdf.PT); end
if exist(pdf.TP, 'file'), delete(pdf.TP); end

PATM      = 1.01325;    % bar, referencia de la presion manometrica
GLIDE_MIN = 1.0;        % K, glide a 0 C a partir del cual se separan rocio y burbuja

%% ---- refrigerantes: etiqueta, nombre REFPROP, color ---------------------
%  Cada refrigerante conserva su color en todas las escalas; los colores se
%  repiten solo entre fluidos que no coinciden en ninguna aplicacion.
F = {
    'R290',       'propane',   '#e0571f'
    'R410A',      'R410A.MIX', '#2a6fc9'
    'R32',        'R32',       '#12855c'
    'R407C',      'R407C.MIX', '#5a46c8'
    'R22',        'R22',       '#8d5524'
    'R454B',      'R454B.MIX', '#c43f74'
    'R452B',      'R452B.MIX', '#2f7d1f'
    'R134a',      'R134a',     '#c62f3e'
    'R454C',      'R454C.MIX', '#6b7d00'
    'R455A',      'R455A.MIX', '#93348f'
    'R513A',      'R513A.MIX', '#b07400'
    'R1234ze(E)', 'R1234ZEE',  '#4f6683'
    'R404A',      'R404A.MIX', '#2a6fc9'
    'R507A',      'R507A.MIX', '#5a46c8'
    'R407A',      'R407A.MIX', '#8d5524'
    'R407F',      'R407F.MIX', '#c43f74'
    'R448A',      'R448A.MIX', '#2f7d1f'
    'R449A',      'R449A.MIX', '#1f3a5f'
    'R450A',      'R450A.MIX', '#4f6683'
    'R452A',      'R452A.MIX', '#12855c'
    };

%% ---- aplicaciones: rango de temperaturas y refrigerantes ----------------
apps = struct( ...
  'id',      {'climatizacion', 'bomba_calor', 'refrigeracion', 'congelacion'}, ...
  'nombre',  {'Climatización (aire-aire)', 'Bomba de calor (aire-agua)', ...
              'Refrigeración (media temperatura)', 'Congelación (baja temperatura)'}, ...
  'Tmin',    {-10, -30, -40, -50}, ...
  'Tmax',    { 70,  70,  60,  55}, ...
  'fluidos', {{'R290','R410A','R32','R407C','R22','R454B','R452B'}, ...
              {'R290','R410A','R32','R407C','R134a','R454B','R454C','R455A','R513A','R1234ze(E)'}, ...
              {'R290','R134a','R404A','R507A','R407A','R407F','R448A','R449A','R450A','R513A','R454C','R455A'}, ...
              {'R290','R404A','R507A','R407F','R452A','R448A','R449A','R454C','R455A'}});

for a = 1:numel(apps)
    A = apps(a);
    cols = columnas(A, F, PATM, GLIDE_MIN);
    for modo = {'PT', 'TP'}
        md  = modo{1};
        fig = dibujar_escala(A, cols, PATM, GLIDE_MIN, md);
        base = fullfile(outDir, sprintf('%s_%s', A.id, md));
        exportgraphics(fig, [base '.png'], 'Resolution', 200);
        exportgraphics(fig, pdf.(md), 'ContentType', 'vector', 'Append', a > 1);
        set(fig, 'CreateFcn', 'set(gcbo, ''Visible'', ''on'')');   % se abre visible
        savefig(fig, [base '.fig']);
        close(fig);
    end
    fprintf('%s: %d columnas\n', A.nombre, numel(cols));
end
fprintf('PDF generados:\n  %s\n  %s\n', pdf.PT, pdf.TP);


%% =========================================================================
function cols = columnas(A, F, PATM, GLIDE_MIN)
% Presion de saturacion de cada columna (rocio y/o burbuja) en el rango de T.
    cols = struct('ref', {}, 'tipo', {}, 'color', {}, 'T', {}, 'pg', {}, 'par', {}, 'mix', {});
    for i = 1:numel(A.fluidos)
        k    = find(strcmp(F(:,1), A.fluidos{i}), 1);
        name = F{k,2};
        Tc   = refpropm('T', 'C', 0, ' ', 0, name) - 273.15;
        p0   = refpropm('P', 'T', 273.15, 'Q', 1, name);
        glide = -(refpropm('T', 'P', p0, 'Q', 0, name) - 273.15);
        T = (A.Tmin : min(A.Tmax, floor(Tc - 1)))';

        if glide >= GLIDE_MIN
            tipos = {'roc', 1; 'bur', 0};
        else
            tipos = {'sat', 1};
        end
        for j = 1:size(tipos, 1)
            p = nan(size(T));
            for m = 1:numel(T)
                try
                    p(m) = refpropm('P', 'T', T(m) + 273.15, 'Q', tipos{j,2}, name) / 100;   % bar abs
                catch
                end
            end
            ok = ~isnan(p);
            c.ref   = F{k,1};
            c.tipo  = tipos{j,1};
            c.color = hex2rgb(F{k,3});
            c.T     = T(ok);
            c.pg    = p(ok) - PATM;                   % bar(g)
            c.par   = size(tipos, 1) == 2;
            c.mix   = contains(name, '.MIX', 'IgnoreCase', true);
            cols(end+1) = c; %#ok<AGROW>
        end
    end
end

%% =========================================================================
function fig = dibujar_escala(A, cols, PATM, GLIDE_MIN, modo)
% modo 'PT': eje de presion a la izquierda, temperaturas en las columnas.
% modo 'TP': eje de temperatura a la izquierda, presiones en las columnas.

    % ---- tipografia [pt] y geometria [cm] ---------------------------------
    fsEje  = 11.5;    % numeros del eje izquierdo
    fsCol  = 10.5;    % numeros de las columnas
    fsCab  = 12.5;    % nombre del refrigerante
    fsSub  = 10;      % rocio / burbuja / unidad
    fsTit  = 15;
    fsNota = 9;
    sepLab = 0.52;    % separacion minima entre etiquetas [cm]
    xP    = 2.7;      % eje izquierdo
    dCol  = 1.75;     % separacion entre columnas de un mismo refrigerante
    dRef  = 2.35;     % separacion entre refrigerantes
    yBot  = 2.9;      % pie (notas)
    yTop  = 3.3;      % cabecera
    H     = 26.0;     % altura util de la escala
    cTxt  = [0.32 0.32 0.30];
    cGrid = [0.88 0.88 0.86];
    cEje  = [0.1 0.1 0.1];

    % posiciones x de las columnas
    x = zeros(1, numel(cols));
    xc = xP + 1.2;
    for j = 1:numel(cols)
        if j > 1
            if strcmp(cols(j).ref, cols(j-1).ref), xc = xc + dCol; else, xc = xc + dRef; end
        end
        x(j) = xc;
    end
    W  = max(21.0, x(end) + 2.8);
    Ht = yBot + H + yTop;
    xEnd = x(end) + 1.2;

    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'centimeters', ...
                 'Position', [1 1 W Ht], 'PaperUnits', 'centimeters', 'PaperSize', [W Ht]);
    ax = axes(fig, 'Units', 'centimeters', 'Position', [0 0 W Ht], ...
              'XLim', [0 W], 'YLim', [0 Ht], 'Visible', 'off');
    hold(ax, 'on');

    % ---- escala vertical ----------------------------------------------------
    pa = cell2mat(arrayfun(@(c) c.pg + PATM, cols, 'UniformOutput', false)');
    if strcmp(modo, 'PT')
        Lmin = log10(min(pa)) - 0.012;
        Lmax = log10(max(pa)) + 0.012;
        Yp = @(pg) yBot + (log10(pg + PATM) - Lmin) / (Lmax - Lmin) * H;   % posicion de una presion
    else
        Tlo = A.Tmin - 1;  Thi = A.Tmax + 1;
        Yt = @(t) yBot + (t - Tlo) / (Thi - Tlo) * H;                     % posicion de una temperatura
    end

    % ---- eje izquierdo --------------------------------------------------------
    if strcmp(modo, 'PT')
        pmin = 10^Lmin - PATM;  pmax = 10^Lmax - PATM;
        [vals, lab] = etiquetas_presion(pmin, pmax, Yp, sepLab, true);
        yv = Yp(vals);
        for i = 1:numel(vals)
            if lab(i)
                plot(ax, [xP xEnd], yv(i) * [1 1], '-', 'Color', cGrid, 'LineWidth', 0.5);
                plot(ax, [xP - 0.32 xP], yv(i) * [1 1], 'k-', 'LineWidth', 0.8);
                text(ax, xP - 0.42, yv(i), num2es(vals(i)), 'HorizontalAlignment', 'right', ...
                     'VerticalAlignment', 'middle', 'FontSize', fsEje, 'Color', cEje);
            else
                plot(ax, [xP - 0.16 xP], yv(i) * [1 1], 'k-', 'LineWidth', 0.5);
            end
        end
        if pmin < 0 && pmax > 0                 % presion atmosferica
            plot(ax, [xP xEnd], Yp(0) * [1 1], '-', 'Color', [0.55 0.55 0.52], 'LineWidth', 0.9);
        end
        unidadEje = 'bar(g)';  unidadCol = '°C';
    else
        for t = ceil(Tlo):floor(Thi)
            yv = Yt(t);
            if mod(t, 5) == 0
                plot(ax, [xP xEnd], yv * [1 1], '-', 'Color', cGrid, 'LineWidth', 0.5);
                L = 0.24; if mod(t, 10) == 0, L = 0.34; end
                plot(ax, [xP - L xP], yv * [1 1], 'k-', 'LineWidth', 0.8);
                text(ax, xP - 0.44, yv, num2es(t), 'HorizontalAlignment', 'right', ...
                     'VerticalAlignment', 'middle', 'FontSize', fsEje, 'Color', cEje);
            else
                plot(ax, [xP - 0.13 xP], yv * [1 1], 'k-', 'LineWidth', 0.5);
            end
        end
        if Tlo < 0 && Thi > 0
            plot(ax, [xP xEnd], Yt(0) * [1 1], '-', 'Color', [0.55 0.55 0.52], 'LineWidth', 0.9);
        end
        unidadEje = '°C';  unidadCol = 'bar(g)';
    end
    plot(ax, [xP xP], [yBot yBot + H], 'k-', 'LineWidth', 1.0);
    text(ax, xP - 0.2, yBot + H + 1.0, unidadEje, 'HorizontalAlignment', 'right', ...
         'FontSize', fsCab, 'FontWeight', 'bold', 'Color', cEje);

    % ---- columnas de los refrigerantes -----------------------------------------
    for j = 1:numel(cols)
        c = cols(j);
        if strcmp(modo, 'PT')
            % marcas de temperatura situadas en su presion de saturacion
            yT = Yp(c.pg);
            plot(ax, [x(j) x(j)], [min(yT) max(yT)], '-', 'Color', c.color, 'LineWidth', 1.1);
            d5 = min(abs(diff(yT(mod(c.T, 5) == 0))));
            if isempty(d5) || d5 >= sepLab, paso = 5; else, paso = 10; end
            d1 = min(abs(diff(yT)));
            for m = 1:numel(c.T)
                t = c.T(m);
                if mod(t, 10) == 0,     L = 0.34; lw = 0.9;
                elseif mod(t, 5) == 0,  L = 0.24; lw = 0.7;
                elseif d1 >= 0.05,      L = 0.13; lw = 0.45;
                else, continue
                end
                plot(ax, [x(j) x(j) + L], yT(m) * [1 1], '-', 'Color', c.color, 'LineWidth', lw);
                if mod(t, paso) == 0
                    text(ax, x(j) + 0.42, yT(m), num2es(t), 'VerticalAlignment', 'middle', ...
                         'FontSize', fsCol, 'Color', c.color);
                end
            end
        else
            % marcas de presion situadas en su temperatura de saturacion
            lp = log(c.pg + PATM);
            Tsat = @(pg) interp1(lp, c.T, log(pg + PATM), 'pchip');
            yTop_c = Yt(c.T(end));  yBot_c = Yt(c.T(1));
            plot(ax, [x(j) x(j)], [yBot_c yTop_c], '-', 'Color', c.color, 'LineWidth', 1.1);
            Yc = @(pg) Yt(Tsat(pg));
            [vals, lab, nivel] = etiquetas_presion(min(c.pg), max(c.pg), Yc, sepLab, false);
            yv = Yc(vals);
            dmin = min(diff(sort(yv)));
            for i = 1:numel(vals)
                if lab(i)
                    L = 0.34; lw = 0.9;
                    if nivel(i) > 1, L = 0.24; lw = 0.7; end
                elseif dmin >= 0.05
                    L = 0.13; lw = 0.45;
                else
                    continue
                end
                plot(ax, [x(j) x(j) + L], yv(i) * [1 1], '-', 'Color', c.color, 'LineWidth', lw);
                if lab(i)
                    text(ax, x(j) + 0.42, yv(i), num2es(vals(i)), 'VerticalAlignment', 'middle', ...
                         'FontSize', fsCol, 'Color', c.color);
                end
            end
        end
        % cabecera
        if ~c.par || strcmp(c.tipo, 'roc')
            xh = x(j) + 0.5;
            if c.par, xh = x(j) + dCol / 2 + 0.5; end
            text(ax, xh, yBot + H + 1.2, c.ref, 'HorizontalAlignment', 'center', ...
                 'FontSize', fsCab, 'FontWeight', 'bold', 'Color', c.color);
        end
        switch c.tipo
            case 'roc', sub = 'rocío';
            case 'bur', sub = 'burbuja';
            otherwise,  sub = unidadCol;
        end
        text(ax, x(j) + 0.5, yBot + H + 0.5, sub, 'HorizontalAlignment', 'center', ...
             'FontSize', fsSub, 'Color', c.color);
    end

    % ---- titulo y notas -------------------------------------------------------
    if strcmp(modo, 'PT')
        tit = sprintf('Escala presión – temperatura de saturación · %s', A.nombre);
        n1 = {sprintf('Presión manométrica referida a %s bar; eje logarítmico en presión absoluta.', num2es(PATM)), ...
              sprintf(['Temperaturas de saturación de %d a %d °C (cada escala termina 1 K por debajo ' ...
                       'de la temperatura crítica del fluido).'], A.Tmin, A.Tmax)};
    else
        tit = sprintf('Escala temperatura – presión de saturación · %s', A.nombre);
        n1 = {sprintf('Temperatura de saturación de %d a %d °C (eje lineal); presiones manométricas referidas a %s bar.', ...
                      A.Tmin, A.Tmax, num2es(PATM)), ...
              'Cada escala termina 1 K por debajo de la temperatura crítica del fluido.'};
    end
    text(ax, 0.6, Ht - 0.8, tit, 'FontSize', fsTit, 'FontWeight', 'bold', 'Color', [0.12 0.23 0.37]);
    notas = [n1, {sprintf(['Mezclas con glide %s %s K a 0 °C: rocío = vapor saturado (evaporador, ' ...
             'recalentamiento); burbuja = líquido saturado (condensador, subenfriamiento).'], ...
             char(8805), num2es(GLIDE_MIN))}];
    azeo = unique({cols([cols.mix] & ~[cols.par]).ref}, 'stable');
    if isempty(azeo)
        notas{end+1} = 'Propiedades: REFPROP vía refpropm.m.';
    else
        notas{end+1} = sprintf(['Mezclas casi azeotrópicas (%s): una sola columna (rocío). ' ...
                                'Propiedades: REFPROP vía refpropm.m.'], strjoin(azeo, ', '));
    end
    for i = 1:numel(notas)
        text(ax, 0.6, 2.25 - 0.5 * (i - 1), notas{i}, 'FontSize', fsNota, 'Color', cTxt, ...
             'Interpreter', 'none');
    end
end

%% =========================================================================
function [vals, lab, nivel] = etiquetas_presion(pmin, pmax, Y, sep, soloNiveles)
% Valores de presion bar(g) para marcas y etiquetas. Se etiquetan primero los
% valores redondos y despues los intermedios que quepan (separacion >= sep cm).
% Con soloNiveles = false se anaden marcas menores sin etiqueta.
    niv = { [-0.5 0 1 2 3 4 5 6 8 10 15 20 25 30 40 50], ...
            [-0.8 -0.6 -0.4 -0.2 0.5 1.5 2.5 3.5 4.5 7 9 12 14 16 18 22 35 45], ...
            [-0.9 -0.7 -0.3 -0.1 0.25 0.75 1.25 1.75 5.5 6.5 7.5 11 13 17 19 ...
             24 26 28 32 34 36 38 42 44 46 48] };
    vals = []; lab = false(0); nivel = [];
    for n = 1:numel(niv)
        v = niv{n}(niv{n} >= pmin & niv{n} <= pmax);
        for i = 1:numel(v)
            ok = all(abs(Y(v(i)) - Y(vals(lab))) >= sep);
            vals(end+1) = v(i); lab(end+1) = ok; nivel(end+1) = n; %#ok<AGROW>
        end
    end
    if ~soloNiveles
        menor = unique(round([-0.9:0.1:2, 2.2:0.2:5, 5.5:0.5:10, 11:1:30, 32:2:50] * 100) / 100);
        menor = menor(menor >= pmin & menor <= pmax & ~ismember(round(menor*100), round(vals*100)));
        vals  = [vals menor];  lab = [lab false(size(menor))];  nivel = [nivel 4 * ones(size(menor))];
    end
    [vals, o] = sort(vals);  lab = lab(o);  nivel = nivel(o);
end

function s = num2es(v)
    s = strrep(sprintf('%g', v), '.', ',');
    s = strrep(s, '-', char(8722));               % signo menos tipografico
end

function rgb = hex2rgb(h)
    rgb = sscanf(h(2:end), '%2x%2x%2x', [1 3]) / 255;
end
