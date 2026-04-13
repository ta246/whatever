% 简单测试脚本
clear; clc;

try
    % 测试文件读取
    filename = 'shijiyunyundata.xlsx.xlsx';
    disp(['尝试读取文件: ', filename]);
    
    if exist(filename, 'file') == 2
        disp('文件存在');
        
        % 尝试读取表格
        T = readtable(filename, 'VariableNamingRule', 'preserve');
        disp(['读取成功，数据大小: ', num2str(height(T)), 'x', num2str(width(T))]);
        disp(['列名:']);
        disp(T.Properties.VariableNames);
        
        % 显示前5行
        disp('前5行数据:');
        disp(head(T, 5));
        
    else
        disp('文件不存在');
        disp(['当前目录: ', pwd]);
        disp('目录内容:');
        files = dir('.');
        for i = 1:length(files)
            if ~files(i).isdir
                disp(['  ', files(i).name]);
            end
        end
    end
    
catch ME
    disp(['错误: ', ME.message]);
    disp(['错误堆栈:']);
    disp(getReport(ME));
end