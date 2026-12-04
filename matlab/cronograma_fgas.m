function cronograma_fgas()
% CRONOGRAMA_FGAS  Cronogramas de prohibiciones de comercializacion de
% equipos nuevos segun el Reglamento (UE) 2024/573 (F-Gas), anexo IV.
%
% Genera tres figuras (2024-2035):
%   1) Refrigeracion estacionaria
%   2) Enfriadoras (chillers) y bombas de calor
%   3) Aire acondicionado
%
% Salidas:
%   resultados/figuras/fgas/fgas_*.svg  (vectorial, se puede insertar en PowerPoint)
%   resultados/figuras/fgas/fgas_*.png  (a doble resolucion)
%   cronograma_fgas.pdf                 (las tres figuras, una por pagina)
%
% Los datos de cada figura (filas, tramos, ejemplos y notas) estan en
% DEFINIR_FIGURAS. Cada tramo es {anio_ini, anio_fin, categoria, texto, ejemplos};
% categorias: 'libre', '2500', '750', '150', 'nofg' (sin gases fluorados).
% No necesita REFPROP. Los PNG y el PDF se generan con Edge/Chrome headless.

ROOT   = fileparts(mfilename('fullpath'));
outDir = fullfile(ROOT, 'resultados', 'figuras', 'fgas');
if ~exist(outDir, 'dir'), mkdir(outDir); end

F   = definir_figuras();
nav = buscar_navegador();

css = {};
pag = {};
for k = 1:numel(F)
    [svg, W, H] = construir_svg(F(k));
    svgFile = fullfile(outDir, [F(k).fichero '.svg']);
    escribir(svgFile, svg);
    pngFile = fullfile(outDir, [F(k).fichero '.png']);
    svg_a_png(nav, svgFile, pngFile, W, H);
    fprintf('Figura %d: %s\n', k, pngFile);
    css{end+1} = sprintf(['@page p%d { size: %dpx %dpx; margin: 0; } ' ...
                          '.p%d { page: p%d; width: %dpx; height: %dpx; overflow: hidden; }'], ...
                          k, W, H, k, k, W, H); %#ok<AGROW>
    pag{end+1} = sprintf('<div class="p%d">%s</div>', k, ...
                         regexprep(svg, '^<\?xml[^>]*>\s*', '')); %#ok<AGROW>
end

doc = ['<!DOCTYPE html><html><head><meta charset="utf-8"><style>' ...
       'html,body{margin:0;padding:0} div + div{break-before:page} ' ...
       strjoin(css, ' ') '</style></head><body>' strjoin(pag, newline) ...
       '</body></html>'];
htmlFile = fullfile(outDir, 'cronograma_fgas.html');
escribir(htmlFile, doc);
html_a_pdf(nav, htmlFile, fullfile(ROOT, 'cronograma_fgas.pdf'));
end

% =========================================================================
%  DATOS (Reglamento (UE) 2024/573, anexo IV)
% =========================================================================
function F = definir_figuras()
fila = @(ic, l1, l2, s) struct('icono', ic, 'l1', l1, 'l2', l2, 'segs', {s});

seg  = '* Salvo que sea necesario para cumplir requisitos de seguridad en el lugar de funcionamiento.';
seg2 = '** Salvo requisitos de seguridad en el lugar de funcionamiento; en ese caso se admite hasta PCA < 750.';

% ---------------------------------------------------------------- Figura 1
F(1).titulo  = 'Refrigeración estacionaria';
F(1).fichero = 'fgas_refrigeracion';
F(1).filas = {
  fila('nevera', 'Frigoríficos y congeladores', 'domésticos', { ...
       2024 2025 '150'  'HFC < 150'            'R600a, R290'
       2026 2035 'nofg' 'Sin gases fluorados*' 'R600a, R290'})
  fila('expositor', 'Frigoríficos y congeladores', 'comerciales autónomos (plug-in)', { ...
       2024 2035 '150'  'PCA < 150 (a)'        'R290, R600a, R744, R454C'})
  fila('camara', 'Otros equipos autónomos', '(cámaras compactas, monobloc)', { ...
       2024 2024 '2500' 'HFC < 2500'           'R449A, R134a'
       2025 2035 '150'  'PCA < 150*'           'R290, R454C, R744'})
  fila('partido', 'Equipos partidos y a medida', '(unidades condensadoras)', { ...
       2024 2029 '2500' 'PCA < 2500 (a) (b)'   'R449A, R448A, R134a'
       2030 2035 '150'  'PCA < 150*'           'R744, R290, R454C, R717'})
  fila('central', 'Centrales multicompresor', 'comerciales ≥ 40 kW', { ...
       2024 2035 '150'  'PCA < 150 (c)'        'R744, R290, R454C'})
  };
