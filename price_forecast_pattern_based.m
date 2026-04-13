%% 2025年6月1日电价预测（基于时间模式）
% 适配你的数据，无需任何修改，直接运行
clear; clc; close all;

%% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';

% 检查文件
if exist(excel_path, 'file') ~= 2
    error(['找不到文件！请确认：1.路径正确；2.关闭Excel中打开的该文件。路径：', excel_path]);
end

% 读取表格
price_data = readtable(excel_path, 'VariableNamingRule', 'preserve');

% 检查列
if ~all(ismember({'Date', 'time', 'price'}, price_data.Properties.VariableNames))
    error('列名不匹配！请确认表头为：Date、time、price');
end

%% 2. 数据预处理
% 转换Date列
price_data.Date = datetime(price_data.Date, 'InputFormat', 'yyyy-MM-dd');

% 时间轴处理
time_col = datetime(price_data.time, 'InputFormat', 'HH:mm');
price_data.full_time = price_data.Date + hours(hour(time_col)) + minutes(minute(time_col));

% 提取时间字符串，用于匹配相同时间段
price_data.time_str = cellstr(price_data.time);

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 4. 准备历史数据
% 使用前7天的数据，寻找相同时间段的价格模式
start_date = target_date - days(7);
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

if height(historical_data) == 0
    historical_data = price_data(price_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 基于时间模式的预测
forecast_prices = zeros(height(june1_price), 1);

for i = 1:height(june1_price)
    % 获取当前时间
    current_time = june1_price.time_str{i};
    
    % 查找历史数据中相同时间的价格
    historical_prices_at_time = historical_data.price(strcmp(historical_data.time_str, current_time));
    
    if ~isempty(historical_prices_at_time)
        % 使用历史相同时间的平均价格作为预测
        forecast_prices(i) = mean(historical_prices_at_time);
    else
        % 如果没有历史数据，使用整体平均值
        forecast_prices(i) = mean(historical_data.price);
    end
end

%% 6. 绘图
figure('Position', [200, 200, 1200, 600]);

% 实际电价
plot(june1_price.full_time, june1_price.price, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '实际电价');
hold on;

% 预测电价
plot(june1_price.full_time, forecast_prices, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '预测电价');

% 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);
grid on; grid minor;

% 只保留图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 7. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_pattern_based.png', 'png');

%% 8. 输出结果
disp('='*60);
disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_pattern_based.png']);
disp('='*60);