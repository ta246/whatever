% 检查数据文件结构
clear; clc;

try
    % 读取数据文件
    filename = 'shijiyunyundata.xlsx.xlsx';
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    
    % 显示列名
    disp('=== 列名信息 ===');
    disp(T.Properties.VariableNames);
    
    % 显示数据大小
    disp(['\n=== 数据大小 ===']);
    disp(['行数: ', num2str(height(T))]);
    disp(['列数: ', num2str(width(T))]);
    
    % 显示前10行数据
    disp('\n=== 前10行数据 ===');
    disp(head(T, 10));
    
    % 检查是否有负荷和天气相关列
    disp('\n=== 关键字搜索 ===');
    col_names = T.Properties.VariableNames;
    load_related = contains(lower(col_names), '负荷');
    weather_related = contains(lower(col_names), {'天气', '温度', '湿度', '风'});
    
    disp('负荷相关列:');
    disp(col_names(load_related));
    
    disp('\n天气相关列:');
    disp(col_names(weather_related));
    
    % 检查日期和时间列
    disp('\n=== 日期时间信息 ===');
    if ismember('Date', col_names)
        disp(['Date列类型: ', class(T.Date)]);
        disp(['Date列示例: ', char(T.Date(1:3))]);
    end
    
    if ismember('time', col_names)
        disp(['time列类型: ', class(T.time)]);
        disp(['time列示例: ', char(T.time(1:3))]);
    end
    
    % 检查price列
    disp('\n=== Price列信息 ===');
    if ismember('price', col_names)
        disp(['price列类型: ', class(T.price)]);
        disp(['price列统计:']);
        disp(['  均值: ', num2str(mean(T.price))]);
        disp(['  最大值: ', num2str(max(T.price))]);
        disp(['  最小值: ', num2str(min(T.price))]);
        disp(['  非NaN值数量: ', num2str(sum(~isnan(T.price)))]);
    end
    
catch ME
    disp(['错误: ', ME.message]);
end