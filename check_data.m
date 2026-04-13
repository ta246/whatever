% Script to check the actual data in the Excel file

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
    
    % Test 3: Check first few rows of all columns
    disp('\nFirst 5 rows of all columns:');
    disp(head(data, 5));
    
    % Test 4: Check data types of each column
    disp('\nData types of each column:');
    for i = 1:width(data)
        col_name = data.Properties.VariableNames{i};
        col_data = data.(col_name);
        disp([col_name, ': ', class(col_data)]);
    end
    
    % Test 5: Try to find columns with numeric data (potential price columns)
    disp('\nColumns with numeric data:');
    numeric_cols = {};
    for i = 1:width(data)
        col_name = data.Properties.VariableNames{i};
        col_data = data.(col_name);
        if isnumeric(col_data)
            numeric_cols{end+1} = col_name;
            disp([col_name, ' (numeric)']);
        end
    end
    
    % Test 6: Show sample data from numeric columns
    if ~isempty(numeric_cols)
        disp('\nSample data from numeric columns:');
        for i = 1:length(numeric_cols)
            col_name = numeric_cols{i};
            col_data = data.(col_name);
            disp(['\n', col_name, ':']);
            disp(col_data(1:5));
        end
    end
    
catch ME
    disp('Error reading file:');
    disp(ME.message);
end

disp('\nData check completed');
