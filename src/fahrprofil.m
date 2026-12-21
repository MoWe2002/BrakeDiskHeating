function [t, v, P_B, phase] = fahrprofil(p)
% Fahrprofil der Passabfahrt und daraus die gesamte Bremsleistung.
%
% Ein Zyklus besteht aus vier Phasen und wird p.n_kehren-mal wiederholt:
%   1 Anbremsen   2 Kehre (v_min)   3 freies Beschleunigen   4 Gerade (v_max)
%
% Ausgaben (Spaltenvektoren): Zeit [s], Geschwindigkeit [m/s],
%                             Bremsleistung [W], Nummer der Phase [-]

    % ---------- Kräfte am Fahrrad in Fahrtrichtung, ohne Bremse --------
    alpha   = atan(p.gefaelle);
    F_hang  = p.m_ges*p.g*sin(alpha);
    F_roll  = p.c_roll*p.m_ges*p.g*cos(alpha);
    F_luft  = @(v) 0.5*p.rho_L*p.cwA*v.^2;          % Windstille
    F_frei  = @(v) F_hang - F_roll - F_luft(v);     % > 0: Rad beschleunigt

    if F_frei(p.v_max) <= 0
        error('v_max wird ohne Treten nicht erreicht. Gefälle oder v_max anpassen.');
    end

    % ---------- Geschwindigkeit der vier Phasen ------------------------
    n1 = round(p.t_brems/p.dt);
    n2 = round(p.t_kehre/p.dt);
    n4 = round(p.t_gerade/p.dt);

    a_brems = (p.v_min - p.v_max)/p.t_brems;        % konstante Verzögerung
    v1 = p.v_max + a_brems*p.dt*(0:n1-1).';
    v2 = p.v_min*ones(n2, 1);
    v4 = p.v_max*ones(n4, 1);

    v3 = p.v_min;                                   % m*dv/dt = F_frei(v)
    while v3(end) < p.v_max
        v3(end+1, 1) = v3(end) + F_frei(v3(end))/p.m_ges*p.dt; %#ok<AGROW>
    end
    v3(end) = [];                                   % v_max gehört zu Phase 4
    n3 = numel(v3);

    % ---------- Bremsleistung: P_B = F_B*v mit F_B = F_frei - m*a ------
    v     = [v1; v2; v3; v4];
    phase = [1*ones(n1,1); 2*ones(n2,1); 3*ones(n3,1); 4*ones(n4,1)];

    a = zeros(size(v));
    a(phase == 1) = a_brems;

    P_B = (F_frei(v) - p.m_ges*a).*v;
    P_B(phase == 3) = 0;                            % freies Rollen
    P_B = max(P_B, 0);                              % Bremse treibt nicht an

    % ---------- Zyklus wiederholen -------------------------------------
    v     = repmat(v,     p.n_kehren, 1);
    P_B   = repmat(P_B,   p.n_kehren, 1);
    phase = repmat(phase, p.n_kehren, 1);
    t     = p.dt*(0:numel(v)-1).';
end
