% Simple script to check data structure
clear all;
clc;

% Try to read the file
try
    excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
    
    % Use readtable to get column names
    t = readtable(excel_path, 'VariableNamingRule', 'preserve');
    
    % Write output to file
    fid = fopen('data_structure_output.txt', 'w');
    fprintf(fid, 'Number of rows: %d\n', height(t));
    fprintf(fid, 'Number of columns: %d\n\n', width(t));
    fprintf(fid, 'Column names:\n');
    
    for i = 1:width(t)
        fprintf(fid, '%d: %s\n', i, t.Properties.VariableNames{i});
    end
    
    fprintf(fid, '\nFirst 10 rows:\n');
    for i = 1:min(10, height(t))
        fprintf(fid, 'Row %d: ', i);
        for j = 1:width(t)
            if ischar(t{i,j})
                fprintf(fid, '%s ', t{i,j});
            else
                fprintf(fid, '%g ', t{i,j});
            end
        end
        fprintf(fid, '\n');
    end
    
    fclose(fid);
    disp('Output written to data_structure_output.txt');
    
catch ME
    fid = fopen('data_structure_output.txt', 'w');
    fprintf(fid, 'Error: %s\n', ME.message);
    fclose(fid);
    disp('Error written to data_structure_output.txt');
end