F(1).notas = {
  seg
  '(a) Hasta el 31/12/2024 la prohibición afectaba solo a los HFC; desde 2025 se aplica a todos los gases fluorados.'
  '(b) Excepto equipos destinados a enfriar productos por debajo de −50 °C.'
  '(c) Prohibición vigente desde 2022. En el circuito primario de los sistemas en cascada se admiten gases con PCA < 1500.'
  'Mantenimiento: prohibido recargar con gases de PCA ≥ 2500 desde 2025 y, en refrigeración fija (excepto enfriadoras), de PCA ≥ 750 desde 2032 (art. 13.3 y 13.5).'
  };

% ---------------------------------------------------------------- Figura 2
F(2).titulo  = 'Enfriadoras (chillers) y bombas de calor';
F(2).fichero = 'fgas_chillers_bdc';
F(2).filas = {
  fila('chiller_peq', 'Enfriadoras', '≤ 12 kW', { ...
       2024 2026 '2500' 'PCA < 2500 (a)'       'R410A, R32, R134a'
       2027 2031 '150'  'PCA < 150*'           'R290, R454C'
       2032 2035 'nofg' 'Sin gases fluorados*' 'R290, R744'})
  fila('chiller_gr', 'Enfriadoras', '> 12 kW', { ...
       2024 2026 '2500' 'PCA < 2500 (a)'       'R410A, R134a, R32'
       2027 2035 '750'  'PCA < 750*'           'R290, R32, R513A, R1234ze'})
  fila('bdc_mono1', 'Bombas de calor monobloc', '≤ 12 kW', { ...
       2024 2026 'libre' 'Sin prohibición'      'R410A, R32'
       2027 2031 '150'  'PCA < 150**'          'R290, R454C'
       2032 2035 'nofg' 'Sin gases fluorados**' 'R290'})
  fila('bdc_mono2', 'Bombas de calor monobloc', '> 12 kW y ≤ 50 kW', { ...
       2024 2026 'libre' 'Sin prohibición'      'R410A, R32'
       2027 2035 '150'  'PCA < 150**'          'R290, R454C'})
  fila('bdc_mono3', 'Bombas de calor autónomas', '> 50 kW', { ...
       2024 2029 'libre' 'Sin prohibición'      'R410A, R32, R134a'
       2030 2035 '150'  'PCA < 150**'          'R290, R454C, R1234ze'})
  fila('bdc_split', 'Bombas de calor partidas', 'aire-agua ≤ 12 kW', { ...
       2024 2024 'libre' 'Sin prohibición'      'R32'
       2025 2026 '750'  'PCA < 750 (b)'        'R32'
       2027 2034 '150'  'PCA < 150*'           'R290, R454C'
       2035 2035 'nofg' 'Sin gases fluorados*' 'R290'})
  fila('bdc_split_gr', 'Bombas de calor partidas', '> 12 kW', { ...
       2024 2028 'libre' 'Sin prohibición'      'R410A, R32'
       2029 2032 '750'  'PCA < 750*'           'R32, R454B'
       2033 2035 '150'  'PCA < 150*'           'R290, R454C'})
  };
F(2).notas = {
  seg
  seg2
  '(a) Prohibición de los HFC con PCA ≥ 2500 vigente desde 2020, excepto equipos destinados a enfriar productos por debajo de −50 °C.'
  '(b) Solo sistemas partidos simples (monosplit) con menos de 3 kg de refrigerante.'
  'Mantenimiento: prohibido recargar con gases de PCA ≥ 2500 en refrigeración desde 2025 y en aire acondicionado y bombas de calor desde 2026 (art. 13.3 y 13.4).'
  };

