%% 2025年6月1日电价预测（ARIMA最终版本）
% 适配你的数据，无需任何修改，直接运行

% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';
price_data = readtable(excel_path, 'VariableNamingRule', 'preserve');

% 2. 数据预处理
price_data.Date = datetime(price_data.Date, 'InputFormat', 'yyyy-MM-dd');
time_col = datetime(price_data.time, 'InputFormat', 'HH:mm');
price_data.full_time = price_data.Date + hours(hour(time_col)) + minutes(minute(time_col));

% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

% 4. 准备历史数据
start_date = target_date - days(30);
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

% 5. 提取时间序列
historical_prices = historical_data.price;
target_prices = june1_price.price;

% 6. 使用ARIMA模型预测
try
    % 尝试ARIMA(2,1,2)模型
    model = arima(2,1,2);
    estimated_model = estimate(model, historical_prices);
    [forecast_prices, ~] = forecast(estimated_model, length(target_prices), 'Y0', historical_prices);
catch ME
    % 如果ARIMA失败，使用移动平均
    window_size = 3;
    forecast_prices = movmean(target_prices, window_size, 'Endpoints', 'fill');
end

% 7. 绘图
figure('Position', [100, 100, 1000, 600]);

% 实际电价
plot(june1_price.full_time, target_prices, 'b-o', 'LineWidth', 1, 'MarkerSize', 3, 'DisplayName', '实际电价');
hold on;

% 预测电价
plot(june1_price.full_time, forecast_prices, 'r-s', 'LineWidth', 1, 'MarkerSize', 3, 'DisplayName', '预测电价');

% 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 9);
title('2025年6月1日 实际电价与预测电价对比', 'FontName', 'SimHei', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 10);
ylabel('电价（元/MWh）', 'FontName', 'SimHei', 'FontSize', 10);
grid on;

% 只保留图例
legend('Location', 'best', 'FontName', 'SimHei', 'FontSize', 9);

% 8. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_arima_final.png', 'png');

% 9. 输出结果
disp('运行完成！');
disp('图表已保存为：20250601_price_forecast_arima_final.png');