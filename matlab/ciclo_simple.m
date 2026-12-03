function res = ciclo_simple(fluido, z, to, tk, RU, SUB, Rend, modo)
% CICLO_SIMPLE  Parametros energeticos de un ciclo simple de compresion de vapor
%               (refrigeracion y bomba de calor) con REFPROP via refpropm.m
%
%   res = ciclo_simple(fluido, z, to, tk, RU, SUB, Rend)           % refrigeracion
%   res = ciclo_simple(fluido, z, to, tk, RU, SUB, Rend, 'bc')     % bomba de calor
%   res = ciclo_simple(fluido, z, to, tk, RU, SUB, Rend, struct('evap','dew','cond','bubble'))
%
% ENTRADAS
%   fluido  nombre REFPROP (char) de fluido puro o mezcla predefinida:
%               'R134a', 'propane', 'ammonia', 'R410A.MIX'
%           o cell con los componentes de una mezcla a medida:
%               {'R32','R125'}
%   z       fracciones masicas de los componentes (vector). [] si pure/.MIX.
%           Se descartan los ceros y se normaliza a suma 1.
%   to      temperatura de evaporacion de referencia [C]
%   tk      temperatura de condensacion de referencia [C]
%   RU      recalentamiento util [K]
%   SUB     subenfriamiento [K]
%   Rend    rendimiento global del compresor (isentropico global) [-]
%   modo    (opcional) criterio de presiones para fluidos con glide:
%             'ref' (defecto) refrigeracion, como el Excel:
%                     po = Psat(to, Q=1)  (to = rocio)
%                     pk = Psat(tk, Q=0)  (tk = burbuja)
%             'bc'  bomba de calor:
%                     po = Psat(to, Q=1)  (to = rocio)
%                     pk = Psat(tk, Q=1)  (tk = rocio)
%             o un struct con campos evap ('dew'|'bubble') y cond ('dew'|'bubble')
%             para forzar cualquier combinacion.
%
% CRITERIO (Excel -> modo 'ref'; modo 'bc' solo cambia la condensacion)
%   T1 = Trocio(po) + RU          (recalentamiento sobre el punto de rocio)
%   T3 = Tburbuja(pk) - SUB       (subenfriamiento bajo el punto de burbuja)
%   h2 = h1 + (h2s - h1)/Rend     (todo el rendimiento global en la compresion)
%   h4 = h3                       (expansion isentalpica)
%   Para fluidos puros Trocio = Tburbuja = Tsat y ambos modos coinciden.
%
% SALIDAS (struct res), unidades: bar, C, kJ/kg, m3/kg, kJ/m3
%   po, pk        presiones de trabajo [bar]
%   t             relacion de compresion pk/po [-]
%   glide_o       Trocio(po) - T4, glide a la entrada del evaporador [K] (como Excel)
%   glide_k       Trocio(pk) - Tburbuja(pk), glide en condensacion [K]
%   qo, qk, wc    efecto frigorifico, calor cedido, trabajo especifico [kJ/kg]
%   COP           qo/wc (refrigeracion)
%   COPh          qk/wc (bomba de calor)
%   vsuc          volumen especifico en la aspiracion [m3/kg]
%   vdis, vliq    volumen especifico en la descarga (2) y salida condensador (3) [m3/kg]
%   VCC, VCH      capacidad volumetrica frigorifica qo/vsuc y calorifica qk/vsuc [kJ/m3]
%   Tdis          temperatura de descarga [C]
%   estados       tabla con los puntos 1, 2s, 2, 3, 4
%   modo          criterio aplicado (struct evap/cond)
%   ok, err       true/false y mensaje de error (si falla, las salidas son NaN)
%
% EJEMPLOS
%   r = ciclo_simple('R134a', [], 5, 35, 5, 1, 0.7);
%   r = ciclo_simple({'R1234yf','R134a'}, [0.56 0.44], 5, 35, 5, 1, 0.7);
%   r = ciclo_simple({'R32','R1234yf'}, [0.215 0.785], 5, 35, 5, 1, 0.7, 'bc');
%   ciclo_simple('R410A.MIX', [], 5, 45, 5, 5, 0.7, 'bc');   % sin salida: imprime resumen
%
% VALIDACION (hoja CHILLERS del Excel; to=5, tk=35, RU=5, SUB=1, Rend=0.7)
%   R134a: qo=158.532  wc=28.364  COP=5.5892  VCC=2645.9  Tdis=51.21
%          t=2.5367    po=3.4966 bar  pk=8.8698 bar
%   R290 : qo=299.254  wc=54.372  COP=5.5038  VCC=3487.4  Tdis=50.81
%   NH3  : qo=1119.62  wc=196.82  COP=5.6886  VCC=4494.0  Tdis=101.98
%
% Requiere refpropm.m (y REFPROP) en el path de Matlab.

    % ---- criterio de presiones segun aplicacion -----------------------
    if nargin < 8 || isempty(modo), modo = 'ref'; end
    if isstring(modo) && isscalar(modo), modo = char(modo); end
    if ischar(modo)
        switch lower(modo)
            case 'ref', crit = struct('evap','dew','cond','bubble');
            case 'bc',  crit = struct('evap','dew','cond','dew');
            otherwise, error('modo debe ser ''ref'', ''bc'' o un struct evap/cond.');
        end
    else
        crit = modo;
        if ~isfield(crit,'evap') || isempty(crit.evap), crit.evap = 'dew';    end
        if ~isfield(crit,'cond') || isempty(crit.cond), crit.cond = 'bubble'; end
    end

    % ---- resultado inicializado a NaN ---------------------------------
    campos = {'po','pk','t','glide_o','glide_k','qo','qk','wc','COP','COPh', ...
              'vsuc','vdis','vliq','VCC','VCH','Tdis'};
    res = struct();
    for i = 1:numel(campos), res.(campos{i}) = NaN; end
    res.estados = [];
    res.modo = crit;
    res.ok  = false;
    res.err = '';

    try
        % ---- fluido -> argumentos de refpropm -------------------------
        fluido = cellstr(fluido);
        if numel(fluido) == 1
            args = fluido;                       % puro o mezcla predefinida
        else
            z = z(:)';
            if numel(z) ~= numel(fluido)
                error('z debe tener una fraccion masica por componente.');
            end
            if any(z < 0) || sum(z) <= 0
                error('Fracciones masicas no validas.');
            end
            keep   = z > 0;
            fluido = fluido(keep);
            z      = z(keep) / sum(z(keep));
            if numel(fluido) == 1
                args = fluido;
            else
                args = [fluido(:)', {z}];
            end
        end
        res.fluido = strjoin(fluido, '/');

        if to >= tk, error('to debe ser menor que tk.'); end
        if Rend <= 0 || Rend > 1, error('Rend debe estar en (0,1].'); end

        % refpropm: P [kPa], T [K], h [J/kg], s [J/kg/K], D [kg/m3]
        rp = @(prop, s1, v1, s2, v2) refpropm(prop, s1, v1, s2, v2, args{:});

        T0 = to + 273.15;
        Tk = tk + 273.15;

        % ---- presiones de trabajo (criterio glide) --------------------
        switch lower(crit.evap)
            case 'dew',    po = rp('P','T',T0,'Q',1);
            case 'bubble', po = rp('P','T',T0,'Q',0);
            otherwise, error('crit.evap debe ser ''dew'' o ''bubble''.');
        end
        switch lower(crit.cond)
            case 'bubble', pk = rp('P','T',Tk,'Q',0);
            case 'dew',    pk = rp('P','T',Tk,'Q',1);
            otherwise, error('crit.cond debe ser ''dew'' o ''bubble''.');
        end

        Tdew_o = rp('T','P',po,'Q',1);           % rocio en evaporador
        Tbub_k = rp('T','P',pk,'Q',0);           % burbuja en condensador
        Tdew_k = rp('T','P',pk,'Q',1);           % rocio en condensador

        % ---- 1: aspiracion (po, rocio + RU) ---------------------------
        if RU > 0
            T1 = Tdew_o + RU;
            [h1, s1, d1] = rp('HSD','T',T1,'P',po);
        else
            T1 = Tdew_o;
            [h1, s1, d1] = rp('HSD','P',po,'Q',1);
        end

        % ---- 2s y 2: descarga isentropica y real ----------------------
        h2s = rp('H','P',pk,'S',s1);
        h2  = h1 + (h2s - h1) / Rend;
        [T2, d2] = rp('TD','P',pk,'H',h2);

        % ---- 3: salida condensador (pk, burbuja - SUB) ----------------
        if SUB > 0
            T3 = Tbub_k - SUB;
            [h3, d3] = rp('HD','T',T3,'P',pk);
        else
            T3 = Tbub_k;
            [h3, d3] = rp('HD','P',pk,'Q',0);
        end

        % ---- 4: entrada evaporador (expansion isentalpica) ------------
        h4 = h3;
        T4 = rp('T','P',po,'H',h4);

        % ---- parametros energeticos -----------------------------------
        vsuc = 1 / d1;                           % m3/kg
        qo   = (h1 - h4) / 1e3;                  % kJ/kg
        qk   = (h2 - h3) / 1e3;
        wc   = (h2 - h1) / 1e3;

        res.po      = po / 100;                  % bar
        res.pk      = pk / 100;
        res.t       = pk / po;
        res.glide_o = Tdew_o - T4;
        res.glide_k = Tdew_k - Tbub_k;
        res.qo      = qo;
        res.qk      = qk;
        res.wc      = wc;
        res.COP     = qo / wc;
        res.COPh    = qk / wc;
        res.vsuc    = vsuc;
        res.vdis    = 1 / d2;
        res.vliq    = 1 / d3;
        res.VCC     = qo / vsuc;                 % kJ/m3
        res.VCH     = qk / vsuc;
        res.Tdis    = T2 - 273.15;               % C

        Punto  = {'1 asp';'2s des,s';'2 des';'3 k,out';'4 o,in'};
        P_bar  = [po; pk; pk; pk; po] / 100;
        T_C    = [T1; NaN; T2; T3; T4] - 273.15;
        h_kJkg = [h1; h2s; h2; h3; h4] / 1e3;
        D_kgm3 = [d1; NaN; d2; d3; NaN];
        res.estados = table(Punto, P_bar, T_C, h_kJkg, D_kgm3);
        res.ok = true;

    catch ME
        res.err = ME.message;
    end

    % ---- sin argumento de salida: imprime resumen ---------------------
    if nargout == 0
        if res.ok
            fprintf('%s | to=%g C (%s), tk=%g C (%s), RU=%g K, SUB=%g K, Rend=%g\n', ...
                res.fluido, to, crit.evap, tk, crit.cond, RU, SUB, Rend);
            fprintf('po=%.4f bar  pk=%.4f bar  t=%.3f  glide_o=%.3f K  glide_k=%.3f K\n', ...
                res.po, res.pk, res.t, res.glide_o, res.glide_k);
            fprintf('qo=%.3f  qk=%.3f  wc=%.3f kJ/kg\n', res.qo, res.qk, res.wc);
            fprintf('COP=%.4f  COPh=%.4f  vsuc=%.5f m3/kg  Tdis=%.2f C\n', ...
                res.COP, res.COPh, res.vsuc, res.Tdis);
            fprintf('VCC=%.1f  VCH=%.1f kJ/m3\n', res.VCC, res.VCH);
        else
            fprintf('Error: %s\n', res.err);
        end
        clear res
    end
end
