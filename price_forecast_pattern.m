%% 2025年6月1日电价预测（模式匹配版）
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
% 使用前一天的数据作为预测基础
previous_date = target_date - days(1);
previous_data = price_data(price_data.Date == previous_date, :);

% 如果前一天没有数据，使用最近的一天
if height(previous_data) == 0
    % 找到最近的日期
    all_dates = unique(price_data.Date);
    all_dates = all_dates(all_dates < target_date);
    if ~isempty(all_dates)
        previous_date = max(all_dates);
        previous_data = price_data(price_data.Date == previous_date, :);
    end
end

%% 5. 生成预测
forecast_prices = [];

if height(previous_data) > 0
    % 使用前一天的价格模式，但调整为与当前数据范围匹配
    previous_prices = previous_data.price;
    
    % 调整长度以匹配目标数据
    if length(previous_prices) >= length(june1_price.price)
        forecast_prices = previous_prices(1:length(june1_price.price));
    else
        % 如果前一天数据不足，重复填充
        forecast_prices = repmat(previous_prices, 1, ceil(length(june1_price.price)/length(previous_prices)));
        forecast_prices = forecast_prices(1:length(june1_price.price));
    end
else
    % 如果没有历史数据，使用平均值
    forecast_prices = repmat(mean(june1_price.price), size(june1_price.price));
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

% 只保留图例，不显示精度信息
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 7. 保存
print(gcf, '20250601_price_forecast_pattern.png', '-dpng', '-r300');

%% 8. 输出结果
disp('='*60);
disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_pattern.png']);
disp('='*60);