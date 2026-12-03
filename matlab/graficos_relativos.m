%% GRAFICOS_RELATIVOS  Diagramas relativos al R290 por aplicacion
%  1) COP relativo vs capacidad volumetrica relativa
%       frio (climatizacion, refrigeracion, congelacion): COP/COP_R290 vs VCC/VCC_R290
%       bomba de calor:                                    COPh/COPh_R290 vs VCH/VCH_R290
%  2) Delta pk [bar] vs Delta Tdis [K] respecto al R290
%  Color del marcador segun clase de seguridad; aspa si GWP >= 150 (no
%  compatible F-Gas).
%
%  Lee resultados/comparativa_R290.mat (generado por comparativa_R290.m) y
%  guarda:
%    resultados/figuras/relativos/<aplicacion>_COP_VC.png
%    resultados/figuras/relativos/<aplicacion>_pk_Tdis.png
%    graficos_relativos.pdf   (todas las figuras, una por pagina)

clear; clc;
here = fileparts(mfilename('fullpath'));
matFile = fullfile(here, 'resultados', 'comparativa_R290.mat');
if ~exist(matFile, 'file')
    run(fullfile(here, 'comparativa_R290.m'));
end
load(matFile, 'apps');

outDir = fullfile(here, 'resultados', 'figuras', 'relativos');
if ~exist(outDir, 'dir'), mkdir(outDir); end
pdfFile = fullfile(here, 'graficos_relativos.pdf');
if exist(pdfFile, 'file'), delete(pdfFile); end

GWP_LIM = 150;          % por encima: "No compatible F-Gas"

primera = true;
for a = 1:numel(apps)
    A = apps(a);  T = A.T;
    i0 = find(strcmp(T.Refrigerante, 'R290'), 1);
    if strcmp(A.base, 'frio')
        x = T.VCC / T.VCC(i0);   y = T.COP / T.COP(i0);
        xl = 'Capacidad frigorífica volumétrica relativa VCC/VCC_{R290} (-)';
        yl = 'COP relativo COP/COP_{R290} (-)';
    else
        x = T.VCH / T.VCH(i0);   y = T.COPh / T.COPh(i0);
        xl = 'Capacidad calorífica volumétrica relativa VCH/VCH_{R290} (-)';
        yl = 'COP_h relativo COP_h/COP_{h,R290} (-)';
    end
    crit = 'burbuja';
    if strcmp(A.modo, 'bc'), crit = 'rocío'; end
    tit = sprintf('%s (t_o = %g ºC, t_k = %g ºC %s)', A.nombre, A.to, A.tk, crit);

    f1 = diagrama(x, y, [1 1], T, i0, tit, xl, yl, GWP_LIM);
    f2 = diagrama(T.Tdis - T.Tdis(i0), T.pk - T.pk(i0), [0 0], T, i0, tit, ...
                  '\Delta T_{dis} (K)', '\Delta p_k (bar)', GWP_LIM);

    exportgraphics(f1, fullfile(outDir, [A.id '_COP_VC.png']),  'Resolution', 200);
    exportgraphics(f2, fullfile(outDir, [A.id '_pk_Tdis.png']), 'Resolution', 200);
    exportgraphics(f1, pdfFile, 'ContentType', 'vector', 'Append', ~primera);
    exportgraphics(f2, pdfFile, 'ContentType', 'vector', 'Append', true);
    primera = false;
    close([f1 f2]);
    fprintf('%s: figuras generadas\n', A.nombre);
end
fprintf('PDF generado: %s\n', pdfFile);


