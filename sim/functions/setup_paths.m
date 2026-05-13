function setup_paths()
% Add iso2mesh, redbird, and this sim's functions/ to the Octave path.
% Resilient to being called from any working directory.
here     = fileparts(mfilename('fullpath'));   % .../sim/functions
sim_root = fullfile(here, '..');                % .../sim
proj     = fullfile(sim_root, '..');            % .../redbird-sim
addpath(genpath(fullfile(proj, 'iso2mesh')));
addpath(genpath(fullfile(proj, 'redbird', 'matlab')));
addpath(here);
end
