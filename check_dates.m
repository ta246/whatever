% 检查数据文件中的日期范围
clear; clc;

try
    filename = 'shijiyunyundata.xlsx';
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    
    % 转换Date列
    T.Date = datetime(T.Date, 'InputFormat', 'yyyy-MM-dd');
    
    % 检查日期范围
    min_date = min(T.Date);
    max_date = max(T.Date);
    
    disp(['日期范围: ', datestr(min_date), ' 到 ', datestr(max_date)]);
    disp(['年份范围: ', num2str(year(min_date)), ' 到 ', num2str(year(max_date))]);
    
    % 检查2025年的数据
    year_2025 = T(year(T.Date) == 2025, :);
    disp(['2025年数据点数量: ', num2str(height(year_2025))]);
    
    if height(year_2025) > 0
        disp(['2025年日期范围: ', datestr(min(year_2025.Date)), ' 到 ', datestr(max(year_2025.Date))]);
    end
    
    % 检查是否有6月的数据
    june_2025 = year_2025(month(year_2025.Date) == 6, :);
    disp(['2025年6月数据点数量: ', num2str(height(june_2025))]);
    
    if height(june_2025) > 0
        disp(['2025年6月日期范围: ', datestr(min(june_2025.Date)), ' 到 ', datestr(max(june_2025.Date))]);
    end
    
    % 检查6月1日的数据
    june1_2025 = june_2025(day(june_2025.Date) == 1, :);
    disp(['2025年6月1日数据点数量: ', num2str(height(june1_2025))]);
    
    if height(june1_2025) > 0
        disp('找到2025年6月1日的数据！');
    else
        disp('未找到2025年6月1日的数据');
    end
    
catch ME
    disp(['错误: ', ME.message]);
end