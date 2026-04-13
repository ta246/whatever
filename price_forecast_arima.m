%% 2025年6月1日Price绘图与ARIMA预测（终极版）
% 适配你的数据，无需任何修改，直接运行
clear; clc; close all;

%% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx';

% 检查文件
if exist(excel_path, 'file') ~= 2
    error(['找不到文件！请确认：1.路径正确；2.关闭Excel中打开的该文件。路径：', excel_path]);
end

% 读取表格
price_data = readtable(excel_path, 'VariableNamingRule', 'preserve');

% 检查列
if ~all(ismember({'Date', '时间', '实时全网统一出清电价'}, price_data.Properties.VariableNames))
    error('列名不匹配！请确认表头包含：Date、时间、实时全网统一出清电价');
end

%% 2. 筛选2025年6月1日数据
% 转换Date列
price_data.Date = datetime(price_data.Date, 'InputFormat', 'yyyy-MM-dd');
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 3. 时间轴处理
% 1. 先把时间列转成时间
time_col = datetime(june1_price.时间, 'InputFormat', 'HH:mm');
% 2. 直接把时间加到Date上！不用拼接字符串，完全避免格式问题
june1_price.full_time = june1_price.Date ...
    + hours(hour(time_col)) ...  % 加小时
    + minutes(minute(time_col)); % 加分钟

%% 4. 准备ARIMA模型数据
% 提取价格数据
price_series = june1_price.实时全网统一出清电价;
time_series = june1_price.full_time;

%% 5. ARIMA模型参数选择与拟合
% 自动选择最优ARIMA模型参数
disp('正在自动选择最优ARIMA模型参数...');
model = autoarima(price_series, 'Seasonality', false);
disp('自动识别的ARIMA模型:');
disp(model);

% 提取模型参数
p = model.P; % AR阶数
d = model.D; % 差分阶数
q = model.Q; % MA阶数

disp(['\n最优ARIMA参数: p=', num2str(p), ', d=', num2str(d), ', q=', num2str(q)]);

% 拟合ARIMA模型
fit_model = estimate(model, price_series);
disp('\n拟合的ARIMA模型:');
disp(fit_model);

%% 6. 模型诊断
% 残差分析
residuals = fit_model.Residuals;
figure('Position', [100, 100, 800, 400]);
subplot(2,1,1);
plot(time_series, residuals);
title('模型残差');
ylabel('残差');
xlabel('时间');
grid on;

subplot(2,1,2);
acf(residuals, 20);
title('残差自相关函数');

% 残差正态性检验
[h_test, pValue_test] = lillietest(residuals);
disp(['\n残差正态性检验: h = ', num2str(h_test), ', p值 = ', num2str(pValue_test)]);

%% 7. 预测
% 预测与历史数据相同长度的数据
[forecast_values, forecast_ci] = forecast(fit_model, length(price_series), 'Y0', price_series);

%% 8. 计算预测精度
% 计算均方根误差 (RMSE)
rmse = sqrt(mean((price_series - forecast_values).^2));

% 计算平均绝对百分比误差 (MAPE)
mape = mean(abs((price_series - forecast_values)./price_series)) * 100;

% 计算预测精度
accuracy = 100 - mape;

disp('\n=== 预测精度分析 ===');
disp(['RMSE: ', num2str(rmse, '%.4f')]);
disp(['MAPE: ', num2str(mape, '%.4f'), '%']);
disp(['预测精度: ', num2str(accuracy, '%.4f'), '%']);

%% 9. 绘图
figure('Position', [200, 200, 1200, 600]);

% 绘制实际电价曲线
plot(time_series, price_series, ...
     'Color', [0.15, 0.55, 0.85], ...
     'LineWidth', 1.2, ...
     'Marker', 'o', ...
     'MarkerSize', 4, ...
     'MarkerFaceColor', [0.15, 0.55, 0.85]);
hold on;

% 绘制预测电价曲线
plot(time_series, forecast_values, ...
     'Color', [0.9, 0.25, 0.25], ...
     'LineWidth', 1.2, ...
     'Marker', 's', ...
     'MarkerSize', 4, ...
     'MarkerFaceColor', [0.9, 0.25, 0.25]);

% 绘制预测置信区间
patch([time_series; flipud(time_series)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.1);

% 平均参考线
avg_price = mean(price_series);
plot(time_series, ones(height(june1_price),1)*avg_price, ...
     'Color', [0.2, 0.6, 0.2], 'LineStyle', '--', 'LineWidth', 1);

%% 10. 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 实际电价与ARIMA预测对比', ...
      'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('Price（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);

grid on; grid minor; alpha(0.3);

% 图例
legend({['实际Price（共', num2str(height(june1_price)), '个数据点）'], ...
        ['ARIMA预测Price'], ...
        ['95%置信区间'], ...
        ['平均Price：', num2str(avg_price, '%.2f'), ' 元/MWh']}, ...
       'Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 11. 保存
 save_path = fullfile(pwd, '20250601_price_forecast_arima.png');
print(gcf, save_path, '-dpng', '-r300');

%% 12. 输出结果
disp('='*60);
disp('运行完成！结果汇总：');
disp(['当前工作目录：', pwd]);
disp(['图表保存路径：', save_path]);
disp(['文件是否存在：', num2str(exist(save_path, 'file') == 2)]);
disp(['数据统计：']);
disp(['  数据点：', num2str(height(june1_price)), ' 个（15分钟/点）']);
disp(['  最高Price：', num2str(max(price_series), '%.2f'), ' 元/MWh']);
disp(['  最低Price：', num2str(min(price_series), '%.2f'), ' 元/MWh']);
disp(['  平均Price：', num2str(avg_price, '%.2f'), ' 元/MWh']);
disp(['预测精度：']);
disp(['  RMSE: ', num2str(rmse, '%.4f')]);
disp(['  MAPE: ', num2str(mape, '%.4f'), '%']);
disp(['  预测精度: ', num2str(accuracy, '%.4f'), '%']);
disp(['  ARIMA模型: ARIMA(', num2str(p), ',', num2str(d), ',', num2str(q), ')']);
disp('='*60);

% 保存预测结果到Excel
forecast_table = table(time_series, price_series, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
forecast_table.Properties.VariableNames = {'时间', '实际Price', '预测Price', '置信区间下限', '置信区间上限'};
writetable(forecast_table, '20250601_price_forecast_results.xlsx');
disp('预测结果已保存到 "20250601_price_forecast_results.xlsx"');