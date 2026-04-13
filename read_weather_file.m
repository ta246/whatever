% Script to read the weather Excel file and extract actual electricity prices
clear all;
clc;

% Try using xlsread
try
    disp('Trying xlsread...');
    [num, txt, raw] = xlsread('c:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx');
    disp('Success!');
    disp('Number of rows:');
    disp(size(raw, 1));
    disp('Number of columns:');
    disp(size(raw, 2));
    disp('First few rows:');
    disp(raw(1:10, :));
    
    % Check if the column exists
    header_row = raw(1, :);
    disp('Header row:');
    disp(header_row);
    
    % Find the column index for "实时全网统一出清电价"
    price_column = find(strcmp(header_row, '实时全网统一出清电价'));
    if ~isempty(price_column)
        disp(['\nFound "实时全网统一出清电价" column at index: ', num2str(price_column)]);
        actual_prices = raw(2:end, price_column);
        actual_prices = cell2mat(actual_prices);
        disp('First few actual prices:');
        disp(actual_prices(1:10));
    else
        disp('\n"实时全网统一出清电价" column not found!');
        disp('Available columns:');
        disp(header_row);
    end
catch ME
    disp('Error with xlsread:');
    disp(ME.message);
end