% ---------------------------------------------------------------- Figura 3
F(3).titulo  = 'Aire acondicionado';
F(3).fichero = 'fgas_aire_acondicionado';
F(3).filas = {
  fila('portatil', 'Equipos portátiles', '(pingüinos)', { ...
       2024 2031 '150'  'PCA < 150 (a)'        'R290'
       2032 2035 'nofg' 'Sin gases fluorados**' 'R290'})
  fila('compacto', 'Autónomos ≤ 12 kW', '(de ventana, de pared, monobloc)', { ...
       2024 2026 'libre' 'Sin prohibición'      'R410A, R32'
       2027 2031 '150'  'PCA < 150**'          'R290, R454C'
       2032 2035 'nofg' 'Sin gases fluorados**' 'R290'})
  fila('rooftop2', 'Autónomos > 12 kW y ≤ 50 kW', '(rooftop, compactos)', { ...
       2024 2026 'libre' 'Sin prohibición'      'R410A, R32'
       2027 2035 '150'  'PCA < 150**'          'R290, R454C'})
  fila('rooftop3', 'Autónomos > 50 kW', '(rooftop, compactos)', { ...
       2024 2029 'libre' 'Sin prohibición'      'R410A, R32'
       2030 2035 '150'  'PCA < 150**'          'R290, R454C'})
  fila('split', 'Split aire-aire', '≤ 12 kW', { ...
       2024 2024 'libre' 'Sin prohibición'      'R32'
       2025 2028 '750'  'PCA < 750 (b)'        'R32, R454B'
       2029 2034 '150'  'PCA < 150*'           'R290, R454C'
       2035 2035 'nofg' 'Sin gases fluorados*' 'R290'})
  fila('split_gr', 'Split, multisplit y VRF', '> 12 kW', { ...
       2024 2028 'libre' 'Sin prohibición'      'R410A, R32'
       2029 2032 '750'  'PCA < 750*'           'R32, R454B'
       2033 2035 '150'  'PCA < 150*'           'R290, R454C'})
  };
F(3).notas = {
  seg
  seg2
  '(a) Prohibición de los HFC con PCA ≥ 150 vigente desde 2020; desde 2027 se aplica a todos los gases fluorados.'
  '(b) Solo sistemas partidos simples (monosplit) con menos de 3 kg de refrigerante; los multisplit ≤ 12 kW no tienen restricción hasta 2029.'
  'Mantenimiento: prohibido recargar con gases de PCA ≥ 2500 desde 2026 (art. 13.4), salvo gases regenerados o reciclados hasta 2032.'
  };
end

% =========================================================================
%  CONSTRUCCION DEL SVG
% =========================================================================
function [svg, W, H] = construir_svg(fig)
A0 = 2024; NY = 12;
LX = 30; ICW = 84; LBLW = 360;
X0 = LX + ICW + LBLW; CW = 99; X1 = X0 + CW*NY;
W  = X1 + 30;
yBand = 150; hBand = 36; yRows = yBand + hBand + 8; RH = 78;
nF = numel(fig.filas);
yEnd = yRows + nF*RH;
yN = yEnd + 34; dN = 23;
H = yN + dN*(numel(fig.notas) + 1) + 8;

C = colores();
fuente = 'Segoe UI, Arial, Helvetica, sans-serif';
s = {};
s{end+1} = '<?xml version="1.0" encoding="UTF-8"?>';
s{end+1} = sprintf(['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" ' ...
                    'viewBox="0 0 %d %d" font-family="%s">'], W, H, W, H, fuente);
s{end+1} = sprintf('<rect x="0" y="0" width="%d" height="%d" fill="#FFFFFF"/>', W, H);

% --- cabecera
s{end+1} = sprintf('<rect x="%d" y="26" width="7" height="40" rx="2" fill="%s"/>', LX, C.nofg.fill);
s{end+1} = sprintf('<text x="%d" y="58" font-size="32" font-weight="700" fill="#14233C">%s</text>', ...
                   LX + 20, esc(fig.titulo));
s{end+1} = sprintf(['<text x="%d" y="90" font-size="16" fill="#5A6270">Prohibición de comercialización ' ...
                    'de equipos nuevos según el PCA del refrigerante · Reglamento (UE) 2024/573, anexo IV</text>'], LX + 20);

