% 检查数据文件的前几行
clear; clc;

try
    filename = 'shijiyunyundata.xlsx';
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    
    disp(['数据大小: ', num2str(height(T)), 'x', num2str(width(T))]);
    disp('列名:');
    disp(T.Properties.VariableNames);
    
    disp('前10行数据:');
    disp(head(T, 10));
    
    % 检查Date列
    if ismember('Date', T.Properties.VariableNames)
        disp('\nDate列前10个值:');
        disp(T.Date(1:10));
    end
    
    % 检查时间列
    if ismember('时间', T.Properties.VariableNames)
        disp('\n时间列前10个值:');
        disp(T.时间(1:10));
    end
    
    % 检查电价列
    if ismember('实时全网统一出清电价', T.Properties.VariableNames)
        disp('\n电价列前10个值:');
        disp(T.实时全网统一出清电价(1:10));
    end
    
catch ME
    disp(['错误: ', ME.message]);
end