%% =========================================================================
function fig = diagrama(x, y, c0, T, i0, tit, xl, yl, GWP_LIM)
    clases = {'A3',  [0.86 0.13 0.13]
              'A2L', [1.00 0.84 0.05]
              'B2L', [1.00 0.55 0.10]
              'A1',  [0.15 0.60 0.20]};
    FS = 13;                                  % etiquetas de los puntos

    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', 'Position', [0 0 1180 720]);
    ax = axes(fig, 'Units', 'pixels', 'Position', [85 70 720 610]);
    hold(ax, 'on'); box(ax, 'on'); grid(ax, 'on');
    set(ax, 'FontSize', 11, 'FontWeight', 'bold', 'LineWidth', 0.8, ...
            'GridColor', [0.85 0.85 0.85], 'GridAlpha', 1);

    % limites: centro (R290) siempre visible, con margen para las etiquetas
    xs = [x(:); c0(1)];  ys = [y(:); c0(2)];
    rx = max(xs) - min(xs);  ry = max(ys) - min(ys);
    if rx == 0, rx = 1; end
    if ry == 0, ry = 1; end
    xlim(ax, [min(xs) - 0.10*rx, max(xs) + 0.22*rx]);
    ylim(ax, [min(ys) - 0.10*ry, max(ys) + 0.10*ry]);

    % ejes por el R290
    plot(ax, xlim(ax), c0(2) * [1 1], 'k-', 'LineWidth', 1);
    plot(ax, c0(1) * [1 1], ylim(ax), 'k-', 'LineWidth', 1);

    % puntos
    n = numel(x);
    for i = 1:n
        if i == i0, continue, end
        col = clases{strcmp(clases(:,1), T.Clase{i}), 2};
        plot(ax, x(i), y(i), 'o', 'MarkerSize', 11, 'MarkerFaceColor', col, ...
             'MarkerEdgeColor', 'k', 'LineWidth', 1);
        if T.GWP(i) >= GWP_LIM
            plot(ax, x(i), y(i), 'kx', 'MarkerSize', 8, 'LineWidth', 1.6);
        end
    end
    plot(ax, c0(1), c0(2), 'o', 'MarkerSize', 22, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');

    % etiquetas sin solapes
    colocar_etiquetas(ax, x, y, T.Refrigerante, i0, FS, c0);

    xlabel(ax, xl, 'FontSize', 12, 'FontWeight', 'bold');
    ylabel(ax, yl, 'FontSize', 12, 'FontWeight', 'bold');
    title(ax, tit, 'FontSize', 12.5, 'FontWeight', 'bold');

    % leyenda (solo las clases presentes)
    h = gobjects(0); txt = {};
    for k = 1:size(clases, 1)
        if any(strcmp(T.Clase(setdiff(1:height(T), i0)), clases{k,1}))
            h(end+1) = plot(ax, NaN, NaN, 'o', 'MarkerSize', 11, 'MarkerFaceColor', clases{k,2}, ...
                            'MarkerEdgeColor', 'k'); %#ok<AGROW>
            txt{end+1} = clases{k,1}; %#ok<AGROW>
        end
    end
    if any(T.GWP >= GWP_LIM)
        h(end+1) = plot(ax, NaN, NaN, 'kx', 'MarkerSize', 9, 'LineWidth', 1.6);
        txt{end+1} = sprintf('No compatible F-Gas (GWP \\geq %d)', GWP_LIM);
    end
    h(end+1) = plot(ax, NaN, NaN, 'o', 'MarkerSize', 12, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
    txt{end+1} = 'R290 (referencia)';
    lg = legend(ax, h, txt, 'FontSize', 11, 'FontWeight', 'normal', 'Box', 'on');
    lg.Units = 'pixels';
    lg.Position(1:2) = [820, 680 - lg.Position(4)];
end

function colocar_etiquetas(ax, x, y, nom, i0, FS, c0)
% Prueba posiciones alrededor de cada punto y elige la primera sin solape
% con etiquetas ya colocadas ni con otros marcadores.
    drawnow;
    xl = xlim(ax); yl = ylim(ax);
    pos = get(ax, 'Position');
    px = @(v) (v - xl(1)) / diff(xl) * pos(3);           % data -> pixel
    py = @(v) (v - yl(1)) / diff(yl) * pos(4);
    P  = [px(x(:)) py(y(:))];
    r  = 9 * ones(numel(x), 1);  r(i0) = 15;              % radio marcador [px]

    % desplazamientos candidatos [dx dy] en px y alineacion
    cand = { [ 12   0], 'left',   'middle'
             [-12   0], 'right',  'middle'
             [ 10  14], 'left',   'bottom'
             [ 10 -14], 'left',   'top'
             [-10  14], 'right',  'bottom'
             [-10 -14], 'right',  'top'
             [  0  16], 'center', 'bottom'
             [  0 -16], 'center', 'top'
             [ 22   0], 'left',   'middle'
             [ 12  26], 'left',   'bottom'
             [ 12 -26], 'left',   'top' };
    if numel(x) >= i0 && ~isempty(i0)
        orden = [i0, setdiff(1:numel(x), i0)];
    else
        orden = 1:numel(x);
    end
    cajas = zeros(0, 4);                                   % [x1 y1 x2 y2] px
    for i = orden
        best = []; bestOv = Inf;
        for k = 1:size(cand, 1)
            d = cand{k,1};
            if i == i0, d = d * 1.6; end
            w = 0.62 * FS * numel(nom{i}) + 4;  h = 1.35 * FS;
            switch cand{k,2}
                case 'left',   x1 = P(i,1) + d(1);
                case 'right',  x1 = P(i,1) + d(1) - w;
                otherwise,     x1 = P(i,1) + d(1) - w/2;
            end
            switch cand{k,3}
                case 'bottom', y1 = P(i,2) + d(2);
                case 'top',    y1 = P(i,2) + d(2) - h;
                otherwise,     y1 = P(i,2) + d(2) - h/2;
            end
            b = [x1 y1 x1 + w y1 + h];
            ov = solape(b, cajas) + solape_puntos(b, P, r) + cruce_ejes(b, px(c0(1)), py(c0(2)));
            if b(1) < 0 || b(3) > pos(3) || b(2) < 0 || b(4) > pos(4), ov = ov + 1e4; end
            if ov < bestOv, bestOv = ov; best = {d, cand{k,2}, cand{k,3}, b}; end
            if ov == 0, break, end
        end
        cajas(end+1, :) = best{4}; %#ok<AGROW>
        xd = xl(1) + (P(i,1) + best{1}(1)) / pos(3) * diff(xl);
        yd = yl(1) + (P(i,2) + best{1}(2)) / pos(4) * diff(yl);
        text(ax, xd, yd, nom{i}, 'FontSize', FS, 'FontWeight', 'bold', ...
             'HorizontalAlignment', best{2}, 'VerticalAlignment', best{3});
    end
end

function a = solape(b, C)
    if isempty(C), a = 0; return, end
    w = max(0, min(b(3), C(:,3)) - max(b(1), C(:,1)));
    h = max(0, min(b(4), C(:,4)) - max(b(2), C(:,2)));
    a = sum(w .* h);
end

function a = solape_puntos(b, P, r)
    C = [P(:,1) - r, P(:,2) - r, P(:,1) + r, P(:,2) + r];
    a = solape(b, C);
end

function a = cruce_ejes(b, cx, cy)
% Penaliza las etiquetas que cruzan los ejes que pasan por el R290.
    a = 0;
    if b(1) < cx && cx < b(3), a = a + 6 * (b(4) - b(2)); end
    if b(2) < cy && cy < b(4), a = a + 6 * (b(3) - b(1)); end
end
