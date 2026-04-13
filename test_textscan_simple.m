% Test script to read the file using textscan
clear all;
clc;

% Try using textscan
try
    disp('Trying textscan...');
    fid = fopen('shijiyunyundata.xlsx', 'r');
    if fid == -1
        disp('Error opening file');
        return;
    end
    
    % Read first 20 lines
    for i = 1:20
        line = fgetl(fid);
        if line == -1
            break;
        end
        disp([num2str(i), ': ', line]);
    end
    
    fclose(fid);
    disp('Success!');
catch ME
    disp('Error with textscan:');
    disp(ME.message);
end