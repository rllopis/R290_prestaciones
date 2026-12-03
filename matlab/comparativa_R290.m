%% COMPARATIVA_R290  Prestaciones del R290 frente a refrigerantes sinteticos
%  en climatizacion, bomba de calor, refrigeracion (media temperatura) y
%  congelacion (baja temperatura), con ciclo_simple.m (REFPROP via refpropm.m).
%
%  Genera en la carpeta del script:
%    resultados/comparativa_R290.xlsx       tablas (una hoja por aplicacion)
%    resultados/<aplicacion>.csv            tablas en CSV
%    resultados/figuras/<aplicacion>.png    graficos comparativos
%    resultados/comparativa_R290.html       informe (fuente del PDF)
%    comparativa_R290.pdf                   informe con descripcion y tablas
%
%  Diametros: diametro interior para la velocidad del refrigerante w de
%  cada linea (aspiracion, descarga, liquido), con el caudal masico que da
%  la potencia de referencia Qref
%  (frigorifica en climatizacion/refrigeracion, calorifica en bomba de calor):
%       m = Qref/q      d = sqrt(4*m*v/(pi*w))

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(here);
if exist('C:\REFPROPGIT', 'dir'), addpath('C:\REFPROPGIT'); end
warning('off', 'all');                         % avisos de loadlibrary (ACTVYdll)

outDir = fullfile(here, 'resultados');
figDir = fullfile(outDir, 'figuras');
if ~exist(figDir, 'dir'), mkdir(figDir); end

%% ---- hipotesis comunes ------------------------------------------------
RU   = 5;       % recalentamiento util [K]
SUB  = 3;       % subenfriamiento [K]
Rend = 0.7;     % rendimiento global del compresor [-]
w    = [10 10 1];   % velocidad en tuberias [m/s]: aspiracion, descarga, liquido
Qref = 10;      % potencia de referencia para caudal y diametros [kW]