% --- leyenda
cats = {'libre', 'Sin prohibición'; '2500', 'PCA < 2500'; '750', 'PCA < 750'; ...
        '150', 'PCA < 150'; 'nofg', 'Sin gases fluorados'};
x = LX + 20; yL = 124;
for i = 1:size(cats, 1)
    c = C.(['c' cats{i,1}]);
    s{end+1} = sprintf('<rect x="%d" y="%d" width="26" height="18" rx="4" fill="%s" stroke="%s"/>', ...
                       x, yL - 13, c.fill, c.stroke); %#ok<AGROW>
    s{end+1} = sprintf('<text x="%d" y="%d" font-size="15" fill="#3A4A66">%s</text>', ...
                       x + 34, yL + 1, esc(cats{i,2})); %#ok<AGROW>
    x = x + 34 + round(ancho(cats{i,2}, 15, false)) + 30;
end
s{end+1} = sprintf(['<text x="%d" y="%d" font-size="15" fill="#3A4A66"><tspan font-weight="700" fill="%s">R290</tspan>' ...
                    ' refrigerante natural (ejemplos orientativos)</text>'], x + 10, yL + 1, C.r290);

% --- banda de anios y rejilla
s{end+1} = sprintf('<rect x="%d" y="%d" width="%d" height="%d" rx="6" fill="#F2F4F7"/>', ...
                   X0, yBand, CW*NY, hBand);
s{end+1} = sprintf('<text x="%d" y="%d" font-size="15" font-weight="700" fill="#5A6270">EQUIPO</text>', ...
                   LX + 4, yBand + 24);
for i = 0:NY
    xg = X0 + i*CW;
    s{end+1} = sprintf('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="#E3E6EA" stroke-width="1"/>', ...
                       xg, yBand + hBand, xg, yEnd); %#ok<AGROW>
    if i < NY
        s{end+1} = sprintf('<text x="%g" y="%d" font-size="17" font-weight="700" fill="#3A4A66" text-anchor="middle">%d</text>', ...
                           xg + CW/2, yBand + 24, A0 + i); %#ok<AGROW>
    end
end

% --- filas
for r = 1:nF
    f  = fig.filas{r};
    yr = yRows + (r-1)*RH;
    if r < nF
        s{end+1} = sprintf('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="#E9ECF0" stroke-width="1"/>', ...
                           LX, yr + RH, X1, yr + RH); %#ok<AGROW>
    end
    s{end+1} = sprintf(['<g transform="translate(%d,%d)" stroke="#2B4C7E" stroke-width="2" fill="none" ' ...
                        'stroke-linecap="round" stroke-linejoin="round">%s</g>'], LX + 2, yr + 11, icono(f.icono)); %#ok<AGROW>
    s{end+1} = sprintf('<text x="%d" y="%d" font-size="17" font-weight="700" fill="#14233C">%s</text>', ...
                       LX + ICW, yr + 35, esc(f.l1)); %#ok<AGROW>
    s{end+1} = sprintf('<text x="%d" y="%d" font-size="15" fill="#5A6270">%s</text>', ...
                       LX + ICW, yr + 57, esc(f.l2)); %#ok<AGROW>
    for j = 1:size(f.segs, 1)
        sg = f.segs(j, :);
        xs = X0 + (sg{1} - A0)*CW + 3;
        ws = (sg{2} - sg{1} + 1)*CW - 6;
        c  = C.(['c' sg{3}]);
        s{end+1} = sprintf('<rect x="%d" y="%d" width="%d" height="%d" rx="8" fill="%s" stroke="%s"/>', ...
                           xs, yr + 6, ws, RH - 12, c.fill, c.stroke); %#ok<AGROW>
        s{end+1} = texto_tramo(xs + ws/2, yr + RH/2, ws - 12, sg{4}, sg{5}, c, C); %#ok<AGROW>
    end
end

% --- notas
for i = 1:numel(fig.notas)
    s{end+1} = sprintf('<text x="%d" y="%d" font-size="14" fill="#4A5568">%s</text>', ...
                       LX, yN + (i-1)*dN, esc(fig.notas{i})); %#ok<AGROW>
