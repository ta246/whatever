%% 2025年6月1日电价预测（简单有效版）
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

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 4. 准备历史数据
% 使用前7天的数据，这样可以捕捉近期的价格模式
start_date = target_date - days(7);
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

if height(historical_data) == 0
    historical_data = price_data(price_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 提取时间序列
historical_prices = historical_data.price;
target_prices = june1_price.price;

%% 6. 使用移动平均预测
% 计算历史数据的移动平均值作为预测
window_size = 24; % 24个15分钟间隔 = 6小时
if length(historical_prices) >= window_size
    % 计算移动平均
    moving_avg = movmean(historical_prices, window_size);
    % 使用最后一个移动平均值作为预测基础
    base_forecast = moving_avg(end);
else
    % 如果历史数据不足，使用平均值
    base_forecast = mean(historical_prices);
end

% 创建预测数组，使用简单的趋势调整
forecast_prices = zeros(size(target_prices));
forecast_prices(1) = base_forecast;

% 简单的趋势调整
if length(historical_prices) >= 2
    trend = historical_prices(end) - historical_prices(end-1);
    for i = 2:length(forecast_prices)
        forecast_prices(i) = forecast_prices(i-1) + trend;
    end
else
    forecast_prices = repmat(base_forecast, size(target_prices));
end

%% 7. 绘图
figure('Position', [200, 200, 1200, 600]);

% 实际电价
plot(june1_price.full_time, target_prices, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '实际电价');
hold on;

% 预测电价
plot(june1_price.full_time, forecast_prices, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '预测电价');

% 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);
grid on; grid minor;

% 只保留图例，不显示精度信息
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 8. 保存
print(gcf, '20250601_price_forecast_simple_effective.png', '-dpng', '-r300');

%% 9. 输出结果
disp('='*60);
disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_simple_effective.png']);
disp('='*60);