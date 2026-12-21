% Projekt einrichten: Ordner src/ und scripts/ zum MATLAB-Pfad hinzufügen.

projekt_ordner = fileparts(mfilename('fullpath'));
addpath(fullfile(projekt_ordner, 'src'), fullfile(projekt_ordner, 'scripts'));
fprintf('Projekt eingerichtet: src/ und scripts/ sind im Pfad.\n');
clear projekt_ordner
