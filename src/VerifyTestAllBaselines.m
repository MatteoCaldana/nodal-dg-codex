function VerifyTestAllBaselines()
  root_dir = fileparts(mfilename("fullpath"));
  baseline_dir = fullfile(root_dir, "regression_baselines");
  drivers = TestAllDrivers();

  report_path = fullfile(baseline_dir, "verification.tsv");
  fid = fopen(report_path, "w");
  if fid < 0
    error("Could not open verification report for writing: %s", report_path);
  end

  unwind_fid = onCleanup(@() fclose(fid));
  fprintf(fid, "driver\tstatus\tdetail\n");

  failures = 0;
  for i = 1:numel(drivers)
    driver = drivers{i};
    baseline_file = fullfile(baseline_dir, strcat(driver, ".mat"));
    fprintf("Verifying %s\n", driver);

    try
      expected = load(baseline_file);
      actual = RunTestAllDriver(driver);
      [ok, detail] = CompareBaselineStates(actual, expected);
      if ok
        fprintf(fid, "%s\tok\tmatch\n", driver);
      else
        fprintf(fid, "%s\tfail\t%s\n", driver, sanitize_detail(detail));
        failures = failures + 1;
      end
    catch err
      fprintf(fid, "%s\terror\t%s\n", driver, sanitize_detail(err.message));
      failures = failures + 1;
    end
  end

  if failures > 0
    error("%d baseline verification checks failed. See %s", failures, report_path);
  end
end

function text = sanitize_detail(text)
  text = strrep(text, sprintf("\n"), " ");
  text = strrep(text, sprintf("\r"), " ");
  text = strrep(text, sprintf("\t"), " ");
end
