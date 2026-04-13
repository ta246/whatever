% Basic script to check data structure
clear all;
clc;

try
    excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
    
    % Check file existence
    if exist(excel_path, 'file') ~= 2
        error('File does not exist');
    end
    
    % Use xlsread to get raw data
    [num, txt, raw] = xlsread(excel_path, 1, 'A1:Z10');
    
    % Write basic info to file
    fid = fopen('data_basic_info.txt', 'w');
    fprintf(fid, 'File exists: YES\n');
    fprintf(fid, 'First 10 rows, first 26 columns:\n\n');
    
    for i = 1:size(raw, 1)
        fprintf(fid, 'Row %d: ', i);
        for j = 1:size(raw, 2)
            if ischar(raw{i,j})
                fprintf(fid, '%s\t', raw{i,j});
            elseif isnumeric(raw{i,j})
                fprintf(fid, '%g\t', raw{i,j});
            else
                fprintf(fid, 'N/A\t');
            end
        end
        fprintf(fid, '\n');
    end
    
    fclose(fid);
    disp('Basic info written to data_basic_info.txt');
    
catch ME
    fid = fopen('data_basic_info.txt', 'w');
    fprintf(fid, 'Error: %s\n', ME.message);
    fclose(fid);
    disp('Error written to data_basic_info.txt');
end