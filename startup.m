% Projekt einrichten: Ordner src/ und scripts/ zum MATLAB-Pfad hinzufügen.
% Einmal nach dem Öffnen des Projekts ausführen:  start_proj
% Funktioniert unabhängig vom aktuellen Ordner, weil der Pfad relativ zu
% dieser Datei bestimmt wird.

projekt_ordner = fileparts(mfilename('fullpath'));
addpath(fullfile(projekt_ordner, 'src'), fullfile(projekt_ordner, 'scripts'));
fprintf('Projekt eingerichtet: src/ und scripts/ sind im Pfad.\n');
clear projekt_ordner
