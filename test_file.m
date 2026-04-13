% Test if the file exists
clear all;
clc;

excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';

if exist(excel_path, 'file') == 2
    disp('File exists!');
else
    disp('File does not exist!');
    exit;
end

try
    % Try to read the first few rows
    [num, txt, raw] = xlsread(excel_path, 1, 'A1:Z10');
    disp('Successfully read file');
    disp('First 10 rows:');
    disp(raw);
catch ME
    disp('Error reading file:');
    disp(ME.message);
end