function [ok, message] = CompareBaselineStates(actual, expected, path)
  if nargin < 3
    path = "root";
  end

  abs_tol = 1e-10;
  rel_tol = 1e-8;
  [ok, message] = compare_values(actual, expected, path, abs_tol, rel_tol);
end

function [ok, message] = compare_values(actual, expected, path, abs_tol, rel_tol)
  if ~strcmp(class(actual), class(expected))
    ok = false;
    message = sprintf("%s class mismatch: got %s expected %s", path, class(actual), class(expected));
    return;
  end

  if isstruct(actual)
    [ok, message] = compare_structs(actual, expected, path, abs_tol, rel_tol);
    return;
  end

  if iscell(actual)
    [ok, message] = compare_cells(actual, expected, path, abs_tol, rel_tol);
    return;
  end

  if isa(actual, "function_handle")
    ok = strcmp(func2str(actual), func2str(expected));
    if ok
      message = "";
    else
      message = sprintf("%s function handle mismatch", path);
    end
    return;
  end

  if isnumeric(actual) || islogical(actual)
    [ok, message] = compare_numeric(actual, expected, path, abs_tol, rel_tol);
    return;
  end

  if ischar(actual)
    ok = isequal(actual, expected);
    if ok
      message = "";
    else
      message = sprintf("%s character data mismatch", path);
    end
    return;
  end

  if isstring(actual)
    ok = isequal(actual, expected);
    if ok
      message = "";
    else
      message = sprintf("%s string data mismatch", path);
    end
    return;
  end

  ok = isequaln(actual, expected);
  if ok
    message = "";
  else
    message = sprintf("%s value mismatch", path);
  end
end

function [ok, message] = compare_structs(actual, expected, path, abs_tol, rel_tol)
  if ~isequal(size(actual), size(expected))
    ok = false;
    message = sprintf("%s struct size mismatch", path);
    return;
  end

  actual_fields = sort(fieldnames(actual));
  expected_fields = sort(fieldnames(expected));
  if ~isequal(actual_fields, expected_fields)
    ok = false;
    message = sprintf("%s field mismatch", path);
    return;
  end

  for idx = 1:numel(actual)
    for j = 1:numel(actual_fields)
      field = actual_fields{j};
      if numel(actual) == 1
        child_path = sprintf("%s.%s", path, field);
      else
        child_path = sprintf("%s(%d).%s", path, idx, field);
      end

      [ok, message] = compare_values(actual(idx).(field), expected(idx).(field), child_path, abs_tol, rel_tol);
      if ~ok
        return;
      end
    end
  end

  ok = true;
  message = "";
end

function [ok, message] = compare_cells(actual, expected, path, abs_tol, rel_tol)
  if ~isequal(size(actual), size(expected))
    ok = false;
    message = sprintf("%s cell size mismatch", path);
    return;
  end

  for idx = 1:numel(actual)
    child_path = sprintf("%s{%d}", path, idx);
    [ok, message] = compare_values(actual{idx}, expected{idx}, child_path, abs_tol, rel_tol);
    if ~ok
      return;
    end
  end

  ok = true;
  message = "";
end

function [ok, message] = compare_numeric(actual, expected, path, abs_tol, rel_tol)
  if ~isequal(size(actual), size(expected))
    ok = false;
    message = sprintf("%s size mismatch", path);
    return;
  end

  if isequaln(actual, expected)
    ok = true;
    message = "";
    return;
  end

  actual_nan = isnan(actual);
  expected_nan = isnan(expected);
  if ~isequal(actual_nan, expected_nan)
    ok = false;
    message = sprintf("%s NaN pattern mismatch", path);
    return;
  end

  actual_inf = isinf(actual);
  expected_inf = isinf(expected);
  if ~isequal(actual_inf, expected_inf)
    ok = false;
    message = sprintf("%s Inf pattern mismatch", path);
    return;
  end

  if any(actual_inf(:))
    if ~isequal(sign(actual(actual_inf)), sign(expected(expected_inf)))
      ok = false;
      message = sprintf("%s Inf sign mismatch", path);
      return;
    end
  end

  finite_mask = ~(actual_nan | actual_inf);
  if ~any(finite_mask(:))
    ok = true;
    message = "";
    return;
  end

  actual_finite = actual(finite_mask);
  expected_finite = expected(finite_mask);
  abs_diff = abs(actual_finite - expected_finite);
  scale = max(abs(actual_finite), abs(expected_finite));
  allowed = abs_tol + rel_tol .* scale;

  if all(abs_diff <= allowed)
    ok = true;
    message = "";
    return;
  end

  max_abs_diff = max(abs_diff(:));
  max_allowed = max(allowed(:));
  ok = false;
  message = sprintf("%s numeric mismatch: max abs diff %.3e exceeds tolerance %.3e", path, max_abs_diff, max_allowed);
end
