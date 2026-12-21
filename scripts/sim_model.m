% Simulation der Passabfahrt aus dem Factsheet mit dem 0D-Modell der Bremsscheibe
% Szenario: 10 Kehren bei 8 % Gefälle, je Zyklus Bremsen 60 -> 20 km/h, Kehre,
% freies Beschleunigen und Gerade mit 60 km/h (Werte in params.m)
% Ablauf: Parameter -> Fahrprofil -> Modell -> Auswertung -> Plots
clear; close all; clc

%% Simulation
p = params();
% Hier Varianten rechnen, z. B.:  p.k_S = 1;  p.gefaelle = 0.10;

[t, v, P_B, phase] = fahrprofil(p);
[T, Q_R, Q_K]      = model_0D(t, P_B, v, p);

%% Auswertung je Kehre
n_zyklus = numel(t)/p.n_kehren;                 % Zeitschritte je Zyklus
t_zyklus = n_zyklus*p.dt;                       % Dauer eines Zyklus [s]
T_zyklus = reshape(T, n_zyklus, p.n_kehren);    % eine Spalte je Kehre

[T_max, i_max] = max(T_zyklus);
T_min          = min(T_zyklus);
t_max          = t(i_max + (0:p.n_kehren-1)*n_zyklus);

% Eingeschwungen, sobald die Spitze um weniger als toleranz steigt
toleranz = 1;                                   % [K]
k_ein    = find(diff(T_max) < toleranz, 1) + 1;

% Energien seit Beginn der Abfahrt [kJ]
E_R = cumtrapz(t, Q_R)/1000;                    % eingetragen
E_K = cumtrapz(t, Q_K)/1000;                    % abgegeben
E_S = p.m*p.c_p*(T - p.T_0)/1000;               % in der Scheibe gespeichert

strecke = trapz(t, v);                           % [m]
fprintf('Zyklus (Phase 1-4):        %s s\n', strjoin(compose('%.0f', p.dt*accumarray(phase(1:n_zyklus), 1)), ' + '));
fprintf('Strecke / Höhe / Dauer:    %.1f km / %.0f Hm / %.1f min\n', ...
        strecke/1000, strecke*sin(atan(p.gefaelle)), t(end)/60);
fprintf('Spitzentemperatur:         %.0f °C (erste Kehre %.0f °C)\n', max(T), T_max(1));
if isempty(k_ein)
    fprintf('Eingeschwungen:            nein (Toleranz %g K)\n', toleranz);
else
    fprintf('Eingeschwungen:            ab Kehre %d (Toleranz %g K)\n', k_ein, toleranz);
end
fprintf('Wärme ein / ab / Speicher: %.1f / %.1f / %.1f kJ\n', E_R(end), E_K(end), E_S(end));
fprintf('Fehler der Energiebilanz:  %.3f %%\n', 100*abs(E_R(end) - E_K(end) - E_S(end))/E_R(end));

%% Farben
blau = [0 51 97]/255;       % Temperatur, Geschwindigkeit
rot  = [200 16 46]/255;     % eingetragene Wärme
kalt = [42 122 184]/255;    % abgegebene Wärme
grau = [154 165 177]/255;   % gespeicherte Wärme, Vergleichskurve

%% Plot 1: Zeitverlauf der Abfahrt
f1 = neue_figur('Zeitverlauf', 1000, 750);
tl = tiledlayout(f1, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, '0D-Modell: Passabfahrt', 'FontWeight', 'bold');

ax(1) = neue_achse(tl);
bremsphasen(ax(1), t, phase, p.dt);
plot(ax(1), t, 3.6*v, 'Color', blau, 'LineWidth', 1.5);
ylim(ax(1), [0, 1.15*3.6*p.v_max]);
ylabel(ax(1), 'v in km/h');
title(ax(1), 'Geschwindigkeit (grau hinterlegt: Anbremsen vor der Kehre)');

ax(2) = neue_achse(tl);
bremsphasen(ax(2), t, phase, p.dt);
h_R = plot(ax(2), t, Q_R/1000, 'Color', rot,  'LineWidth', 1.5);
h_K = plot(ax(2), t, Q_K/1000, 'Color', kalt, 'LineWidth', 1.5);
ylim(ax(2), [0, 1.35*max(Q_R)/1000]);
ylabel(ax(2), 'Wärmestrom in kW');
title(ax(2), 'Wärmeströme der Scheibe');
legend(ax(2), [h_R, h_K], {'Reibungswärme (ein)', 'Konvektion (ab)'}, ...
       'Location', 'northeast', 'Orientation', 'horizontal', 'Box', 'off');

ax(3) = neue_achse(tl);
bremsphasen(ax(3), t, phase, p.dt);
plot(ax(3), t, T, 'Color', blau, 'LineWidth', 1.5);
plot(ax(3), t_max, T_max, 'o', 'MarkerSize', 6, ...
     'MarkerFaceColor', blau, 'MarkerEdgeColor', 'w');
