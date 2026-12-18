function p = params()
% Gemeinsame Parameter für alle Modelle.   Aufruf: p = params();

    % ---------- Geometrie Reibring (Factsheet) -------------------------
    p.r_i   = 0.062;    % Innenradius [m]
    p.r_a   = 0.080;    % Außenradius [m]
    p.d     = 0.0018;   % Dicke [m]

    % ---------- Stoffwerte ---------------------------------------------
    p.rho   = 7800;     % Dichte [kg/m^3]
    p.c_p   = 460;      % spez. Wärmekapazität [J/(kg K)]

    % ---------- Aufteilung der Bremsleistung ---------------------------
    p.k_V   = 0.7;      % Anteil der Vorderradbremse [-]
    p.k_S   = 0.9;      % Anteil der Reibungswärme in die Scheibe [-]

    % ---------- Temperaturen -------------------------------------------
    p.T_inf = 20;       % Umgebungstemperatur [°C]
    p.T_0   = 20;       % Anfangstemperatur der Scheibe [°C]

    % ---------- Fahrrad und Strecke (Factsheet) ------------------------
    p.m_ges    = 88;        % Masse Fahrer + Rad [kg]
    p.gefaelle = 0.08;      % Gefälle [-]
    p.cwA      = 0.30;      % wirksame Stirnfläche c_w*A [m^2]
    p.c_roll   = 0.004;     % Rollwiderstandsbeiwert [-]
    p.rho_L    = 1.2;       % Luftdichte [kg/m^3]
    p.g        = 9.81;      % Erdbeschleunigung [m/s^2]

    % ---------- Fahrprofil (Factsheet) ---------------------------------
    p.n_kehren = 10;        % Anzahl der Kehren [-]
    p.v_max    = 60/3.6;    % Geschwindigkeit auf der Geraden [m/s]
    p.v_min    = 20/3.6;    % Geschwindigkeit in der Kehre [m/s]
    p.t_brems  = 5;         % Phase 1: Anbremsen [s]
    p.t_kehre  = 6;         % Phase 2: Kehre mit v_min [s]
    p.t_gerade = 14;        % Phase 4: Gerade mit v_max [s]
    p.dt       = 0.05;      % Zeitschritt der Simulation [s]

    % ---------- Abgeleitete Größen (0D_model.typ, Gl. 1) ---------------
    % Geometrie und Dichte nur hier in params.m ändern, nicht nachträglich
    % im Struct: Flächen und Masse würden sonst nicht neu berechnet.
    p.A_reib   = pi*(p.r_a^2 - p.r_i^2);    % eine Reibfläche [m^2]
    p.A_innen  = 2*pi*p.r_i*p.d;            % Innenrand [m^2]
    p.A_aussen = 2*pi*p.r_a*p.d;            % Außenrand [m^2]
    p.A        = 2*p.A_reib + p.A_innen + p.A_aussen;   % Oberfläche [m^2]
    p.m        = p.rho*p.A_reib*p.d;        % Masse [kg]
end
