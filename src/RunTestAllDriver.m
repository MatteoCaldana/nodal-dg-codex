function state = RunTestAllDriver(driver)
  root_dir = fileparts(mfilename("fullpath"));
  original_dir = pwd();
  unwind_dir = onCleanup(@() cd(original_dir));

  cd(root_dir);
  close all force;
  clear global;
  set(0, "defaultfigurevisible", "off");

  add_test_paths(root_dir);
  reset_random_state();

  eval(driver);

  state = collect_workspace_state({"driver", "root_dir", "original_dir", "state"});
end

function state = collect_workspace_state(excluded_names)
  vars = whos();
  state = struct();

  for i = 1:numel(vars)
    name = vars(i).name;
    if any(strcmp(name, excluded_names))
      continue;
    end

    state.(name) = eval(name);
  end
end

function add_test_paths(root_dir)
  addpath(fullfile(root_dir, "Codes1D"));
  addpath(fullfile(root_dir, "Codes2D"));
  addpath(fullfile(root_dir, "Codes3D"));
  addpath(fullfile(root_dir, "ServiceRoutines"));
  addpath(fullfile(root_dir, "CFD1D"));
  addpath(fullfile(root_dir, "CFD2D"));
  addpath(fullfile(root_dir, "Grid"));
  addpath(fullfile(root_dir, "Grid", "CFD"));
  addpath(fullfile(root_dir, "Grid", "3D"));
  addpath(fullfile(root_dir, "Grid", "CNS2D"));
  addpath(fullfile(root_dir, "Grid", "Euler2D"));
  addpath(fullfile(root_dir, "Grid", "Maxwell2D"));
  addpath(fullfile(root_dir, "Grid", "Other"));
end

function reset_random_state()
  if exist("rng", "file") == 2
    rng(0, "twister");
  else
    rand("state", 0);
    randn("state", 0);
  end
end