% geometria sencilla para estimar la carga de refrigerante (igual para todos)
geo.L    = [10 3 10];   % longitud de lineas [m]: aspiracion, descarga, liquido
geo.Dihx = 8e-3;        % diametro interior del tubo de los intercambiadores [m] (3/8")
geo.Lhx  = 4;           % longitud de tubo por kW intercambiado [m/kW] (evaporador y condensador)

%% ---- catalogo de refrigerantes ----------------------------------------
%  etiqueta, nombre REFPROP, clase de seguridad, GWP100 (AR4)
F = {
    'R290',        'propane',   'A3',     3
    'R410A',       'R410A.MIX', 'A1',  2088
    'R32',         'R32',       'A2L',  675
    'R407C',       'R407C.MIX', 'A1',  1774
    'R22',         'R22',       'A1',  1810
    'R454B',       'R454B.MIX', 'A2L',  466
    'R452B',       'R452B.MIX', 'A2L',  698
    'R134a',       'R134a',     'A1',  1430
    'R454C',       'R454C.MIX', 'A2L',  148
    'R455A',       'R455A.MIX', 'A2L',  148
    'R513A',       'R513A.MIX', 'A1',   631
    'R1234ze(E)',  'R1234ZEE',  'A2L',    7
    'R404A',       'R404A.MIX', 'A1',  3922
    'R507A',       'R507A.MIX', 'A1',  3985
    'R407A',       'R407A.MIX', 'A1',  2107
    'R407F',       'R407F.MIX', 'A1',  1825
    'R448A',       'R448A.MIX', 'A1',  1387
    'R449A',       'R449A.MIX', 'A1',  1397
    'R450A',       'R450A.MIX', 'A1',   605
    'R452A',       'R452A.MIX', 'A1',  2140
    };

%% ---- aplicaciones -----------------------------------------------------
apps = struct([]);

apps(1).id      = 'climatizacion';
apps(1).nombre  = 'Climatización (aire-aire)';
apps(1).to = 5;   apps(1).tk = 45;  apps(1).modo = 'ref';  apps(1).base = 'frio';
apps(1).fluidos = {'R290','R410A','R32','R407C','R22','R454B','R452B'};
apps(1).equipos = 'Split, compactos, portátiles y rooftops.';

apps(2).id      = 'bomba_calor';
apps(2).nombre  = 'Bomba de calor (aire-agua)';
apps(2).to = -5;  apps(2).tk = 50;  apps(2).modo = 'bc';   apps(2).base = 'calor';
apps(2).fluidos = {'R290','R410A','R32','R407C','R134a','R454B','R454C','R455A','R513A','R1234ze(E)'};
apps(2).equipos = 'Aerotermia para calefacción y ACS, monobloque y split.';

apps(3).id      = 'refrigeracion';
apps(3).nombre  = 'Refrigeración (media temperatura)';
apps(3).to = -10; apps(3).tk = 40;  apps(3).modo = 'ref';  apps(3).base = 'frio';
apps(3).fluidos = {'R290','R134a','R404A','R507A','R407A','R407F','R448A','R449A','R450A','R513A','R454C','R455A'};
apps(3).equipos = 'Vitrinas plug-in, cámaras de conservación y enfriadoras.';

apps(4).id      = 'congelacion';
apps(4).nombre  = 'Congelación (baja temperatura)';
apps(4).to = -35; apps(4).tk = 40;  apps(4).modo = 'ref';  apps(4).base = 'frio';
apps(4).fluidos = {'R290','R404A','R507A','R407F','R452A','R448A','R449A','R454C','R455A'};
apps(4).equipos = 'Congeladores plug-in, cámaras y murales de congelados.';

% comentarios del informe (se redactan a la vista de los resultados)
apps(1).comentario = '';
apps(2).comentario = '';
apps(3).comentario = '';
apps(4).comentario = '';
if exist(fullfile(here, 'comentarios_comparativa.m'), 'file')
    apps = comentarios_comparativa(apps);
end

%% ---- calculo ----------------------------------------------------------
xlsFile = fullfile(outDir, 'comparativa_R290.xlsx');
if exist(xlsFile, 'file'), delete(xlsFile); end

for a = 1:numel(apps)
    A  = apps(a);
    n  = numel(A.fluidos);
    T  = table();
    T.Refrigerante = A.fluidos(:);
    T.Clase = cell(n,1);
    T.GWP   = nan(n,1);
    vars = {'po','pk','t','glide_k','Tdis','vsuc','qo','qk','COP','COPh', ...
            'VCC','VCH','m','d_asp','d_des','d_liq','dCOP','dVC', ...
            'M_asp','M_des','M_liq','M_evap','M_cond','M_tot','M_esp','dM','tCO2e'};
    for v = 1:numel(vars), T.(vars{v}) = nan(n,1); end

    for i = 1:n
        k = find(strcmp(F(:,1), A.fluidos{i}), 1);
        T.Clase{i} = F{k,3};
        T.GWP(i)   = F{k,4};
        r = ciclo_simple(F{k,2}, [], A.to, A.tk, RU, SUB, Rend, A.modo);
        if ~r.ok
            fprintf('  %s / %s: %s\n', A.nombre, A.fluidos{i}, r.err);
            continue
        end
        if strcmp(A.base, 'frio'), m = Qref / r.qo; else, m = Qref / r.qk; end
        dia = @(vesp, wl) 1e3 * sqrt(4 * m * vesp / (pi * wl)); % mm
        T.po(i)   = r.po;    T.pk(i)  = r.pk;    T.t(i)    = r.t;
        T.glide_k(i) = r.glide_k;                T.Tdis(i) = r.Tdis;
        T.vsuc(i) = r.vsuc;  T.qo(i)  = r.qo;    T.qk(i)   = r.qk;
        T.COP(i)  = r.COP;   T.COPh(i)= r.COPh;
        T.VCC(i)  = r.VCC;   T.VCH(i) = r.VCH;
        T.m(i)    = m * 1e3;                                    % g/s
        T.d_asp(i) = dia(r.vsuc, w(1));
        T.d_des(i) = dia(r.vdis, w(2));
        T.d_liq(i) = dia(r.vliq, w(3));

        % carga de refrigerante estimada [kg]
        Qo = m * r.qo;  Qk = m * r.qk;                          % kW
        M = carga_ciclo(F{k,2}, r, [T.d_asp(i) T.d_des(i) T.d_liq(i)] / 1e3, Qo, Qk, geo);
        T.M_asp(i) = M.asp;  T.M_des(i) = M.des;  T.M_liq(i) = M.liq;
        T.M_evap(i) = M.evap;  T.M_cond(i) = M.cond;
        T.M_tot(i) = M.tot;
        T.M_esp(i) = 1e3 * M.tot / Qref;                        % g/kW
        T.tCO2e(i) = M.tot * T.GWP(i) / 1e3;                    % t CO2-eq
    end
    T.dM = 100 * (T.M_tot / T.M_tot(1) - 1);

    % variacion relativa al R290 (COP y capacidad volumetrica de la aplicacion)
    if strcmp(A.base, 'frio'), c = T.COP; vc = T.VCC; else, c = T.COPh; vc = T.VCH; end
    T.dCOP = 100 * (c  / c(1)  - 1);
    T.dVC  = 100 * (vc / vc(1) - 1);

    % limite temporal de uso segun el Reglamento (UE) 2024/573
    T.FGas_nuevo = cell(n,1);
    T.FGas_mant  = cell(n,1);
    for i = 1:n
        [T.FGas_nuevo{i}, T.FGas_mant{i}] = limite_fgas(A.id, T.Refrigerante{i}, T.GWP(i));
    end

    apps(a).T = T;
    writetable(T, fullfile(outDir, [A.id '.csv']));
    writetable(T, xlsFile, 'Sheet', A.id);

    figFile = fullfile(figDir, [A.id '.png']);
    figura_aplicacion(T, A, figFile, RU, SUB, Rend, w, Qref);
    apps(a).fig = figFile;
    figCarga = fullfile(figDir, [A.id '_carga.png']);
    figura_carga(T, A, figCarga, Qref);
    apps(a).figCarga = figCarga;
    fprintf('%s: %d refrigerantes calculados\n', A.nombre, sum(~isnan(T.COP)));
end

save(fullfile(outDir, 'comparativa_R290.mat'), 'apps', 'RU', 'SUB', 'Rend', 'w', 'Qref', 'geo');

%% ---- informe HTML -> PDF ----------------------------------------------
htmlFile = fullfile(outDir, 'comparativa_R290.html');
pdfFile  = fullfile(here, 'comparativa_R290.pdf');
escribir_informe(htmlFile, apps, RU, SUB, Rend, w, Qref, geo);
html_a_pdf(htmlFile, pdfFile);


%% =======================================================================
function M = carga_ciclo(name, r, d, Qo, Qk, geo)
% Carga de refrigerante = suma de volumen interno x densidad media.
%  Lineas: tubo de diametro d (m) y longitud geo.L; densidad del punto 1, 2 o 3.
%  Intercambiadores: tubo de diametro geo.Dihx y geo.Lhx m por kW
%  intercambiado. Cada zona ocupa una fraccion de longitud igual a su
%  fraccion de calor (flujo de calor uniforme). Zonas bifasicas: densidad
%  media con la fraccion de huecos de Zivi, alfa = 1/(1 + (1-x)/x (rv/rl)^(2/3)),
%  integrada en titulo; zonas monofasicas: media de entrada y salida.
    rp = @(prop, a, va, b, vb) refpropm(prop, a, va, b, vb, name);
    po = r.po * 100;  pk = r.pk * 100;                           % kPa
    h  = r.estados.h_kJkg * 1e3;  D = r.estados.D_kgm3;
    h1 = h(1);  h2 = h(3);  h3 = h(4);  h4 = h(5);
    d1 = D(1);  d2 = D(3);  d3 = D(4);
    [hlo, dlo] = rp('HD', 'P', po, 'Q', 0);  [hvo, dvo] = rp('HD', 'P', po, 'Q', 1);
    [hlk, dlk] = rp('HD', 'P', pk, 'Q', 0);  [hvk, dvk] = rp('HD', 'P', pk, 'Q', 1);

    Aint = @(di) pi / 4 * di.^2;
    M.asp = Aint(d(1)) * geo.L(1) * d1;
    M.des = Aint(d(2)) * geo.L(2) * d2;
    M.liq = Aint(d(3)) * geo.L(3) * d3;

    % evaporador: bifasico x4 -> 1 y recalentamiento hasta el punto 1
    x4  = (h4 - hlo) / (hvo - hlo);
    fTP = (hvo - h4) / (h1 - h4);
    rhoE = fTP * rho_bifasica(x4, 1, dlo, dvo) + (1 - fTP) * (dvo + d1) / 2;
    M.evap = Aint(geo.Dihx) * geo.Lhx * Qo * rhoE;

    % condensador: desrecalentamiento, condensacion y subenfriamiento
    fDS = (h2 - hvk) / (h2 - h3);
    fTP = (hvk - hlk) / (h2 - h3);
    fSC = (hlk - h3) / (h2 - h3);
    rhoC = fDS * (d2 + dvk) / 2 + fTP * rho_bifasica(0, 1, dlk, dvk) + fSC * (dlk + d3) / 2;
    M.cond = Aint(geo.Dihx) * geo.Lhx * Qk * rhoC;

    M.rhoE = rhoE;  M.rhoC = rhoC;
    M.tot = M.asp + M.des + M.liq + M.evap + M.cond;
end

function rho = rho_bifasica(xa, xb, rl, rv)
% Densidad media en un tramo bifasico con titulo lineal entre xa y xb (Zivi).
    x = linspace(max(xa, 1e-6), min(xb, 1 - 1e-6), 400);
    alfa = 1 ./ (1 + (1 - x) ./ x .* (rv / rl)^(2/3));
    rho = trapz(x, alfa * rv + (1 - alfa) * rl) / (x(end) - x(1));
end

function figura_carga(T, A, file, Qref)
% Izquierda: carga por componente (barras apiladas). Derecha: carga especifica.
    comp  = {'M_liq', 'M_cond', 'M_evap', 'M_asp', 'M_des'};
    nomC  = {'Línea de líquido', 'Condensador', 'Evaporador', 'Línea de aspiración', 'Línea de descarga'};
    colC  = [ 42 120 214; 27 175 122; 237 161 0; 98 80 214; 232 123 164] / 255;
    cR290 = [235 104 52] / 255;  cOtro = [168 167 160] / 255;  cTxt = [82 81 78] / 255;
    n = height(T);
    lab = T.Refrigerante;  lab(strcmp(lab, 'R290')) = {'\bfR290'};
    if strcmp(A.base, 'frio'), qtxt = 'frigorífica'; else, qtxt = 'calorífica'; end

    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', 'Position', [0 0 1700 560]);
    tl = tiledlayout(fig, 1, 5, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, sprintf('%s · carga de refrigerante estimada (potencia %s de %g kW)', A.nombre, qtxt, Qref), ...
          'FontSize', 14, 'Color', [.1 .1 .1]);

    ax = nexttile(tl, [1 3]);
    Mk = zeros(n, numel(comp));
    for k = 1:numel(comp), Mk(:,k) = T.(comp{k}); end
    b = barh(ax, 1:n, Mk, 0.62, 'stacked', 'EdgeColor', 'w', 'LineWidth', 1);
    for k = 1:numel(comp), b(k).FaceColor = colC(k,:); end
    hold(ax, 'on');
    tot = sum(Mk, 2);
    for i = 1:n
        text(ax, tot(i) + 0.012 * max(tot), i, strrep(sprintf('%.2f kg', tot(i)), '.', ','), ...
             'FontSize', 9, 'Color', cTxt, 'VerticalAlignment', 'middle');
    end
    xlim(ax, [0 max(tot) * 1.14]);
    set(ax, 'YDir', 'reverse', 'YTick', 1:n, 'YTickLabel', lab, 'TickLabelInterpreter', 'tex', ...
        'TickLength', [0 0], 'Box', 'off', 'FontSize', 10, 'XGrid', 'on', 'GridColor', [.88 .88 .86], ...
        'GridAlpha', 1, 'XColor', cTxt, 'YColor', cTxt);
    xt = get(ax, 'XTick');  set(ax, 'XTick', xt, 'XTickLabel', strrep(compose('%g', xt), '.', ','));
    xlabel(ax, 'Carga [kg]', 'FontSize', 10.5);
    legend(ax, b, nomC, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off', 'FontSize', 10);

    ax2 = nexttile(tl, [1 2]);
    b2 = barh(ax2, 1:n, T.M_esp, 0.62, 'FaceColor', 'flat', 'EdgeColor', 'none');
    b2.CData = repmat(cOtro, n, 1);  b2.CData(strcmp(T.Refrigerante, 'R290'), :) = cR290;
    hold(ax2, 'on');
    for i = 1:n
        text(ax2, T.M_esp(i) + 0.015 * max(T.M_esp), i, sprintf('%.0f', T.M_esp(i)), ...
             'FontSize', 9, 'Color', cTxt, 'VerticalAlignment', 'middle');
    end
    xlim(ax2, [0 max(T.M_esp) * 1.18]);
    set(ax2, 'YDir', 'reverse', 'YTick', 1:n, 'YTickLabel', lab, 'TickLabelInterpreter', 'tex', ...
        'TickLength', [0 0], 'Box', 'off', 'FontSize', 10, 'XGrid', 'on', 'GridColor', [.88 .88 .86], ...
        'GridAlpha', 1, 'XColor', cTxt, 'YColor', cTxt);
    xlabel(ax2, sprintf('Carga específica [g/kW %s]', qtxt), 'FontSize', 10.5);
    exportgraphics(fig, file, 'Resolution', 160);
    close(fig);
end


%% =======================================================================
function figura_aplicacion(T, A, file, RU, SUB, Rend, w, Qref)
    cR290 = [235 104  52] / 255;               % naranja: R290
    cOtro = [168 167 160] / 255;               % gris: resto
    cTxt  = [ 82  81  78] / 255;
    cGrid = [225 224 220] / 255;

    if strcmp(A.base, 'frio')
        mCOP = {'COP', 'COP', '-', '%.2f', false};
    else
        mCOP = {'COPh', 'COP_h', '-', '%.2f', false};
    end
    M = { 'po',   'p_o evaporación',          'bar',   '%.2f', false
          'pk',   'p_k condensación',         'bar',   '%.1f', false
          't',    'Relación de compresión',   '-',     '%.2f', false
          mCOP{:}
          'VCC',  'VCC',                      'kJ/m^3','%.0f', false
          'VCH',  'VCH',                      'kJ/m^3','%.0f', false
          'Tdis', 'T descarga',               '°C',    '%.1f', false
          'vsuc', 'v aspiración',             'm^3/kg','%.4f', false
          'd_asp','Ø aspiración',             'mm',    '%.1f', false
          'd_des','Ø descarga',               'mm',    '%.1f', false
          'd_liq','Ø línea de líquido',       'mm',    '%.1f', false
          'GWP',  'GWP_{100} (AR4, escala log)', '-',  '%g',   true };

    lab = T.Refrigerante;
    lab(strcmp(lab, 'R290')) = {'\bfR290'};
    n = height(T);

    fig = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', ...
                 'Position', [0 0 1700 1050]);
    tl = tiledlayout(fig, 3, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
    crit = 'rocío/burbuja';
    if strcmp(A.modo, 'bc'), crit = 'rocío/rocío'; end
    title(tl, sprintf('%s  ·  t_o = %g °C, t_k = %g °C (%s)  ·  RU = %g K, SUB = %g K, \\eta = %s', ...
          A.nombre, A.to, A.tk, crit, RU, SUB, strrep(sprintf('%g', Rend), '.', ',')), ...
          'FontSize', 14, 'Color', [.1 .1 .1]);
    if strcmp(A.base, 'frio'), qtxt = 'frigorífica'; else, qtxt = 'calorífica'; end
    subtitle(tl, sprintf(['Diámetros interiores para w = %s / %s / %s m/s (aspiración / descarga / ' ...
          'líquido) y potencia %s de %g kW'], strrep(sprintf('%g', w(1)), '.', ','), ...
          strrep(sprintf('%g', w(2)), '.', ','), strrep(sprintf('%g', w(3)), '.', ','), qtxt, Qref), ...
          'FontSize', 11, 'Color', cTxt);

    for j = 1:size(M, 1)
        ax = nexttile(tl);
        val = T.(M{j,1});
        b = barh(ax, 1:n, val, 0.62, 'FaceColor', 'flat', 'EdgeColor', 'none');
        b.CData = repmat(cOtro, n, 1);
        b.CData(strcmp(T.Refrigerante, 'R290'), :) = cR290;
        hold(ax, 'on');
        vmax = max(val, [], 'omitnan');
        for i = 1:n
            if isnan(val(i)), continue, end
            if M{j,5}, xt = val(i) * 1.25; else, xt = val(i) + 0.02 * vmax; end
            text(ax, xt, i, strrep(sprintf(M{j,4}, val(i)), '.', ','), ...
                 'FontSize', 8, 'Color', cTxt, 'VerticalAlignment', 'middle');
        end
        if M{j,5}
            set(ax, 'XScale', 'log');
            xlim(ax, [1 vmax * 20]);
        else
            xlim(ax, [0 vmax * 1.30]);
            xt = get(ax, 'XTick');
            set(ax, 'XTick', xt, 'XTickLabel', strrep(compose('%g', xt), '.', ','));
        end
        set(ax, 'YDir', 'reverse', 'YTick', 1:n, 'YTickLabel', lab, ...
            'TickLabelInterpreter', 'tex', 'TickLength', [0 0], 'Box', 'off', ...
            'FontSize', 9, 'XColor', cTxt, 'YColor', cTxt, 'XGrid', 'on', ...
            'GridColor', cGrid, 'GridAlpha', 1, 'Layer', 'bottom');
        ylim(ax, [0.4 n + 0.6]);
        title(ax, sprintf('%s  [%s]', M{j,2}, M{j,3}), 'FontWeight', 'normal', ...
              'FontSize', 10.5, 'Color', [.1 .1 .1]);
    end
    exportgraphics(fig, file, 'Resolution', 160);
    close(fig);
end

%% =======================================================================
function s = fmt(x, f)
    if isnan(x), s = '—'; else, s = strrep(sprintf(f, x), '.', ','); end
end

function escribir_informe(file, apps, RU, SUB, Rend, w, Qref, geo)
    css = [ ...
     '@page{size:A4 landscape;margin:12mm 12mm 12mm 12mm}' ...
     'body{font-family:"Segoe UI",Arial,sans-serif;color:#1d1d1b;font-size:10pt;line-height:1.4}' ...
     'h1{font-size:19pt;margin:0 0 2mm;color:#1f3a5f}' ...
     'h2{font-size:14pt;color:#1f3a5f;margin:5mm 0 2mm;border-bottom:1.5px solid #1f3a5f;padding-bottom:1mm}' ...
     'h3{font-size:11pt;color:#1f3a5f;margin:4mm 0 1.5mm}' ...
     '.sub{color:#52514e;margin-bottom:4mm}' ...
     'table{border-collapse:collapse;width:100%;font-size:7.6pt;margin:1mm 0 2mm}' ...
     'td.fg,th.fg{white-space:normal;text-align:left;width:52mm;font-size:7.2pt;line-height:1.25}' ...
     'th{background:#1f3a5f;color:#fff;font-weight:600;padding:3px 4px;text-align:center}' ...
     'td{padding:2.5px 4px;border-bottom:1px solid #dcdad5;text-align:right;white-space:nowrap}' ...
     'td:first-child,td:nth-child(2){text-align:left}' ...
     'tr.r290 td{background:#fde8de;font-weight:600}' ...
     '.nota{font-size:8.3pt;color:#52514e}' ...
     '.pb{page-break-before:always}' ...
     'img{width:100%;display:block;margin-top:2mm}' ...
     'ul{margin:1mm 0 2mm 5mm;padding-left:4mm}' ...
     '.cond td:first-child{text-align:left}' ];

    h = {};
    h{end+1} = ['<!DOCTYPE html><html lang="es"><head><meta charset="utf-8">' ...
                '<title>Comparativa R290</title><style>' css '</style></head><body>'];
    h{end+1} = '<h1>Prestaciones del R290 frente a refrigerantes sintéticos</h1>';
    h{end+1} = sprintf(['<div class="sub">Ciclo simple de compresión de vapor · REFPROP vía refpropm.m · ' ...
                        'función ciclo_simple.m · %s</div>'], char(datetime('today','Format','dd/MM/yyyy')));

    h{end+1} = '<h2>1. Objetivo y método</h2>';
    h{end+1} = ['<p>Se comparan las prestaciones teóricas del R290 (propano) con las de los refrigerantes ' ...
                'sintéticos (HFC, HCFC y mezclas HFO/HFC) a los que puede sustituir en cuatro aplicaciones: ' ...
                'climatización, bomba de calor, refrigeración a temperatura media y congelación. ' ...
                'Para cada fluido se calcula un ciclo simple con la función <i>ciclo_simple.m</i>, ' ...
                'que obtiene las propiedades con REFPROP.</p>'];
    h{end+1} = '<ul>';
    h{end+1} = sprintf(['<li><b>Hipótesis comunes:</b> recalentamiento útil RU = %g K sobre el rocío a p<sub>o</sub>; ' ...
                        'subenfriamiento SUB = %g K bajo la burbuja a p<sub>k</sub>; rendimiento global del compresor ' ...
                        '&eta; = %s aplicado a la compresión; expansión isentálpica; sin pérdidas de carga ni ' ...
                        'intercambio en líneas.</li>'], RU, SUB, fmt(Rend,'%g'));
    h{end+1} = ['<li><b>Criterio de presiones con glide:</b> t<sub>o</sub> es siempre la temperatura de rocío ' ...
                'del evaporador. En climatización, refrigeración y congelación t<sub>k</sub> es la temperatura de ' ...
                'burbuja del condensador (modo <i>ref</i>, criterio del Excel); en bomba de calor t<sub>k</sub> es ' ...
                'la de rocío (modo <i>bc</i>), para comparar a la misma temperatura de entrega. En fluidos puros ' ...
                'ambos criterios coinciden.</li>'];
    h{end+1} = sprintf(['<li><b>Diámetros de tubería:</b> diámetro interior para una velocidad del refrigerante ' ...
                        'de %s m/s en aspiración (punto 1), %s m/s en descarga (punto 2) y %s m/s en la línea ' ...
                        'de líquido (punto 3), con el caudal másico que da %g kW de potencia frigorífica (potencia ' ...
                        'calorífica en bomba de calor): &#7745; = Q/q, d = &radic;(4&middot;&#7745;&middot;v / ' ...
                        '(&pi;&middot;w)). Son velocidades de diseño habituales; el dimensionado definitivo se hace ' ...
                        'por pérdida de carga (&asymp; 1 K en aspiración y descarga, &asymp; 0,5 K en líquido) y ' ...
                        'comprobando la velocidad mínima de retorno de aceite.</li>'], ...
                        fmt(w(1),'%g'), fmt(w(2),'%g'), fmt(w(3),'%g'), Qref);
    h{end+1} = ['<li><b>Variaciones relativas:</b> &Delta;COP y &Delta;VC son la diferencia porcentual frente al ' ...
                'R290 del COP y de la capacidad volumétrica de la aplicación (VCC en frío, COP<sub>h</sub> y ' ...
                'VCH en bomba de calor). Un valor positivo indica que el fluido supera al R290.</li>'];
    Vhx = pi / 4 * geo.Dihx^2 * geo.Lhx * 1e3;                 % L/kW
    h{end+1} = sprintf(['<li><b>Carga de refrigerante estimada:</b> suma del volumen interno de cada componente ' ...
                        'por la densidad media del refrigerante en él, con una geometría sencilla e igual para ' ...
                        'todos los fluidos. Líneas: los diámetros calculados, con %g m de aspiración, %g m de ' ...
                        'descarga y %g m de líquido; con la velocidad fijada, la carga de una línea es ' ...
                        '&#7745;&middot;L/w, independiente de la densidad, y solo depende del caudal másico. Intercambiadores: tubo liso de diámetro interior %s mm y ' ...
                        '%g m de tubo por kW intercambiado (%s L/kW), en el evaporador sobre Q<sub>o</sub> y en el ' ...
                        'condensador sobre Q<sub>k</sub>. Cada zona del intercambiador (recalentamiento, ' ...
                        'desrecalentamiento, cambio de fase, subenfriamiento) ocupa una fracción de tubo igual a su ' ...
                        'fracción de calor. En las zonas bifásicas la densidad media se obtiene integrando en el título ' ...
                        'la fracción de huecos de Zivi, &alpha; = 1/[1 + (1&minus;x)/x&middot;(&rho;<sub>v</sub>/' ...
                        '&rho;<sub>l</sub>)<sup>2/3</sup>]; en las monofásicas se toma la media de entrada y salida. ' ...
                        'No se incluyen el compresor (refrigerante disuelto en el aceite) ni recipiente de líquido. ' ...
                        'La carga específica se refiere a la potencia de la aplicación (%g kW frigoríficos, o ' ...
                        'caloríficos en bomba de calor) y la carga en t CO<sub>2</sub>-eq es masa &times; GWP.</li>'], ...
                        geo.L(1), geo.L(2), geo.L(3), fmt(geo.Dihx * 1e3, '%g'), geo.Lhx, fmt(Vhx, '%.2f'), Qref);
    h{end+1} = '</ul>';

    h{end+1} = '<h3>Condiciones de cálculo</h3>';
    h{end+1} = ['<table class="cond"><tr><th>Aplicación</th><th>Equipos</th><th>t<sub>o</sub> [°C]</th>' ...
                '<th>t<sub>k</sub> [°C]</th><th>Criterio t<sub>k</sub></th><th>Base de &#7745;</th>' ...
                '<th>Refrigerantes comparados</th></tr>'];
    for a = 1:numel(apps)
        A = apps(a);
        if strcmp(A.modo,'bc'), cr = 'rocío'; else, cr = 'burbuja'; end
        if strcmp(A.base,'frio'), bs = sprintf('Q<sub>o</sub> = %g kW', Qref);
        else, bs = sprintf('Q<sub>k</sub> = %g kW', Qref); end
        h{end+1} = sprintf(['<tr><td>%s</td><td style="text-align:left;white-space:normal">%s</td>' ...
                            '<td>%g</td><td>%g</td><td>%s</td><td>%s</td>' ...
                            '<td style="text-align:left;white-space:normal">%s</td></tr>'], ...
                   A.nombre, A.equipos, A.to, A.tk, cr, bs, strjoin(A.fluidos, ', '));
    end
    h{end+1} = '</table>';
    h{end+1} = ['<p class="nota">GWP<sub>100</sub> según el 4.º informe del IPCC (AR4), base del Reglamento (UE) ' ...
                '2024/573 sobre gases fluorados. Clase de seguridad según ISO 817 / EN 378: A1 no inflamable, ' ...
                'A2L ligeramente inflamable, A3 altamente inflamable.</p>'];

    for a = 1:numel(apps)
        A = apps(a);  T = A.T;
        frio = strcmp(A.base, 'frio');
        h{end+1} = sprintf('<h2 class="pb">%d. %s</h2>', a + 1, A.nombre);
        h{end+1} = sprintf(['<p class="sub">t<sub>o</sub> = %g °C (rocío), t<sub>k</sub> = %g °C (%s) · ' ...
                            'RU = %g K, SUB = %g K, &eta; = %s · %s</p>'], A.to, A.tk, ...
                   ternario(strcmp(A.modo,'bc'),'rocío','burbuja'), RU, SUB, fmt(Rend,'%g'), A.equipos);
        if ~isempty(A.comentario), h{end+1} = ['<p>' A.comentario '</p>']; end

        if frio
            cab = {'COP','VCC<br>[kJ/m³]','COP<sub>h</sub>','VCH<br>[kJ/m³]'};
            cols = {'COP','VCC','COPh','VCH'};
        else
            cab = {'COP<sub>h</sub>','VCH<br>[kJ/m³]','COP','VCC<br>[kJ/m³]'};
            cols = {'COPh','VCH','COP','VCC'};
        end
        h{end+1} = ['<table><tr><th>Refrigerante</th><th>Clase</th><th>GWP</th>' ...
                    '<th>p<sub>o</sub><br>[bar]</th><th>p<sub>k</sub><br>[bar]</th><th>p<sub>k</sub>/p<sub>o</sub></th>' ...
                    '<th>glide<sub>k</sub><br>[K]</th><th>T<sub>des</sub><br>[°C]</th><th>v<sub>asp</sub><br>[m³/kg]</th>' ...
                    sprintf('<th>%s</th>', cab{:}) ...
                    '<th>&#7745;<br>[g/s]</th><th>Ø asp.<br>[mm]</th><th>Ø des.<br>[mm]</th><th>Ø líq.<br>[mm]</th>' ...
                    '<th>&Delta;COP<br>[%]</th><th>&Delta;VC<br>[%]</th>' ...
                    '<th class="fg">Límite F-Gas (Reg. UE 2024/573)</th></tr>'];
        for i = 1:height(T)
            cls = '';
            if strcmp(T.Refrigerante{i}, 'R290'), cls = ' class="r290"'; end
            fila = sprintf(['<tr%s><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td>' ...
                            '<td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td>' ...
                            '<td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td>' ...
                            '<td class="fg"><b>Nuevo:</b> %s<br><b>Mant.:</b> %s</td></tr>'], ...
                cls, T.Refrigerante{i}, T.Clase{i}, fmt(T.GWP(i),'%g'), fmt(T.po(i),'%.2f'), ...
                fmt(T.pk(i),'%.2f'), fmt(T.t(i),'%.2f'), fmt(T.glide_k(i),'%.1f'), fmt(T.Tdis(i),'%.1f'), ...
                fmt(T.vsuc(i),'%.4f'), fmt(T.(cols{1})(i),'%.2f'), fmt(T.(cols{2})(i),'%.0f'), ...
                fmt(T.(cols{3})(i),'%.2f'), fmt(T.(cols{4})(i),'%.0f'), fmt(T.m(i),'%.1f'), ...
                fmt(T.d_asp(i),'%.1f'), fmt(T.d_des(i),'%.1f'), fmt(T.d_liq(i),'%.1f'), ...
                fmt(T.dCOP(i),'%+.1f'), fmt(T.dVC(i),'%+.1f'), esc(T.FGas_nuevo{i}), esc(T.FGas_mant{i}));
            h{end+1} = fila; %#ok<AGROW>
        end
        h{end+1} = '</table>';
        h{end+1} = ['<p class="nota">' nota_fgas(A.id) '</p>'];
        [~, nm, ext] = fileparts(A.fig);
        h{end+1} = sprintf('<img src="figuras/%s%s" alt="Comparativa %s">', nm, ext, A.nombre);

        % ---- carga de refrigerante estimada ----
        h{end+1} = sprintf('<h3 class="pb">%d.1 Carga de refrigerante estimada</h3>', a + 1);
        [~, iMin] = min(T.M_tot);  [~, iMax] = max(T.M_tot);
        otros = setdiff(1:height(T), 1);
        h{end+1} = sprintf(['<p>Con la geometría supuesta, el R290 necesita %s kg (%s g/kW), ' ...
                            'entre un %s %% y un %s %% de la carga de los demás refrigerantes de esta aplicación ' ...
                            '(mínimo: %s, %s kg; máximo: %s, %s kg). En todos los fluidos, la mayor parte de la carga ' ...
                            'está en el condensador y la línea de líquido, donde el refrigerante es líquido o bifásico ' ...
                            'denso; las líneas de vapor apenas pesan.</p>'], ...
                   fmt(T.M_tot(1), '%.2f'), fmt(T.M_esp(1), '%.0f'), ...
                   fmt(100 * T.M_tot(1) / max(T.M_tot(otros)), '%.0f'), ...
                   fmt(100 * T.M_tot(1) / min(T.M_tot(otros)), '%.0f'), ...
                   T.Refrigerante{iMin}, fmt(T.M_tot(iMin), '%.2f'), T.Refrigerante{iMax}, fmt(T.M_tot(iMax), '%.2f'));
        h{end+1} = ['<table><tr><th>Refrigerante</th><th>Clase</th><th>GWP</th>' ...
                    '<th>Línea asp.<br>[g]</th><th>Línea des.<br>[g]</th><th>Línea líq.<br>[g]</th>' ...
                    '<th>Evaporador<br>[g]</th><th>Condensador<br>[g]</th><th>Carga total<br>[kg]</th>' ...
                    '<th>Carga específica<br>[g/kW]</th><th>&Delta; carga vs R290<br>[%]</th>' ...
                    '<th>Carga<br>[t CO<sub>2</sub>-eq]</th></tr>'];
        for i = 1:height(T)
            cls = '';
            if strcmp(T.Refrigerante{i}, 'R290'), cls = ' class="r290"'; end
            h{end+1} = sprintf(['<tr%s><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td>' ...
                                '<td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>'], ...
                cls, T.Refrigerante{i}, T.Clase{i}, fmt(T.GWP(i), '%g'), fmt(1e3 * T.M_asp(i), '%.0f'), ...
                fmt(1e3 * T.M_des(i), '%.0f'), fmt(1e3 * T.M_liq(i), '%.0f'), fmt(1e3 * T.M_evap(i), '%.0f'), ...
                fmt(1e3 * T.M_cond(i), '%.0f'), fmt(T.M_tot(i), '%.2f'), fmt(T.M_esp(i), '%.0f'), ...
                fmt(T.dM(i), '%+.0f'), fmt(T.tCO2e(i), '%.3f')); %#ok<AGROW>
        end
        h{end+1} = '</table>';
        [~, nm, ext] = fileparts(A.figCarga);
        h{end+1} = sprintf('<img src="figuras/%s%s" alt="Carga %s">', nm, ext, A.nombre);
    end

    h{end+1} = '<h2 class="pb">6. Limitaciones</h2><ul>';
    h{end+1} = ['<li>Ciclo teórico con el mismo rendimiento global de compresor para todos los fluidos; ' ...
                'en la práctica el rendimiento depende del compresor, de la relación de compresión y del fluido.</li>'];
    h{end+1} = ['<li>No se consideran pérdidas de carga, intercambiadores ni el efecto del glide sobre la ' ...
                'temperatura media de los intercambiadores; con mezclas de glide alto (R407C, R454C, R455A, R448A, ' ...
                'R449A) el resultado depende del criterio de presiones elegido.</li>'];
    h{end+1} = ['<li>El R290 es A3: la carga máxima por equipo está limitada (EN 378, IEC 60335-2-40 y ' ...
                'IEC 60335-2-89) y no puede usarse como sustituto directo en instalaciones existentes de A1.</li>'];
    h{end+1} = ['<li>La carga es una estimación con una geometría sencilla e igual para todos los fluidos. El valor ' ...
                'absoluto depende mucho del equipo real (tipo y volumen de los intercambiadores, longitud de las ' ...
                'líneas, recipiente, aceite del compresor); la comparación relativa entre refrigerantes es más ' ...
                'fiable que las cifras absolutas. La densidad bifásica depende del modelo de fracción de huecos ' ...
                '(con el modelo homogéneo la carga sale menor).</li>'];
    h{end+1} = '</ul></body></html>';

    fid = fopen(file, 'w', 'n', 'UTF-8');
    fprintf(fid, '%s\n', h{:});
    fclose(fid);
end

function [nuevo, mant] = limite_fgas(id, ref, gwp)
% Fecha limite de uso segun el Reglamento (UE) 2024/573 (texto del DO L de
% 20.2.2024): Anexo IV (comercializacion de equipos nuevos) y articulo 13
% (uso para mantenimiento). Se toma el equipo tipico de cada aplicacion
% (ver nota_fgas). Las prohibiciones del Anexo IV con la salvedad "salvo que
% lo exijan requisitos de seguridad en el emplazamiento" se indican sin ella.
    if strcmp(ref, 'R290')
        nuevo = 'sin límite (no es gas fluorado)';
        mant  = 'sin límite';
        return
    end
    if strcmp(ref, 'R22')
        nuevo = 'prohibido (HCFC, Reglamento de sustancias que agotan el ozono)';
        mant  = 'prohibido (HCFC)';
        return
    end
    switch id
        case 'climatizacion'          % split aire-aire <= 12 kW: Anexo IV 9(a), 9(c), 9(d)
            if gwp >= 750
                nuevo = 'split único <3 kg: prohibido desde 2025; resto split ≤12 kW: 2029';
            elseif gwp >= 150
                nuevo = 'split ≤12 kW: 2029 (>12 kW: 2033)';
            else
                nuevo = 'split ≤12 kW: 2035 (todos los gases F)';
            end
            mant = mant_ac(gwp);
        case 'bomba_calor'            % aire-agua <= 12 kW: monobloc 8(b), 8(c); split 9(a), 9(b), 9(d)
            if gwp >= 750
                nuevo = 'split único <3 kg: prohibido desde 2025; monobloc y split ≤12 kW: 2027';
            elseif gwp >= 150
                nuevo = 'monobloc y split ≤12 kW: 2027';
            else
                nuevo = 'monobloc ≤12 kW: 2032; split ≤12 kW: 2035 (todos los gases F)';
            end
            mant = mant_ac(gwp);
        otherwise                     % refrigeracion / congelacion: Anexo IV 3, 4, 5, 6; art. 13(3) y 13(5)
            if gwp >= 2500
                nuevo = 'autónomos (plug-in) y resto de equipos: prohibido desde 2020; centrales ≥40 kW: desde 2022';
            elseif gwp >= 150
                nuevo = 'autónomos (plug-in): prohibido desde 2022/2025; centrales ≥40 kW: desde 2022; resto de equipos: 2030';
            else
                nuevo = 'sin prohibición (GWP < 150)';
            end
            if gwp >= 2500
                mant = 'prohibido desde 2025 (regenerado/reciclado hasta 2030)';
            elseif gwp >= 750
                mant = 'gas virgen prohibido desde 2032 (regenerado/reciclado permitido)';
            else
                mant = 'sin prohibición';
            end
    end
end

function m = mant_ac(gwp)
% Articulo 13(4): aire acondicionado y bombas de calor
    if gwp >= 2500
        m = 'prohibido desde 2026 (regenerado/reciclado hasta 2032)';
    else
        m = 'sin prohibición';
    end
end

function s = nota_fgas(id)
    base = ['<b>Límite F-Gas</b> según el Reglamento (UE) 2024/573: <i>Nuevo</i> = prohibición de ' ...
            'comercializar equipos nuevos (Anexo IV); <i>Mant.</i> = prohibición de usar el gas para ' ...
            'mantenimiento o recarga de equipos existentes (art. 13). Las fechas son el 1 de enero del año ' ...
            'indicado. Los HFO y sus mezclas son gases fluorados (Anexo II) y entran en las prohibiciones de ' ...
            '&laquo;todos los gases F&raquo;. '];
    switch id
        case 'climatizacion'
            s = [base 'Equipo de referencia: split aire-aire &le;12 kW (Anexo IV, puntos 9(a), 9(c) y 9(d)); ' ...
                 'los split &gt;12 kW tienen límite de GWP 750 en 2029 y de GWP 150 en 2033 (9(e) y 9(f)). ' ...
                 'Los equipos autónomos/monobloc &le;12 kW tienen límite de GWP 150 en 2027 y de todos los gases F ' ...
                 'en 2032 (8(b) y 8(c)). Salvo en 9(a), las prohibiciones admiten excepción si lo exigen los ' ...
                 'requisitos de seguridad del emplazamiento.'];
        case 'bomba_calor'
            s = [base 'Equipo de referencia: bomba de calor aire-agua &le;12 kW, monobloc (8(b) y 8(c)) o ' ...
                 'split (9(a), 9(b) y 9(d)). En monobloc, si los requisitos de seguridad no permiten un GWP ' ...
                 '&lt; 150, el límite pasa a GWP 750. Monobloc de 12 a 50 kW: GWP 150 en 2027 (8(d)); mayores: ' ...
                 'GWP 150 en 2030 (8(e)). Split &gt;12 kW: GWP 750 en 2029 y GWP 150 en 2033.'];
        otherwise
            s = [base 'Equipos de referencia: autónomos o plug-in (Anexo IV, punto 3: muebles comerciales, ' ...
                 'HFC con GWP &ge; 2500 desde 2020 y &ge; 150 desde 2022; punto 4: cualquier equipo autónomo ' ...
                 'con GWP &ge; 150 desde 2025), centrales multicompresor &ge;40 kW (punto 6: GWP &ge; 150 desde ' ...
                 '2022, salvo el circuito primario de sistemas en cascada con GWP &lt; 1500) y resto de equipos ' ...
                 'de refrigeración, excepto enfriadoras (punto 5: GWP &ge; 2500 desde 2020/2025 y GWP &ge; 150 ' ...
                 'desde 2030, salvo requisitos de seguridad). La excepción para temperaturas inferiores a ' ...
                 '&minus;50 °C no se aplica a estas condiciones. Mantenimiento: art. 13(3) y 13(5).'];
    end
end

function s = esc(s)
    s = strrep(strrep(s, '<', '&lt;'), '>', '&gt;');
end

function s = ternario(c, a, b)
    if c, s = a; else, s = b; end
end

function html_a_pdf(htmlFile, pdfFile)
    nav = {'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', ...
           'C:\Program Files\Microsoft\Edge\Application\msedge.exe', ...
           'C:\Program Files\Google\Chrome\Application\chrome.exe'};
    nav = nav(cellfun(@(p) exist(p, 'file') == 2, nav));
    if isempty(nav)
        fprintf('No se encuentra Edge/Chrome: abra %s e imprima a PDF.\n', htmlFile);
        return
    end
    % se imprime a un fichero temporal y despues se mueve al destino: si el PDF
    % esta abierto en un visor, Windows lo bloquea y no se puede sustituir
    tmpFile = [tempname '.pdf'];
    url = ['file:///' strrep(htmlFile, '\', '/')];
    cmd = sprintf('"%s" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="%s" "%s"', ...
                  nav{1}, tmpFile, url);
    [st, out] = system(cmd);
    if ~exist(tmpFile, 'file')
        error('No se pudo generar el PDF (%d): %s', st, out);
    end
    [ok, msg] = movefile(tmpFile, pdfFile, 'f');
    if ok
        fprintf('PDF generado: %s\n', pdfFile);
    else
        alt = strrep(pdfFile, '.pdf', ['_' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss')) '.pdf']);
        movefile(tmpFile, alt, 'f');
        warning('on', 'all');
        warning(['No se pudo sustituir %s (¿está abierto en un visor?): %s\n' ...
                 'Se ha guardado como %s. Cierre el PDF y vuelva a ejecutar.'], pdfFile, msg, alt);
    end
end
