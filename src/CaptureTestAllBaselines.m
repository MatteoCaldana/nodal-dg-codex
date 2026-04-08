function CaptureTestAllBaselines()
  root_dir = fileparts(mfilename("fullpath"));
  baseline_dir = fullfile(root_dir, "regression_baselines");

  if exist(baseline_dir, "dir") ~= 7
    mkdir(baseline_dir);
  end

  drivers = TestAllDrivers();
  manifest_path = fullfile(baseline_dir, "manifest.tsv");
  fid = fopen(manifest_path, "w");
  if fid < 0
    error("Could not open manifest for writing: %s", manifest_path);
  end

  unwind_fid = onCleanup(@() fclose(fid));

  fprintf(fid, "driver\tstatus\tbaseline_file\n");

  for i = 1:numel(drivers)
    driver = drivers{i};
    fprintf("Capturing %s\n", driver);

    try
      state = RunTestAllDriver(driver);
      baseline_file = fullfile(baseline_dir, strcat(driver, ".mat"));
      save("-mat7-binary", baseline_file, "-struct", "state");
      fprintf(fid, "%s\tok\t%s\n", driver, baseline_file);
    catch err
      fprintf(fid, "%s\terror\t%s\n", driver, err.message);
      rethrow(err);
    end
  end
end
