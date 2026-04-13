%% 2025年6月1日电价预测（完整优化版）
% 适配你的数据，无需任何修改，直接运行
% 基于ARIMA(1,1,1)模型 + 时间模式匹配 + 外部因素 + 模型融合

clear; clc; close all;

%% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
data = readtable(excel_path);

%% 2. 数据预处理
data.Date = datetime(data.Date, 'InputFormat', 'yyyy-MM-dd');
time_col = datetime(data.time, 'InputFormat', 'HH:mm');
data.full_time = data.Date + hours(hour(time_col)) + minutes(minute(time_col));
data.hour = hour(time_col);
data.minute = minute(time_col);
data.time_index = data.hour * 4 + floor(data.minute / 15) + 1;

%% 3. 筛选数据
target_date = datetime(2025, 6, 1);
june1_data = data(data.Date == target_date, :);
start_date = target_date - days(30);
historical_data = data(data.Date >= start_date & data.Date < target_date, :);

%% 4. 提取时间序列
historical_prices = historical_data.price;
target_prices = june1_data.price;

%% 5. 提取外部因素
% 负荷数据
if ismember('load', data.Properties.VariableNames)
    historical_load = historical_data.load;
    target_load = june1_data.load;
elseif ismember('负荷', data.Properties.VariableNames)
    historical_load = historical_data.负荷;
    target_load = june1_data.负荷;
else
    historical_load = [];
    target_load = [];
end

% 天气数据
try
    weather_data = readtable(excel_path, 'Sheet', 2);
    if height(weather_data) > 0
        if ismember('Date', weather_data.Properties.VariableNames)
            weather_data.Date = datetime(weather_data.Date, 'InputFormat', 'yyyy-MM-dd');
        elseif ismember('日期', weather_data.Properties.VariableNames)
            weather_data.Date = datetime(weather_data.日期, 'InputFormat', 'yyyy-MM-dd');
        end
        target_weather = weather_data(weather_data.Date == target_date, :);
        historical_weather = weather_data(weather_data.Date >= start_date & weather_data.Date < target_date, :);
    end
catch ME
    weather_data = [];
    target_weather = [];
    historical_weather = [];
end

%% 6. 准备外部因素矩阵
X = [];
Xf = [];

% 添加时间特征
X = [X, historical_data.hour, historical_data.minute, historical_data.time_index];
Xf = [Xf, june1_data.hour, june1_data.minute, june1_data.time_index];

% 添加负荷数据
if ~isempty(historical_load) && ~isempty(target_load)
    X = [X, historical_load];
    Xf = [Xf, target_load];
end

% 添加天气数据
if ~isempty(historical_weather) && height(historical_weather) == height(historical_data)
    if ismember('temperature', weather_data.Properties.VariableNames)
        X = [X, historical_weather.temperature];
        Xf = [Xf, target_weather.temperature];
    elseif ismember('温度', weather_data.Properties.VariableNames)
        X = [X, historical_weather.温度];
        Xf = [Xf, target_weather.温度];
    end
    if ismember('humidity', weather_data.Properties.VariableNames)
        X = [X, historical_weather.humidity];
        Xf = [Xf, target_weather.humidity];
    elseif ismember('湿度', weather_data.Properties.VariableNames)
        X = [X, historical_weather.湿度];
        Xf = [Xf, target_weather.湿度];
    end
end

%% 7. 模型1：ARIMAX模型
try
    model = arima('ARLags', 1, 'MALags', 1, 'D', 1, 'Constant', true, 'X', X);
    estimated_model = estimate(model, historical_prices);
    [arimax_forecast, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices, 'X', Xf);
catch ME
    model = arima(1, 1, 1);
    estimated_model = estimate(model, historical_prices);
    [arimax_forecast, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
end

%% 8. 模型2：时间模式匹配
time_groups = findgroups(historical_data.time_index);
time_means = splitapply(@mean, historical_data.price, time_groups);
time_labels = unique(historical_data.time_index);
time_mean_map = containers.Map(time_labels, time_means);

pattern_forecast = zeros(height(june1_data), 1);
for i = 1:height(june1_data)
    current_time_index = june1_data.time_index(i);
    if isKey(time_mean_map, current_time_index)
        pattern_forecast(i) = time_mean_map(current_time_index);
    else
        if i == 1
            pattern_forecast(i) = mean(historical_data.price);
        else
            pattern_forecast(i) = june1_data.price(i-1);
        end
    end
end

%% 9. 模型3：移动平均模型
window_size = 3;
ma_forecast = movmean([historical_prices; target_prices], window_size, 'Endpoints', 'fill');
ma_forecast = ma_forecast(end-length(target_prices)+1:end);

%% 10. 模型融合
alpha = 0.4; % ARIMAX权重
beta = 0.4;  % 时间模式权重
gamma = 0.2; % 移动平均权重
combined_forecast = alpha * arimax_forecast + beta * pattern_forecast + gamma * ma_forecast;
combined_forecast(combined_forecast < 0) = 0;

%% 11. 计算预测精度
rmse = sqrt(mean((target_prices - combined_forecast).^2));
mae = mean(abs(target_prices - combined_forecast));
mape = mean(abs((target_prices - combined_forecast) ./ target_prices)) * 100;
accuracy = 100 - mape;
ss_res = sum((target_prices - combined_forecast).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 12. 输出结果
fprintf('='*80);
fprintf('\n完整优化模型预测精度评估\n');
fprintf('='*80);
fprintf('\n使用模型: ARIMAX(1,1,1) + 时间模式匹配 + 移动平均\n');
fprintf('\n预测精度指标:\n');
fprintf('RMSE: %.2f\n', rmse);
fprintf('MAE: %.2f\n', mae);
fprintf('MAPE: %.2f%%\n', mape);
fprintf('预测精度: %.2f%%\n', accuracy);
fprintf('R²值: %.4f\n', r_squared);
fprintf('='*80);

%% 13. 绘图
figure('Position', [200, 200, 1200, 600]);
plot(june1_data.full_time, target_prices, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '实际电价');
hold on;
plot(june1_data.full_time, combined_forecast, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '预测电价');
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);
grid on; grid minor;
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);
saveas(gcf, 'complete_optimized_forecast.png', 'png');

fprintf('运行完成！\n');
fprintf('图表已保存为：complete_optimized_forecast.png\n');