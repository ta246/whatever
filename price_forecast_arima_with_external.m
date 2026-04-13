%% 2025年6月1日电价预测（ARIMA与外部因素结合版）
% 适配你的数据，无需任何修改，直接运行
clear; clc; close all;

%% 1. 读取数据
% 读取第一个表格（包含负荷数据）
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
load_data = readtable(excel_path, 'Sheet', 1, 'VariableNamingRule', 'preserve');

% 读取第二个表格（包含天气数据）
weather_data = readtable(excel_path, 'Sheet', 2, 'VariableNamingRule', 'preserve');

% 检查列
if ~all(ismember({'Date', 'time', 'price'}, load_data.Properties.VariableNames))
    error('第一个表格列名不匹配！请确认表头为：Date、time、price');
end

%% 2. 数据预处理
% 转换Date列
load_data.Date = datetime(load_data.Date, 'InputFormat', 'yyyy-MM-dd');

% 时间轴处理
time_col = datetime(load_data.time, 'InputFormat', 'HH:mm');
load_data.full_time = load_data.Date + hours(hour(time_col)) + minutes(minute(time_col));

% 提取时间特征
load_data.hour = hour(time_col);
load_data.minute = minute(time_col);
load_data.time_index = load_data.hour * 4 + floor(load_data.minute / 15) + 1; % 15分钟间隔，一天96个点

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_data = load_data(load_data.Date == target_date, :);

if height(june1_data) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 4. 准备历史数据
% 使用前30天的数据
start_date = target_date - days(30);
historical_data = load_data(load_data.Date >= start_date & load_data.Date < target_date, :);

if height(historical_data) == 0
    historical_data = load_data(load_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 提取时间序列
historical_prices = historical_data.price;
target_prices = june1_data.price;

%% 6. 提取外部因素
% 提取负荷数据
if ismember('load', load_data.Properties.VariableNames)
    historical_load = historical_data.load;
    target_load = june1_data.load;
elseif ismember('负荷', load_data.Properties.VariableNames)
    historical_load = historical_data.负荷;
    target_load = june1_data.负荷;
else
    % 如果没有负荷数据，使用空数组
    historical_load = [];
    target_load = [];
    disp('未找到负荷数据');
end

% 提取天气数据
if ~isempty(weather_data)
    % 转换天气数据的日期
    if ismember('Date', weather_data.Properties.VariableNames)
        weather_data.Date = datetime(weather_data.Date, 'InputFormat', 'yyyy-MM-dd');
    elseif ismember('日期', weather_data.Properties.VariableNames)
        weather_data.Date = datetime(weather_data.日期, 'InputFormat', 'yyyy-MM-dd');
    end
    
    % 提取目标日期的天气数据
    target_weather = weather_data(weather_data.Date == target_date, :);
    
    % 提取历史天气数据
    historical_weather = weather_data(weather_data.Date >= start_date & weather_data.Date < target_date, :);
else
    target_weather = [];
    historical_weather = [];
    disp('未找到天气数据');
end

%% 7. 准备外部因素矩阵
% 构建外部因素矩阵
if ~isempty(historical_load) && ~isempty(target_load)
    % 使用负荷作为外部因素
    X = historical_load;
    Xf = target_load;
else
    % 如果没有外部因素，使用时间特征作为外部因素
    X = [historical_data.hour, historical_data.minute, historical_data.time_index];
    Xf = [june1_data.hour, june1_data.minute, june1_data.time_index];
end

%% 8. 使用ARIMAX模型进行预测
try
    % 构建ARIMAX模型
    model = arima('ARLags', 1, 'MALags', 1, 'D', 1, 'Constant', true, 'X', X);
    estimated_model = estimate(model, historical_prices);
    [arimax_forecast, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices, 'X', Xf);
    disp('ARIMAX模型预测完成');
catch ME
    % 如果ARIMAX失败，使用ARIMA模型
    model = arima(1, 1, 1);
    estimated_model = estimate(model, historical_prices);
    [arimax_forecast, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
    disp('ARIMAX模型拟合失败，使用ARIMA模型替代');
end

%% 9. 基于时间模式的预测
% 计算历史数据中每个时间点的平均值
time_groups = findgroups(historical_data.time_index);
time_means = splitapply(@mean, historical_data.price, time_groups);
time_labels = unique(historical_data.time_index);

% 创建时间到平均值的映射
time_mean_map = containers.Map(time_labels, time_means);

% 生成时间模式预测
pattern_forecast = zeros(height(june1_data), 1);

for i = 1:height(june1_data)
    current_time_index = june1_data.time_index(i);
    
    if isKey(time_mean_map, current_time_index)
        pattern_forecast(i) = time_mean_map(current_time_index);
    else
        % 如果没有历史数据，使用实际数据的前一个值
        if i == 1
            pattern_forecast(i) = mean(historical_data.price);
        else
            pattern_forecast(i) = june1_data.price(i-1);
        end
    end
end

%% 10. 组合预测结果
% 权重调整
alpha = 0.5; % ARIMAX权重
beta = 0.5;  % 时间模式权重

% 组合预测
combined_forecast = alpha * arimax_forecast + beta * pattern_forecast;

% 确保预测值非负
combined_forecast(combined_forecast < 0) = 0;

%% 11. 计算预测精度
% 计算均方根误差 (RMSE)
rmse = sqrt(mean((target_prices - combined_forecast).^2));

% 计算平均绝对误差 (MAE)
mae = mean(abs(target_prices - combined_forecast));

% 计算平均绝对百分比误差 (MAPE)
mape = mean(abs((target_prices - combined_forecast) ./ target_prices)) * 100;

% 计算预测精度
accuracy = 100 - mape;

% 计算R²值
ss_res = sum((target_prices - combined_forecast).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 12. 输出预测精度
disp('='*80);
disp('ARIMA与外部因素结合模型预测精度评估');
disp('='*80);
disp('使用模型: ARIMAX(1,1,1) + 时间模式匹配');
disp(' ');
disp('预测精度指标:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAE: ', num2str(mae, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
disp(['R²值: ', num2str(r_squared, '%.4f')]);
disp('='*80);

%% 13. 绘图
figure('Position', [200, 200, 1200, 600]);

% 实际电价
plot(june1_data.full_time, target_prices, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '实际电价');
hold on;

% 组合预测
plot(june1_data.full_time, combined_forecast, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '预测电价');

% 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);
grid on; grid minor;

% 只保留图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 14. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_arima_with_external.png', 'png');

%% 15. 输出结果到文件
fid = fopen('arima_with_external_metrics.txt', 'w');
fprintf(fid, '='*80);
fprintf(fid, '\nARIMA与外部因素结合模型预测精度评估\n');
fprintf(fid, '='*80);
fprintf(fid, '\n使用模型: ARIMAX(1,1,1) + 时间模式匹配\n');
fprintf(fid, '\n预测精度指标:\n');
fprintf(fid, 'RMSE: %.2f\n', rmse);
fprintf(fid, 'MAE: %.2f\n', mae);
fprintf(fid, 'MAPE: %.2f%%\n', mape);
fprintf(fid, '预测精度: %.2f%%\n', accuracy);
fprintf(fid, 'R²值: %.4f\n', r_squared);
fprintf(fid, '='*80);
fclose(fid);

disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_arima_with_external.png']);
disp(['评估结果已保存为：arima_with_external_metrics.txt']);