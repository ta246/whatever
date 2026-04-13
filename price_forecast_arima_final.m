%% 2025年6月1日电价预测（ARIMA模型）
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
% 1. 先把time列转成时间
time_col = datetime(price_data.time, 'InputFormat', 'HH:mm');
% 2. 直接把时间加到Date上
price_data.full_time = price_data.Date ...
    + hours(hour(time_col)) ...  % 加小时
    + minutes(minute(time_col)); % 加分钟

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 4. 准备历史数据（前30天或更多）
% 计算开始日期（前30天）
start_date = target_date - days(30);
% 筛选历史数据
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

if height(historical_data) == 0
    % 如果前30天数据不足，使用所有可用的历史数据
    historical_data = price_data(price_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 提取电价时间序列
historical_prices = historical_data.price;
target_prices = june1_price.price;

%% 6. ARIMA模型参数选择和训练
% 自动选择最优ARIMA参数
% 使用最小信息准则（AIC）来选择最优参数
best_aic = Inf;
best_order = [0 0 0];

% 尝试不同的参数组合
for p = 0:3
    for d = 0:2
        for q = 0:3
            try
                % 拟合ARIMA模型
                model = arima(p, d, q);
                estimated_model = estimate(model, historical_prices);
                
                % 计算AIC
                aic = aicbic(estimated_model);
                
                % 更新最优参数
                if aic < best_aic
                    best_aic = aic;
                    best_order = [p d q];
                end
            catch ME
                % 跳过无法拟合的参数组合
                continue;
            end
        end
    end
end

% 拟合最优ARIMA模型
disp(['最优ARIMA参数: ', num2str(best_order)]);
disp(['最小AIC值: ', num2str(best_aic)]);

try
    model = arima(best_order(1), best_order(2), best_order(3));
    estimated_model = estimate(model, historical_prices);
catch ME
    % 如果最优参数拟合失败，使用默认参数
    disp('使用默认ARIMA(1,1,1)模型');
    model = arima(1, 1, 1);
    estimated_model = estimate(model, historical_prices);
end

%% 7. 预测2025年6月1日电价
% 预测与目标日期相同长度的数据点
forecast_days = 1;
forecast_points = height(june1_price);

% 进行预测
[forecast_prices, forecast_mse] = forecast(estimated_model, forecast_points, 'Y0', historical_prices);

%% 8. 计算预测精度
% 计算均方根误差 (RMSE)
rmse = sqrt(mean((target_prices - forecast_prices).^2));

% 计算平均绝对百分比误差 (MAPE)
mape = mean(abs((target_prices - forecast_prices) ./ target_prices)) * 100;

% 计算预测精度
accuracy = 100 - mape;

disp('预测精度评估:');
disp(['RMSE: ', num2str(rmse, '%.2f')]);
disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);

%% 9. 绘图
figure('Position', [200, 200, 1200, 600]);

% 绘制实际电价曲线
plot(june1_price.full_time, target_prices, ...
     'Color', [0.15, 0.55, 0.85], ...
     'LineWidth', 1.2, ...
     'Marker', 'o', ...
     'MarkerSize', 4, ...
     'MarkerFaceColor', [0.15, 0.55, 0.85], ...
     'DisplayName', '实际电价');

hold on;

% 绘制预测电价曲线
plot(june1_price.full_time, forecast_prices, ...
     'Color', [0.9, 0.25, 0.25], ...
     'LineWidth', 1.2, ...
     'Marker', 's', ...
     'MarkerSize', 4, ...
     'MarkerFaceColor', [0.9, 0.25, 0.25], ...
     'DisplayName', '预测电价');

%% 10. 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与预测电价对比', ...
      'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);

grid on; grid minor; alpha(0.3);

% 图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 11. 保存
save_path = fullfile(pwd, '20250601_price_forecast.png');
print(gcf, save_path, '-dpng', '-r300');

%% 12. 输出结果
disp('='*60);
disp('运行完成！结果汇总：');
disp(['图表保存路径：', save_path]);
disp(['数据统计：']);
disp(['  实际数据点：', num2str(height(june1_price)), ' 个（15分钟/点）']);
disp(['  最高实际电价：', num2str(max(target_prices), '%.2f'), ' 元/MWh']);
disp(['  最低实际电价：', num2str(min(target_prices), '%.2f'), ' 元/MWh']);
disp(['  平均实际电价：', num2str(mean(target_prices), '%.2f'), ' 元/MWh']);
disp(['预测评估：']);
disp(['  最优ARIMA参数：', num2str(best_order)]);
disp(['  RMSE：', num2str(rmse, '%.2f')]);
disp(['  MAPE：', num2str(mape, '%.2f'), '%']);
disp(['  预测精度：', num2str(accuracy, '%.2f'), '%']);
disp('='*60);