for k = unique([1, p.n_kehren])                 % erste und letzte Spitze
    text(ax(3), t_max(k) - 5, T_max(k) + 0.04*max(T), sprintf('%.0f °C', T_max(k)), ...
         'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');
end
ylim(ax(3), [0, 1.25*max(T)]);
ylabel(ax(3), 'T in °C');
xlabel(ax(3), 'Zeit in s');
title(ax(3), 'Scheibentemperatur mit Spitzenwert je Kehre');

linkaxes(ax, 'x');
xlim(ax(1), [0, t(end)]);
xticklabels(ax(1:2), {});

%% Plot 2: Einschwingen
f2 = neue_figur('Einschwingen', 1000, 420);
tl = tiledlayout(f2, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

a1 = neue_achse(tl);
kehren = 1:p.n_kehren;
h_max = plot(a1, kehren, T_max, '-o', 'Color', blau, 'LineWidth', 1.5, ...
             'MarkerSize', 7, 'MarkerFaceColor', blau);
h_min = plot(a1, kehren, T_min, '-o', 'Color', blau, 'LineWidth', 1.5, ...
             'MarkerSize', 7, 'MarkerFaceColor', 'w');
xlim(a1, [0.5, p.n_kehren + 0.5]);
ylim(a1, [0, 1.25*max(T)]);
xticks(a1, kehren);
xlabel(a1, 'Kehre');
ylabel(a1, 'T in °C');
title(a1, 'Höchste und tiefste Temperatur je Kehre');
legend(a1, [h_max, h_min], {'Maximum', 'Minimum'}, ...
       'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');

a2 = neue_achse(tl);
tau = p.dt*(0:n_zyklus-1);
bremsphasen(a2, tau, phase(1:n_zyklus), p.dt);
grenzen = [0; cumsum(p.dt*accumarray(phase(1:n_zyklus), 1))];
xline(a2, grenzen(2:4), 'Color', [0.75 0.75 0.75]);
for k = 1:4                                     % Phasennummern wie im Factsheet
    text(a2, mean(grenzen(k:k+1)), 0.06*max(T), sprintf('%d', k), ...
         'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end
h_1 = plot(a2, tau, T_zyklus(:, 1),   'Color', grau, 'LineWidth', 2);
h_n = plot(a2, tau, T_zyklus(:, end), 'Color', blau, 'LineWidth', 2);
xlim(a2, [0, t_zyklus]);
ylim(a2, [0, 1.25*max(T)]);
xlabel(a2, {'Zeit seit Bremsbeginn in s', '1 Bremsen, 2 Kehre, 3 Beschleunigen, 4 Gerade'});
ylabel(a2, 'T in °C');
title(a2, 'Temperaturverlauf innerhalb eines Zyklus');
legend(a2, [h_1, h_n], {'Kehre 1', sprintf('Kehre %d', p.n_kehren)}, ...
       'Location', 'north', 'Orientation', 'horizontal', 'Box', 'off');

%% Plot 3: Energiebilanz
f3 = neue_figur('Energiebilanz', 800, 450);
a3 = neue_achse(tiledlayout(f3, 1, 1, 'Padding', 'compact'));
flaeche = area(a3, t, [E_K, E_S], 'EdgeColor', 'w', 'LineWidth', 0.5);
flaeche(1).FaceColor = kalt;
flaeche(2).FaceColor = grau;
h_E = plot(a3, t, E_R, 'Color', rot, 'LineWidth', 2);
xlim(a3, [0, t(end)]);
xlabel(a3, 'Zeit in s');
ylabel(a3, 'Energie in kJ');
title(a3, 'Energiebilanz seit Beginn der Abfahrt');
legend(a3, [h_E, flaeche(2), flaeche(1)], ...
       {'durch Reibung eingetragen', 'in der Scheibe gespeichert', 'durch Konvektion abgegeben'}, ...
       'Location', 'northwest', 'Box', 'off');

%% Hilfsfunktionen für die Plots
function f = neue_figur(name, breite, hoehe)
    f = figure('Name', name, 'Color', 'w', 'Position', [80, 80, breite, hoehe]);
    if isprop(f, 'Theme')       % ab R2025a: immer heller Hintergrund
        f.Theme = 'light';
    end
end

function ax = neue_achse(tl)
    ax = nexttile(tl);
    hold(ax, 'on');
    grid(ax, 'on');
    set(ax, 'FontSize', 10, 'GridAlpha', 0.12, 'Layer', 'bottom');
end

function bremsphasen(ax, t, phase, dt)
% Hinterlegt jede Phase 1 (Anbremsen) grau
    aktiv = [0; phase(:) == 1; 0];
    von   = t(diff(aktiv(1:end-1)) == 1);
    bis   = t(diff(aktiv(2:end)) == -1) + dt;
    for k = 1:numel(von)
        xregion(ax, von(k), bis(k), 'FaceColor', [0.5 0.5 0.5], 'FaceAlpha', 0.18);
    end
end