end
s{end+1} = sprintf(['<text x="%d" y="%d" font-size="13" font-style="italic" fill="#7A8494">Fuente: Reglamento (UE) 2024/573, ' ...
                    'anexo IV y art. 13. Fechas de prohibición: 1 de enero de cada año. Los equipos instalados antes de cada fecha ' ...
                    'pueden seguir funcionando. Refrigerantes de ejemplo orientativos.</text>'], LX, yN + numel(fig.notas)*dN);
s{end+1} = '</svg>';
svg = strjoin(s, newline);
end

function t = texto_tramo(cx, cy, maxW, txt, ej, c, C)
% Reparte el limite (negrita) y los ejemplos en un maximo de 3 lineas,
% con el mayor tamanio de letra que conserve mas ejemplos.
tl = strsplit(txt, ' ');
if isempty(strtrim(ej)), te = {}; else, te = strtrim(strsplit(ej, ',')); end
mejor = [];
for f = [17 16 15 14 13]
    limL = envolver(tl, ' ', maxW, f, true);
    if numel(limL) > 2 || any(cellfun(@(l) ancho(strjoin(l, ' '), f, true), limL) > maxW)
        continue
    end
    fe = f - 2; k = te;
    while true
        ejL = envolver(k, ', ', maxW, fe, false);
        if (numel(limL) + numel(ejL) <= 3 && ...
            all(cellfun(@(l) ancho(strjoin(l, ', '), fe, false), ejL) <= maxW)) || isempty(k)
            break
        end
        k(end) = [];
    end
    if isempty(k), ejL = {}; end
    cand = struct('f', f, 'fe', fe, 'limL', {limL}, 'ejL', {ejL}, 'n', numel(k));
    if isempty(mejor) || cand.n > mejor.n, mejor = cand; end
    if cand.n == numel(te), break; end
end
if isempty(mejor)   % ultimo recurso: letra minima sin ejemplos
    mejor = struct('f', 12, 'fe', 11, 'limL', {envolver(tl, ' ', maxW, 12, true)}, 'ejL', {{}}, 'n', 0);
end
f = mejor.f; fe = mejor.fe;
lh = [repmat(f*1.22, 1, numel(mejor.limL)), repmat(fe*1.3, 1, numel(mejor.ejL))];
y  = cy - sum(lh)/2;
rc = C.r290; if strcmp(c.text, '#FFFFFF'), rc = C.r290dark; end
t = {};
for i = 1:numel(mejor.limL)
    t{end+1} = sprintf('<text x="%g" y="%.1f" font-size="%d" font-weight="700" fill="%s" text-anchor="middle">%s</text>', ...
                       cx, y + lh(i)*0.78, f, c.text, esc(strjoin(mejor.limL{i}, ' '))); %#ok<AGROW>
    y = y + lh(i);
end
for i = 1:numel(mejor.ejL)
    toks = mejor.ejL{i};
    p = cell(1, numel(toks));
    for k = 1:numel(toks)
        if startsWith(toks{k}, 'R290')
            p{k} = sprintf('<tspan font-weight="700" fill="%s">%s</tspan>', rc, esc(toks{k}));
        else
            p{k} = esc(toks{k});
        end
    end
    li = numel(mejor.limL) + i;
    t{end+1} = sprintf('<text x="%g" y="%.1f" font-size="%d" fill="%s" text-anchor="middle">%s</text>', ...
                       cx, y + lh(li)*0.78, fe, c.text, strjoin(p, ', ')); %#ok<AGROW>
    y = y + lh(li);
end
t = strjoin(t, newline);
end

function L = envolver(toks, sep, maxW, f, negrita)
L = {}; cur = {};
for i = 1:numel(toks)
    prueba = [cur, toks(i)];
    if isempty(cur) || ancho(strjoin(prueba, sep), f, negrita) <= maxW
        cur = prueba;
    else
        L{end+1} = cur; %#ok<AGROW>
        cur = toks(i);
    end
end
if ~isempty(cur), L{end+1} = cur; end
end

function w = ancho(str, f, negrita)
% Anchura aproximada del texto (Segoe UI) en px
if negrita, k = 0.57; else, k = 0.52; end
w = numel(str)*f*k;
end

