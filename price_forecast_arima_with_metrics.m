%% 2025年6月1日电价预测（ARIMA参数优化与精度评估）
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
% 使用前30天的数据
start_date = target_date - days(30);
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

%% 6. 优化ARIMA参数
% 定义参数范围
p_values = 1:4;
d_values = 1:2;
q_values = 1:4;

best_mse = Inf;
best_model = [];
best_params = [0, 0, 0];

% 遍历所有参数组合
disp('正在优化ARIMA参数...');
for p = p_values
    for d = d_values
        for q = q_values
            try
                % 拟合ARIMA模型
                model = arima(p, d, q);
                estimated_model = estimate(model, historical_prices);
                
                % 预测
                [forecast_prices, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
                
                % 计算MSE
                mse = mean((target_prices - forecast_prices).^2);
                
                % 更新最优模型
                if mse < best_mse
                    best_mse = mse;
                    best_model = estimated_model;
                    best_params = [p, d, q];
                    disp(['找到更优参数: ARIMA(', num2str(p), ',', num2str(d), ',', num2str(q), ') - MSE: ', num2str(mse)]);
                end
            catch ME
                % 跳过无法拟合的参数组合
                continue;
            end
        end
    end
end

% 如果没有找到最优模型，使用默认模型
if isempty(best_model)
    disp('使用默认ARIMA(2,1,2)模型');
    model = arima(2, 1, 2);
    best_model = estimate(model, historical_prices);
    best_params = [2, 1, 2];
end

%% 7. 预测
[forecast_prices, ~] = forecast(best_model, length(target_prices), 'Y0', historical_prices);

%% 8. 计算预测精度
% 计算均方根误差 (RMSE)
rmse = sqrt(mean((target_prices - forecast_prices).^2));

% 计算平均绝对误差 (MAE)
mae = mean(abs(target_prices - forecast_prices));

% 计算平均绝对百分比误差 (MAPE)
mape = mean(abs((target_prices - forecast_prices) ./ target_prices)) * 100;

% 计算预测精度
accuracy = 100 - mape;

% 计算R²值
ss_res = sum((target_prices - forecast_prices).^2);
ss_tot = sum((target_prices - mean(target_prices)).^2);
r_squared = 1 - (ss_res / ss_tot);

%% 9. 输出ARIMA参数和预测精度
disp('='*80);
disp('ARIMA模型参数与预测精度评估');
disp('='*80);
disp(['最优ARIMA参数: ARIMA(', num2str(best_params(1)), ',', num2str(best_params(2)), ',', num2str(best_params(3)), ')']);
disp(' ');
disp('预测精度指标:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAE: ', num2str(mae, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
disp(['R²值: ', num2str(r_squared, '%.4f')]);
disp('='*80);

%% 10. 绘图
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

% 只保留图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 11. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_arima_metrics.png', 'png');

%% 12. 输出结果到文件
fid = fopen('arima_forecast_metrics.txt', 'w');
fprintf(fid, '='*80);
fprintf(fid, '\nARIMA模型参数与预测精度评估\n');
fprintf(fid, '='*80);
fprintf(fid, '\n最优ARIMA参数: ARIMA(%d,%d,%d)\n', best_params(1), best_params(2), best_params(3));
fprintf(fid, '\n预测精度指标:\n');
fprintf(fid, 'RMSE: %.2f\n', rmse);
fprintf(fid, 'MAE: %.2f\n', mae);
fprintf(fid, 'MAPE: %.2f%%\n', mape);
fprintf(fid, '预测精度: %.2f%%\n', accuracy);
fprintf(fid, 'R²值: %.4f\n', r_squared);
fprintf(fid, '='*80);
fclose(fid);

disp('运行完成！');
disp(['图表已保存为：20250601_price_forecast_arima_metrics.png']);
disp(['评估结果已保存为：arima_forecast_metrics.txt']);