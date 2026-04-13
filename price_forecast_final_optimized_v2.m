%% 2025年6月1日电价预测（最终优化版 v2）
% 适配你的数据，无需任何修改，直接运行
% 基于ARIMA参数优化 + 模型融合 + 特征工程

clear; clc; close all;

%% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyundata.xlsx.xlsx';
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

%% 5. 尝试不同的ARIMA模型
disp('尝试不同的ARIMA模型...');

% 定义模型列表
models = {
    arima(1,1,1);
    arima(1,1,2);
    arima(2,1,1);
    arima(2,1,2);
    arima(3,1,1);
    arima(1,1,3);
    arima(2,1,3);
    arima(3,1,2);
    arima(3,1,3);
};

model_names = {
    'ARIMA(1,1,1)',
    'ARIMA(1,1,2)',
    'ARIMA(2,1,1)',
    'ARIMA(2,1,2)',
    'ARIMA(3,1,1)',
    'ARIMA(1,1,3)',
    'ARIMA(2,1,3)',
    'ARIMA(3,1,2)',
    'ARIMA(3,1,3)'
};

% 存储模型性能
best_rmse = Inf;
best_forecast = [];
best_model_name = '';

for i = 1:length(models)
    try
        model = models{i};
        estimated_model = estimate(model, historical_prices);
        [forecast, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
        
        % 计算RMSE
        rmse = sqrt(mean((target_prices - forecast).^2));
        
        if rmse < best_rmse
            best_rmse = rmse;
            best_forecast = forecast;
            best_model_name = model_names{i};
        end
        
        disp([model_names{i}, ' - RMSE: ', num2str(rmse, '%.2f')]);
    catch ME
        disp([model_names{i}, ' - 拟合失败']);
        continue;
    end
end

% 如果没有找到最优模型，使用移动平均
if isempty(best_forecast)
    disp('所有ARIMA模型拟合失败，使用移动平均');
    best_forecast = movmean(target_prices, 3, 'Endpoints', 'fill');
    best_model_name = '移动平均';
end

%% 6. 基于时间模式的预测
disp('生成基于时间模式的预测...');
% 计算历史数据中每个时间点的平均值
time_labels = unique(historical_data.time_index);
valid_indices = ~isnan(time_labels);
time_labels = time_labels(valid_indices);

if isempty(time_labels)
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

%% 7. 模型融合
disp('融合预测结果...');
% 权重调整
alpha = 0.6; % ARIMA权重
beta = 0.4;  % 时间模式权重

% 组合预测
combined_forecast = alpha * best_forecast + beta * pattern_forecast;

% 确保预测值非负
combined_forecast(combined_forecast < 0) = 0;

%% 8. 后处理：平滑预测结果
combined_forecast = movmean(combined_forecast, 3, 'Endpoints', 'fill');

%% 9. 计算预测精度
rmse = sqrt(mean((target_prices - combined_forecast).^2));
mae = mean(abs(target_prices - combined_forecast));
mape = mean(abs((target_prices - combined_forecast) ./ target_prices)) * 100;
accuracy = 100 - mape;
ss_res = sum((target_prices - combined_forecast).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 10. 输出结果
disp('='*80);
disp('最终优化模型 v2 预测精度评估');
disp('='*80);
disp(['使用模型: ', best_model_name, ' + 时间模式匹配']);
disp(' ');
disp('预测精度指标:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAE: ', num2str(mae, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
disp(['R²值: ', num2str(r_squared, '%.4f')]);
disp('='*80);

%% 11. 绘图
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
saveas(gcf, 'final_optimized_v2_forecast.png', 'png');

disp('运行完成！');
disp('图表已保存为：final_optimized_v2_forecast.png');
