% Simple test script to check if Matlab can read Excel files

% Test 1: Check if file exists
filename = 'data.xlsx.xlsx';
if exist(filename, 'file') == 2
    disp(['File exists: ', filename]);
else
    disp(['File does not exist: ', filename]);
    disp('Current directory:');
    disp(pwd);
    return;
end

% Test 2: Try to read the file
try
    data = readtable(filename);
    disp('Successfully read the file');
    disp(['Number of rows: ', num2str(height(data))]);
    disp(['Number of columns: ', num2str(width(data))]);
    disp('Column names:');
    disp(data.Properties.VariableNames);
    
    % Test 3: Check if columns are accessible
    if isfield(data, 'Date') && isfield(data, 'Price')
        disp('Required columns found: Date and Price');
        disp('First few rows:');
        disp(head(data));
    else
        disp('Required columns not found');
        disp('Available columns:');
        disp(data.Properties.VariableNames);
    end
catch ME
    disp('Error reading file:');
    disp(ME.message);
end

disp('Test completed');
