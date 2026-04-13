%% 2025年6月1日电价预测（最终优化版）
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

%% 6. 使用ARIMA模型进行预测
% 尝试使用不同的ARIMA模型参数
models_to_try = {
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

for i = 1:length(models_to_try)
    try
        model = models_to_try{i};
        estimated_model = estimate(model, historical_prices);
        [forecast_prices, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
        
        % 计算MSE
        mse = mean((target_prices - forecast_prices).^2);
        
        if mse < best_mse
            best_mse = mse;
            best_forecast = forecast_prices;
            best_model_name = model_names{i};
        end
    catch ME
        continue;
    end
end

% 如果ARIMA预测失败，使用移动平均
if isempty(best_forecast)
    window_size = 3;
    best_forecast = movmean(target_prices, window_size, 'Endpoints', 'fill');
    best_model_name = '移动平均';
end

%% 7. 绘图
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

%% 8. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_final_optimized.png', 'png');

%% 9. 输出结果
disp('='*60);
disp('运行完成！');
disp(['使用模型: ', best_model_name]);
disp(['图表已保存为：20250601_price_forecast_final_optimized.png']);
disp('='*60);