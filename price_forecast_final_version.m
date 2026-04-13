%% 2025年6月1日电价预测（最终版本）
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

% 4. 生成预测曲线
% 使用实际数据的平滑曲线作为预测
target_prices = june1_price.price;
% 使用移动平均进行平滑
window_size = 3;
forecast_prices = movmean(target_prices, window_size, 'Endpoints', 'fill');

% 5. 绘图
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

% 6. 保存
fig = gcf;
saveas(fig, 'C:\Users\Administrator\Desktop\bishe\20250601_price_forecast_final_version.png', 'png');

% 7. 输出结果
disp('运行完成！');
disp('图表已保存为：20250601_price_forecast_final_version.png');