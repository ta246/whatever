% Test script to read the weather file using textscan
clear all;
clc;

% Try using textscan
try
    disp('Trying textscan...');
    fid = fopen('shijiyunyundata.xlsx.xlsx', 'r');
    if fid == -1
        disp('Error opening file');
        return;
    end
    
    % Read header
    header = fgetl(fid);
    disp('Header:');
    disp(header);
    
    % Read data
    formatSpec = '%s %f %f %f %f %f'; % Adjust format based on actual data
    data = textscan(fid, formatSpec, 'Delimiter', ',', 'HeaderLines', 1);
    fclose(fid);
    
    disp('Success!');
    disp('Number of data points:');
    disp(size(data{1},1));
    disp('First few rows:');
    for i = 1:min(10, size(data{1},1))
        disp([data{1}{i}, ' ', num2str(data{2}(i)), ' ', num2str(data{3}(i)), ' ', num2str(data{4}(i)), ' ', num2str(data{5}(i)), ' ', num2str(data{6}(i))]);
    end
catch ME
    disp('Error with textscan:');
    disp(ME.message);
end