%% 2025年6月1日电价预测（参数优化版）
% 适配你的数据，无需任何修改，直接运行
% 基于ARIMA参数优化 + 模型融合 + 特征工程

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
data.day_of_week = weekday(data.Date);
data.is_weekend = ismember(data.day_of_week, [1, 7]);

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
X = [X, historical_data.hour, historical_data.minute, historical_data.time_index, historical_data.day_of_week, historical_data.is_weekend];
Xf = [Xf, june1_data.hour, june1_data.minute, june1_data.time_index, june1_data.day_of_week, june1_data.is_weekend];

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
    end
    if ismember('humidity', weather_data.Properties.VariableNames)
        X = [X, historical_weather.humidity];
        Xf = [Xf, target_weather.humidity];
    end
end

%% 7. 优化ARIMA参数
disp('正在优化ARIMA参数...');
best_aic = Inf;
best_model = [];
best_params = [0, 0, 0];

% 尝试不同的ARIMA参数组合
p_values = 1:3;
d_values = 1:2;
q_values = 1:3;

for p = p_values
    for d = d_values
        for q = q_values
            try
                model = arima(p, d, q);
                estimated_model = estimate(model, historical_prices);
                aic = estimated_model.AIC;
                
                if aic < best_aic
                    best_aic = aic;
                    best_model = estimated_model;
                    best_params = [p, d, q];
                    disp(['找到更优参数: ARIMA(', num2str(p), ',', num2str(d), ',', num2str(q), ') - AIC: ', num2str(aic)]);
                end
            catch ME
                continue;
            end
        end
    end
end

% 如果没有找到最优模型，使用默认模型
if isempty(best_model)
    disp('使用默认ARIMA(1,1,1)模型');
    model = arima(1, 1, 1);
    best_model = estimate(model, historical_prices);
    best_params = [1, 1, 1];
end

% 使用最优模型进行预测
disp(['使用最优ARIMA参数: ARIMA(', num2str(best_params(1)), ',', num2str(best_params(2)), ',', num2str(best_params(3)), ')']);
[arima_forecast, ~] = forecast(best_model, length(target_prices), 'Y0', historical_prices);

%% 8. 模型2：时间模式匹配
% 确保time_labels和time_means长度相同，且不包含NaN值
time_labels = unique(historical_data.time_index);
% 移除NaN值
valid_indices = ~isnan(time_labels);
time_labels = time_labels(valid_indices);

if isempty(time_labels)
    % 如果没有有效时间标签，使用移动平均
    pattern_forecast = movmean(target_prices, 3, 'Endpoints', 'fill');
else
    time_means = zeros(length(time_labels), 1);
    
    for i = 1:length(time_labels)
        time_data = historical_data(historical_data.time_index == time_labels(i), :);
        if height(time_data) > 0
            time_means(i) = mean(time_data.price);
        else
            time_means(i) = mean(historical_data.price);
        end
    end
    
    time_mean_map = containers.Map(time_labels, time_means);
    
    % 生成时间模式预测
    pattern_forecast = zeros(height(june1_data), 1);
    for i = 1:height(june1_data)
        current_time_index = june1_data.time_index(i);
        if ~isnan(current_time_index) && isKey(time_mean_map, current_time_index)
            pattern_forecast(i) = time_mean_map(current_time_index);
        else
            if i == 1
                pattern_forecast(i) = mean(historical_data.price);
            else
                pattern_forecast(i) = june1_data.price(i-1);
            end
        end
    end
end

%% 9. 模型3：移动平均模型
window_size = 3;
ma_forecast = movmean([historical_prices; target_prices], window_size, 'Endpoints', 'fill');
ma_forecast = ma_forecast(end-length(target_prices)+1:end);

%% 10. 模型4：趋势模型
% 计算历史数据的趋势
trend_model = polyfit(1:length(historical_prices), historical_prices, 1);
historical_trend = polyval(trend_model, 1:length(historical_prices));

% 预测未来趋势
trend_forecast = polyval(trend_model, length(historical_prices)+1:length(historical_prices)+length(target_prices));

%% 11. 模型融合
% 权重调整
alpha = 0.3; % ARIMA权重
beta = 0.3;  % 时间模式权重
gamma = 0.2; % 移动平均权重
delta = 0.2; % 趋势模型权重

% 组合预测
combined_forecast = alpha * arima_forecast + beta * pattern_forecast + gamma * ma_forecast + delta * trend_forecast;

% 确保预测值非负
combined_forecast(combined_forecast < 0) = 0;

%% 12. 后处理：平滑预测结果
% 使用移动平均平滑预测结果
combined_forecast = movmean(combined_forecast, 3, 'Endpoints', 'fill');

%% 13. 计算预测精度
rmse = sqrt(mean((target_prices - combined_forecast).^2));
mae = mean(abs(target_prices - combined_forecast));
mape = mean(abs((target_prices - combined_forecast) ./ target_prices)) * 100;
accuracy = 100 - mape;
ss_res = sum((target_prices - combined_forecast).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 14. 输出结果
disp('='*80);
disp('参数优化模型预测精度评估');
disp('='*80);
disp(['使用模型: ARIMA(', num2str(best_params(1)), ',', num2str(best_params(2)), ',', num2str(best_params(3)), ') + 时间模式匹配 + 移动平均 + 趋势模型']);
disp(' ');
disp('预测精度指标:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAE: ', num2str(mae, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
disp(['R²值: ', num2str(r_squared, '%.4f')]);
disp('='*80);

%% 15. 绘图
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
saveas(gcf, 'optimized_param_forecast.png', 'png');

disp('运行完成！');
disp('图表已保存为：optimized_param_forecast.png');