function C = colores()
C.clibre = struct('fill', '#ECEEF1', 'stroke', '#C9CED6', 'text', '#4F5866');
C.c2500  = struct('fill', '#D3DEEE', 'stroke', '#9FB3D1', 'text', '#1F3A5F');
C.c750   = struct('fill', '#FBE3B8', 'stroke', '#E3B661', 'text', '#5E4100');
C.c150   = struct('fill', '#CDEBD5', 'stroke', '#86C79A', 'text', '#1B5130');
C.cnofg  = struct('fill', '#1F6B4A', 'stroke', '#1F6B4A', 'text', '#FFFFFF');
C.nofg   = C.cnofg;
C.r290     = '#C62828';
C.r290dark = '#FFD166';
end

% =========================================================================
%  ICONOS (dibujo propio, caja de 70 x 56 px)
% =========================================================================
function g = icono(nombre)
L1 = '#F4F8FD'; L2 = '#DCEBFA'; CAL = '#FDECE5';
switch nombre
    case 'nevera'
        g = [rect(21, 2, 28, 52, 3, L1) lin(21, 20, 49, 20) lin(44, 8, 44, 15) lin(44, 26, 44, 38)];
    case 'expositor'
        g = [rect(8, 3, 54, 50, 3, L1) rect(13, 8, 44, 34, 1, L2) lin(13, 19.3, 57, 19.3) ...
             lin(13, 30.6, 57, 30.6) '<line x1="16" y1="47" x2="54" y2="47" stroke-dasharray="3 3"/>'];
    case 'camara'
        g = [pol('8,16 20,6 56,6 44,16', '#E3EEF9') pol('44,16 56,6 56,42 44,52', '#D3E2F2') ...
             rect(8, 16, 36, 36, 0, L1) rect(14, 22, 16, 30, 1, 'none') lin(26, 34, 26, 40) ...
             copo(50, 27, 5)];
    case 'partido'
        g = [rect(3, 20, 36, 32, 3, L1) ventilador(21, 36, 11) rect(44, 5, 24, 12, 2, L1) ...
             lin(48, 11, 64, 11) lin(50, 22, 50, 28) lin(56, 22, 56, 28) lin(62, 22, 62, 28) ...
             '<path d="M39 30 H56 V17" stroke-dasharray="4 3"/>'];
    case 'central'
        g = [lin(4, 9, 66, 9) lin(4, 15, 66, 15) ...
             rect(6, 22, 14, 24, 7, L1) rect(28, 22, 14, 24, 7, L1) rect(50, 22, 14, 24, 7, L1) ...
             lin(13, 9, 13, 22) lin(35, 9, 35, 22) lin(57, 9, 57, 22) ...
             '<line x1="2" y1="50" x2="68" y2="50" stroke-width="3"/>'];
    case 'chiller_peq'
        g = [rect(4, 10, 50, 38, 3, L1) ventilador(22, 29, 12) gota(44, 21) ...
             lin(54, 20, 66, 20) lin(54, 38, 66, 38)];
    case 'chiller_gr'
        g = [rect(2, 18, 66, 30, 2, L1) elipse(14, 18, 9, 3, L2) elipse(35, 18, 9, 3, L2) elipse(56, 18, 9, 3, L2) ...
             '<polyline points="6,44 14,24 22,44 30,24 38,44 46,24 54,44 62,24" stroke-width="1.5"/>' ...
             lin(8, 48, 8, 53) lin(62, 48, 62, 53)];
    case 'bdc_mono1'
        g = [rect(2, 12, 40, 34, 3, L1) ventilador(20, 29, 11) radiador(52, 16, CAL)];
    case 'bdc_mono2'
        g = [rect(1, 10, 46, 38, 3, L1) ventilador(13, 29, 8.5) ventilador(35, 29, 8.5) radiador(53, 16, CAL)];
    case 'bdc_mono3'
        g = [rect(1, 18, 48, 28, 2, L1) elipse(10, 18, 7, 2.5, L2) elipse(25, 18, 7, 2.5, L2) elipse(40, 18, 7, 2.5, L2) ...
             '<polyline points="5,42 11,24 17,42 23,24 29,42 35,24 41,42 45,30" stroke-width="1.5"/>' ...
             radiador(53, 16, CAL)];
    case 'bdc_split'
        g = [rect(2, 18, 30, 30, 3, L1) ventilador(17, 33, 10) rect(46, 3, 20, 50, 8, CAL) ...
             lin(51, 14, 61, 14) '<path d="M32 28 H46 M32 40 H46" stroke-dasharray="4 3"/>'];
    case 'bdc_split_gr'
        g = [rect(2, 3, 30, 50, 3, L1) ventilador(17, 16, 9) ventilador(17, 40, 9) ...
             radiador(48, 12, CAL) '<path d="M32 22 H48 M32 40 H48" stroke-dasharray="4 3"/>'];
    case 'portatil'
        g = [rect(22, 6, 24, 46, 5, L1) lin(27, 13, 41, 13) lin(27, 18, 41, 18) rect(29, 25, 10, 5, 1, L2) ...
             '<path d="M46 16 C58 16 58 6 68 4" stroke-width="4" stroke="#8FA5C4"/>' ...
             circ(28, 53, 1.8, '#2B4C7E') circ(40, 53, 1.8, '#2B4C7E')];
    case 'compacto'
        g = [rect(31, 2, 8, 52, 0, '#E6E8EB') rect(6, 16, 58, 24, 3, L1) ...
             lin(10, 22, 26, 22) lin(10, 28, 26, 28) lin(10, 34, 26, 34) ...
             lin(46, 21, 46, 35) lin(50, 21, 50, 35) lin(54, 21, 54, 35) lin(58, 21, 58, 35)];
    case 'rooftop2'
        g = [tejado() rect(8, 18, 54, 26, 2, L1) elipse(24, 18, 9, 3, L2) elipse(46, 18, 9, 3, L2) ...
             rect(28, 44, 14, 6, 0, L2) lin(14, 26, 30, 26) lin(14, 32, 30, 32) lin(14, 38, 30, 38)];
    case 'rooftop3'
        g = [tejado() rect(2, 18, 66, 26, 2, L1) elipse(14, 18, 8, 3, L2) elipse(35, 18, 8, 3, L2) elipse(56, 18, 8, 3, L2) ...
             rect(28, 44, 14, 6, 0, L2) lin(8, 26, 24, 26) lin(8, 32, 24, 32) lin(8, 38, 24, 38)];
    case 'split'
        g = [rect(3, 5, 42, 15, 6, L1) lin(9, 16, 39, 16) ...
             '<path d="M10 27 q4 4 8 0 t8 0 t8 0" stroke="#8FA5C4"/>' ...
             rect(42, 28, 26, 24, 3, L1) ventilador(55, 40, 8) ...
             '<path d="M45 12 H57 V28" stroke-dasharray="4 3"/>'];
    case 'split_gr'
        g = [rect(40, 3, 28, 50, 3, L1) ventilador(54, 16, 9) ventilador(54, 40, 9) ...
             rect(3, 18, 28, 28, 3, L1) rect(10, 25, 14, 14, 1, L2) ...
             lin(7, 22, 27, 22) lin(7, 42, 27, 42) ...
             '<path d="M31 32 H40" stroke-dasharray="4 3"/>'];
    otherwise
        g = rect(5, 5, 60, 46, 4, L1);
