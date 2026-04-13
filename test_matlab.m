% Test script to verify Matlab can read Excel files
% This is a simple test to check if Matlab is working properly

try
    % Test 1: Check if Excel file exists
    filename = '内蒙古蒙西现货市场数据库.xlsx';
    if exist(filename, 'file') == 2
        disp(['Excel file found: ', filename]);
    else
        disp(['Excel file not found: ', filename]);
        disp('Current directory:');
        disp(pwd);
    end
    
    % Test 2: Try to read the file
    try
        data = readtable(filename);
        disp('Successfully read Excel file');
        disp(['Number of rows: ', num2str(height(data))]);
        disp(['Number of columns: ', num2str(width(data))]);
        disp('Column names:');
        disp(data.Properties.VariableNames);
    catch ME
        disp('Error reading Excel file:');
        disp(getReport(ME));
    end
    
    % Test 3: Check if required toolboxes are available
    try
        % Check if Econometrics Toolbox is available (for ARIMA)
        which('autoarima');
        disp('Econometrics Toolbox is available');
    catch ME
        disp('Econometrics Toolbox is not available:');
        disp(getReport(ME));
    end
    
catch ME
    disp('General error:');
    disp(getReport(ME));
end

disp('Test completed');
