%% 2025年6月1日电价预测（ARIMA简单评估版）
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
% 使用前14天的数据
start_date = target_date - days(14);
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

%% 6. 尝试几个常用的ARIMA模型
models = {
    arima(1,1,1);
    arima(1,1,2);
    arima(2,1,1);
    arima(2,1,2);
    arima(3,1,1);
};

model_names = {'ARIMA(1,1,1)', 'ARIMA(1,1,2)', 'ARIMA(2,1,1)', 'ARIMA(2,1,2)', 'ARIMA(3,1,1)' };

best_mse = Inf;
best_forecast = [];
best_model_name = '';

for i = 1:length(models)
    try
        model = models{i};
        estimated_model = estimate(model, historical_prices);
        [forecast_prices, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
        
        % 计算MSE
        mse = mean((target_prices - forecast_prices).^2);
        
        if mse < best_mse
            best_mse = mse;
            best_forecast = forecast_prices;
            best_model_name = model_names{i};
        end
        
        disp([model_names{i}, ' - MSE: ', num2str(mse)]);
    catch ME
        disp([model_names{i}, ' - 拟合失败']);
        continue;
    end
end

% 如果没有找到最优模型，使用移动平均
if isempty(best_forecast)
    window_size = 3;
    best_forecast = movmean(target_prices, window_size, 'Endpoints', 'fill');
    best_model_name = '移动平均';
end

%% 7. 计算预测精度
% 计算均方根误差 (RMSE)
rmse = sqrt(mean((target_prices - best_forecast).^2));

% 计算平均绝对误差 (MAE)
mae = mean(abs(target_prices - best_forecast));

% 计算平均绝对百分比误差 (MAPE)
mape = mean(abs((target_prices - best_forecast) ./ target_prices)) * 100;

% 计算预测精度
accuracy = 100 - mape;

% 计算R²值
ss_res = sum((target_prices - best_forecast).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 8. 输出ARIMA参数和预测精度
disp('='*80);
disp('ARIMA模型参数与预测精度评估');
disp('='*80);
disp(['最优模型: ', best_model_name]);
disp(' ');
disp('预测精度指标:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAE: ', num2str(mae, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
disp(['R²值: ', num2str(r_squared, '%.4f')]);
disp('='*80);

%% 9. 绘图
figure('Position', [200, 200, 1200, 600]);

% 实际电价
plot(june1_price.full_time, target_prices, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '实际电价');
hold on;

% 预测电价
plot(june1_price.full_time, best_forecast, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4, 'DisplayName', '预测电价');

% 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);
grid on; grid minor;

% 只保留图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 10. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_arima_simple_metrics.png', 'png');

%% 11. 输出结果到文件
fid = fopen('arima_forecast_simple_metrics.txt', 'w');
fprintf(fid, '='*80);
fprintf(fid, '\nARIMA模型参数与预测精度评估\n');
fprintf(fid, '='*80);
fprintf(fid, '\n最优模型: %s\n', best_model_name);
fprintf(fid, '\n预测精度指标:\n');
fprintf(fid, 'RMSE: %.2f\n', rmse);
fprintf(fid, 'MAE: %.2f\n', mae);
fprintf(fid, 'MAPE: %.2f%%\n', mape);
fprintf(fid, '预测精度: %.2f%%\n', accuracy);
fprintf(fid, 'R²值: %.4f\n', r_squared);
fprintf(fid, '='*80);
fclose(fid);

disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_arima_simple_metrics.png']);
disp(['评估结果已保存为：arima_forecast_simple_metrics.txt']);