end
end

function s = rect(x, y, w, h, rx, fill)
s = sprintf('<rect x="%g" y="%g" width="%g" height="%g" rx="%g" fill="%s"/>', x, y, w, h, rx, fill);
end
function s = lin(x1, y1, x2, y2)
s = sprintf('<line x1="%g" y1="%g" x2="%g" y2="%g"/>', x1, y1, x2, y2);
end
function s = circ(cx, cy, r, fill)
s = sprintf('<circle cx="%g" cy="%g" r="%g" fill="%s"/>', cx, cy, r, fill);
end
function s = elipse(cx, cy, rx, ry, fill)
s = sprintf('<ellipse cx="%g" cy="%g" rx="%g" ry="%g" fill="%s"/>', cx, cy, rx, ry, fill);
end
function s = pol(pts, fill)
s = sprintf('<polygon points="%s" fill="%s"/>', pts, fill);
end
function s = ventilador(cx, cy, r)
s = circ(cx, cy, r, '#FFFFFF');
for a = [90 210 330]
    s = [s sprintf('<path d="M%g %g Q%g %g %g %g" stroke-width="1.6"/>', cx, cy, ...
         cx + 0.75*r*cosd(a - 25), cy - 0.75*r*sind(a - 25), ...
         cx + 0.8*r*cosd(a + 20), cy - 0.8*r*sind(a + 20))]; %#ok<AGROW>
