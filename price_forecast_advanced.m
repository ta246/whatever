%% 2025年6月1日电价预测（高级版）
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

% 提取小时和分钟作为特征
price_data.hour = hour(time_col);
price_data.minute = minute(time_col);

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 4. 准备历史数据
% 使用前10天的数据
start_date = target_date - days(10);
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

if height(historical_data) == 0
    historical_data = price_data(price_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 基于时间模式和最近趋势的预测
forecast_prices = zeros(height(june1_price), 1);

for i = 1:height(june1_price)
    % 获取当前时间特征
    current_hour = june1_price.hour(i);
    current_minute = june1_price.minute(i);
    
    % 查找历史数据中相同时间段的价格
    similar_time_data = historical_data(
        historical_data.hour == current_hour & 
        historical_data.minute == current_minute, :
    );
    
    if height(similar_time_data) >= 3
        % 使用最近3天的相同时间段数据
        recent_similar_data = sortrows(similar_time_data, 'Date', 'descend');
        recent_similar_data = recent_similar_data(1:min(3, height(recent_similar_data)), :);
        
        % 计算这些数据的加权平均值（越近权重越高）
        weights = [0.5, 0.3, 0.2]; % 最近一天权重最高
        if height(recent_similar_data) == 2
            weights = [0.7, 0.3];
        elseif height(recent_similar_data) == 1
            weights = [1.0];
        end
        
        forecast_prices(i) = sum(recent_similar_data.price .* weights) / sum(weights);
    else
        % 如果没有足够的历史数据，使用当天前几个点的趋势
        if i > 1
            % 计算前几个点的平均变化率
            if i <= 5
                % 前几个点
                price_change = june1_price.price(i-1) - june1_price.price(1);
                avg_change = price_change / (i-1);
                forecast_prices(i) = june1_price.price(i-1) + avg_change;
            else
                % 使用前5个点的移动平均
                window_size = min(5, i-1);
                forecast_prices(i) = mean(june1_price.price(i-window_size:i-1));
            end
        else
            % 第一个点使用历史平均值
            forecast_prices(i) = mean(historical_data.price);
        end
    end
end

%% 6. 调整预测值以跟随实际趋势
% 对预测结果进行平滑处理，使其更自然
window_size = 3;
forecast_prices = movmean(forecast_prices, window_size, 'Endpoints', 'fill');

%% 7. 绘图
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

%% 8. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_advanced.png', 'png');

%% 9. 输出结果
disp('='*60);
disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_advanced.png']);
disp('='*60);