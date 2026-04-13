% Test script to load data and display output

% Clear workspace
clear all;
clc;

% Start diary to capture output
diary('test_output.txt');
disp('=== Starting test_data_load.m ===');


% Test 1: Check current directory
disp('Current directory:');
disp(pwd);

% Test 2: Check if file exists
filename = 'data.xlsx';
if exist(filename, 'file') == 2
    disp(['File exists: ', filename]);
else
    disp(['File does not exist: ', filename]);
    return;
end

% Test 3: Try to read the file with different options
try
    % First try with preserve variable names
    disp('\nTrying to read file with VariableNamingRule=preserve:');
    data = readtable(filename, 'VariableNamingRule', 'preserve');
    disp('Successfully read the file');
    disp(['Number of rows: ', num2str(height(data))]);
    disp(['Number of columns: ', num2str(width(data))]);
    disp('Column names:');
    disp(data.Properties.VariableNames);
    
    % Check first few rows
    disp('\nFirst 5 rows:');
    disp(head(data, 5));
    
    % Check data types
    disp('\nData types:');
    for i = 1:width(data)
        col_name = data.Properties.VariableNames{i};
        col_data = data.(col_name);
        disp([col_name, ': ', class(col_data)]);
    end
    
    % Test 4: Try to access columns
    disp('\nTrying to access columns:');
    if isfield(data, 'Date')
        disp('Date column exists');
        dates = data.Date;
        disp(['Date column length: ', num2str(length(dates))]);
    else
        disp('Date column does not exist');
    end
    
    if isfield(data, 'Price')
        disp('Price column exists');
        prices = data.Price;
        disp(['Price column length: ', num2str(length(prices))]);
    else
        disp('Price column does not exist');
    end
    
catch ME
    disp('Error:');
    disp(ME.message);
end

disp('\nTest completed');

% Stop diary
diary off;
disp('Output saved to test_output.txt');
