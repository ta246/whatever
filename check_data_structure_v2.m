% Script to check the structure of the Excel file
clear all;
clc;

% Try using readtable to check the Excel file structure
try
    disp('Checking Excel file structure...');
    excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
    
    % Check if file exists
    if exist(excel_path, 'file') ~= 2
        error(['找不到文件！请确认：1.路径正确；2.关闭Excel中打开的该文件。路径：', excel_path]);
    end
    
    % Read the table with variable names preserved
    price_data = readtable(excel_path, 'VariableNamingRule', 'preserve');
    
    disp('Excel file loaded successfully!');
    disp(['Number of rows: ', num2str(height(price_data))]);
    disp(['Number of columns: ', num2str(width(price_data))]);
    
    % Display all column names
    disp('\nAll column names:');
    for i = 1:width(price_data)
        disp(['Column ', num2str(i), ': ', price_data.Properties.VariableNames{i}]);
    end
    
    % Display first few rows of data
    disp('\nFirst few rows of data:');
    disp(head(price_data));
    
    % Check if required columns exist
    required_cols = {'Date', 'time', 'price'};
    for col = required_cols
        if ismember(col{1}, price_data.Properties.VariableNames)
            disp(['\nFound column: ', col{1}]);
        else
            disp(['\nMissing column: ', col{1}]);
        end
    end
    
    % Look for load and weather related columns
    disp('\nLooking for load and weather related columns:');
    load_keywords = {'load', '负荷', 'Load', 'LOAD'};
    weather_keywords = {'weather', '天气', 'Weather', 'WEATHER', 'temp', '温度', 'Temp', 'TEMP'};
    
    for i = 1:width(price_data)
        col_name = price_data.Properties.VariableNames{i};
        for kw = load_keywords
            if contains(col_name, kw{1})
                disp(['Load related column: ', col_name]);
                break;
            end
        end
        for kw = weather_keywords
            if contains(col_name, kw{1})
                disp(['Weather related column: ', col_name]);
                break;
            end
        end
    end
    
catch ME
    disp('Error loading Excel file:');
    disp(ME.message);
end