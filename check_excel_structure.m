% Script to check the structure of the Excel file
clear all;
clc;

% Try using xlsread to check the Excel file structure
try
    disp('Checking Excel file structure...');
    [num, txt, raw] = xlsread('shijiyunyundata.xlsx');
    
    disp('Excel file loaded successfully!');
    disp(['Number of rows: ', num2str(size(raw, 1))]);
    disp(['Number of columns: ', num2str(size(raw, 2))]);
    
    % Display header row
    disp('\nHeader row:');
    header_row = raw(1, :);
    for i = 1:length(header_row)
        if iscell(header_row{i})
            disp(['Column ', num2str(i), ': ', header_row{i}]);
        else
            disp(['Column ', num2str(i), ': ', num2str(header_row{i})]);
        end
    end
    
    % Find the column index for "实时全网统一出清电价"
    price_column = find(strcmp(header_row, '实时全网统一出清电价'));
    if ~isempty(price_column)
        disp(['\nFound "实时全网统一出清电价" column at index: ', num2str(price_column)]);
        
        % Display first few rows of the price column
        disp('\nFirst few rows of "实时全网统一出清电价" column:');
        for i = 2:min(10, size(raw, 1))
            if iscell(raw{i, price_column})
                disp(['Row ', num2str(i), ': ', raw{i, price_column}]);
            else
                disp(['Row ', num2str(i), ': ', num2str(raw{i, price_column})]);
            end
        end
    else
        disp('\n"实时全网统一出清电价" column not found!');
        disp('Available columns:');
        for i = 1:length(header_row)
            if iscell(header_row{i})
                disp(['Column ', num2str(i), ': ', header_row{i}]);
            else
                disp(['Column ', num2str(i), ': ', num2str(header_row{i})]);
            end
        end
    end
catch ME
    disp('Error loading Excel file:');
    disp(ME.message);
end