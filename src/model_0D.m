function [T, Q_R, Q_K] = model_0D(t, P_B, v, p)
    % ---------- Eingangsgrößen -----------------------------------------
    t   = t(:);
    Q_R = p.k_S*p.k_V*P_B(:);               % Wärmeeintrag (Gl. 7) [W]
    h   = waermeuebergang(v(:), p);      % [W/(m^2 K)]

    Q_R_t = griddedInterpolant(t, Q_R);     % zwischen den Stützstellen linear
    h_t   = griddedInterpolant(t, h);

    % ---------- Differentialgleichung lösen (Gl. 8) --------------------
    dTdt = @(tt, T) (Q_R_t(tt) - h_t(tt)*p.A*(T - p.T_inf)) / (p.m*p.c_p);

    % MaxStep verhindert, dass ode45 kurze Bremsungen überspringt
    opt = odeset('RelTol', 1e-6, 'MaxStep', max(diff(t)));
    sol = ode45(dTdt, [t(1), t(end)], p.T_0, opt);

    T   = deval(sol, t).';
    Q_K = h .* p.A .* (T - p.T_inf);
end


function h = waermeuebergang(v, p)
% Über die Oberfläche gemittelter Wärmeübergangskoeffizient h(v) in W/(m^2 K).
% Ausgleichsfunktionen aus Feier & Redfield (2018), Gl. 3 und Tab. 2.
% Die Temperaturdifferenz wird fest angesetzt (Annahme A5).
% Datenbasis: v = 4.47 bis 13.41 m/s, darüber und darunter extrapoliert.

    dT = 100;           % feste Bezugs-Temperaturdifferenz [K]

    %       k00      k10       k01     k11        k02
    k = [  1.896   0.01784    6.505  -0.009343   0.04511     % linke Reibfläche
          -5.393  -0.02127    9.065  -0.004336  -0.1002      % rechte Reibfläche
          43.60    0.006397  12.09   -0.005500  -0.1432      % Innenrand
          45.46   -0.02578   13.81   -0.004597  -0.2186 ];   % Außenrand

    flaechen = [p.A_reib; p.A_reib; p.A_innen; p.A_aussen];

    % Eine Zeile je Zeitpunkt, eine Spalte je Teilfläche
    h_teil = [ones(size(v)), dT*ones(size(v)), v, dT*v, v.^2] * k.';

    h = h_teil * flaechen / sum(flaechen);  % Flächenmittel
end
