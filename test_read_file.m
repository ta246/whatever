% Test script to read the Excel file
clear all;
clc;

% Try using readtable
try
    disp('Trying readtable...');
    T = readtable('shijiyunyundata.xlsx.xlsx');
    disp('Success!');
    disp('Number of rows:');
    disp(height(T));
    disp('Number of columns:');
    disp(width(T));
    disp('Variable names:');
    disp(T.Properties.VariableNames);
    disp('First few rows:');
    disp(head(T));
catch ME
    disp('Error with readtable:');
    disp(ME.message);
end

% Try using xlsread
try
    disp('\nTrying xlsread...');
    [num,txt,raw] = xlsread('shijiyunyundata.xlsx.xlsx');
    disp('Success!');
    disp('Number of rows:');
    disp(size(raw,1));
    disp('Number of columns:');
    disp(size(raw,2));
    disp('First few rows:');
    disp(raw(1:10,:));
catch ME
    disp('Error with xlsread:');
    disp(ME.message);
end