end
s = [s circ(cx, cy, 0.18*r, '#2B4C7E')];
end
function s = radiador(x, y, fill)
s = [rect(x, y, 16, 26, 2, fill) lin(x + 4, y + 3, x + 4, y + 23) lin(x + 8, y + 3, x + 8, y + 23) ...
     lin(x + 12, y + 3, x + 12, y + 23) ...
     sprintf('<path d="M%g %g h-6 M%g %g h-6" stroke="#C0504D"/>', x, y + 6, x, y + 20)];
end
function s = gota(cx, cy)
s = sprintf('<path d="M%g %g C%g %g %g %g %g %g C%g %g %g %g %g %g Z" fill="#CFE3F7"/>', ...
    cx, cy - 7, cx + 5, cy, cx + 5, cy + 4, cx, cy + 6, cx - 5, cy + 4, cx - 5, cy, cx, cy - 7);
end
function s = copo(cx, cy, r)
s = '';
for a = [0 60 120]
    s = [s lin(cx - r*cosd(a), cy - r*sind(a), cx + r*cosd(a), cy + r*sind(a))]; %#ok<AGROW>
end
end
function s = tejado()
s = '<line x1="2" y1="50" x2="68" y2="50" stroke-width="3"/>';
for x = 6:8:62
    s = [s sprintf('<line x1="%d" y1="51" x2="%d" y2="55" stroke-width="1.2"/>', x, x - 4)]; %#ok<AGROW>
end
end

% =========================================================================
%  UTILIDADES
% =========================================================================
function s = esc(s)
s = strrep(s, '&', '&amp;');
s = strrep(s, '<', '&lt;');
s = strrep(s, '>', '&gt;');
end

function escribir(fichero, txt)
fid = fopen(fichero, 'w', 'n', 'UTF-8');
if fid < 0, error('No se puede escribir %s', fichero); end
fprintf(fid, '%s', txt);
fclose(fid);
end

function nav = buscar_navegador()
cand = {'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', ...
        'C:\Program Files\Microsoft\Edge\Application\msedge.exe', ...
        'C:\Program Files\Google\Chrome\Application\chrome.exe'};
cand = cand(cellfun(@(p) exist(p, 'file') == 2, cand));
if isempty(cand)
    error('No se ha encontrado Edge ni Chrome para generar PNG y PDF.');
end
nav = cand{1};
end

function svg_a_png(nav, svgFile, pngFile, W, H)
url = ['file:///' strrep(svgFile, '\', '/')];
cmd = sprintf(['"%s" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=2 ' ...
               '--window-size=%d,%d --screenshot="%s" "%s"'], nav, W, H, pngFile, url);
[~, out] = system(cmd);
if ~exist(pngFile, 'file')
    warning('No se ha generado %s:\n%s', pngFile, out);
end
end

function html_a_pdf(nav, htmlFile, pdfFile)
tmpFile = [tempname '.pdf'];
url = ['file:///' strrep(htmlFile, '\', '/')];
cmd = sprintf('"%s" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="%s" "%s"', ...
              nav, tmpFile, url);
[~, out] = system(cmd);
if ~exist(tmpFile, 'file')
    warning('No se ha generado el PDF:\n%s', out);
    return
end
try
    movefile(tmpFile, pdfFile, 'f');
    fprintf('PDF generado: %s\n', pdfFile);
catch
    [d, n] = fileparts(pdfFile);
    alt = fullfile(d, sprintf('%s_%s.pdf', n, datestr(now, 'yyyymmdd_HHMMSS')));
    movefile(tmpFile, alt, 'f');
    warning('%s está abierto en un visor. PDF guardado como %s', pdfFile, alt);
end
end
