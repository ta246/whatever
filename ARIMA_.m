% ARIMA模型短期电价预测
% 基于内蒙古蒙西现货市场数据预测2025年1月1号电价

%% 1. 数据加载与预处理
% 读取Excel数据
filename = '内蒙古蒙西现货市场数据库.xlsx';
table = readtable(filename);

% 假设数据结构：日期、负荷、电价等
% 提取时间序列数据
dates = table.日期;
load_data = table.负荷;
electricity_price = table.电价;

% 转换为时间序列对象
time_series = timeseries(electricity_price, dates);

%% 2. 数据探索与预处理
% 绘制原始电价数据
figure;
plot(time_series);
title('原始电价时间序列');
ylabel('电价');
xlabel('日期');
grid on;

% 检查数据平稳性
[h, pValue, stat, cv] = adftest(electricity_price);
disp(['ADF检验结果: h = ', num2str(h), ', p值 = ', num2str(pValue)]);
disp(['统计量: ', num2str(stat), ', 临界值: ', num2str(cv)]);

% 如果数据不平稳，进行差分
if h == 0 % h=0表示非平稳
    disp('数据非平稳，进行差分处理');
    d = 1;
    diff_data = diff(electricity_price);
    figure;
    plot(diff_data);
    title('差分后的电价时间序列');
    ylabel('差分后电价');
    xlabel('时间');
    grid on;
    
    % 再次进行ADF检验
    [h_diff, pValue_diff] = adftest(diff_data);
    disp(['差分后ADF检验结果: h = ', num2str(h_diff), ', p值 = ', num2str(pValue_diff)]);
else
    disp('数据已平稳，无需差分');
    d = 0;
    diff_data = electricity_price;
end

%% 3. 确定ARIMA模型参数
% 计算ACF和PACF
figure;
subplot(2,1,1);
acf(diff_data, 20);
title('自相关函数(ACF)');

subplot(2,1,2);
pacf(diff_data, 20);
title('偏自相关函数(PACF)');

% 自动选择ARIMA模型参数
% 使用autoarima函数自动识别最佳模型
model = autoarima(electricity_price);
disp('自动识别的ARIMA模型:');
disp(model);

% 提取模型参数
p = model.P; % AR阶数
d = model.D; % 差分阶数
q = model.Q; % MA阶数

%% 4. 模型拟合
% 拟合ARIMA模型
arima_model = arima(p, d, q);
fit_model = estimate(arima_model, electricity_price);
disp('拟合的ARIMA模型:');
disp(fit_model);

% 模型诊断
figure;
subplot(2,1,1);
plot(fit_model.Residuals);
title('模型残差');
grid on;

subplot(2,1,2);
acf(fit_model.Residuals, 20);
title('残差自相关函数');

% 残差正态性检验
[h_test, pValue_test] = lillietest(fit_model.Residuals);
disp(['残差正态性检验: h = ', num2str(h_test), ', p值 = ', num2str(pValue_test)]);

%% 5. 预测2025年1月1号电价
% 创建预测时间点
forecast_dates = datetime('2025-01-01');

% 预测
[forecast_values, forecast_ci] = forecast(fit_model, 24, 'Y0', electricity_price); % 预测24小时

% 生成实际时间点（假设24小时）
hourly_times = forecast_dates + hours(0:23)';

%% 6. 结果可视化
% 绘制预测结果与历史数据
figure;
% 绘制历史数据
plot(dates, electricity_price, 'b', 'LineWidth', 1.5);
hold on;
% 绘制预测数据
plot(hourly_times, forecast_values, 'r--', 'LineWidth', 1.5);
% 绘制预测置信区间
patch([hourly_times; flipud(hourly_times)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;

% 添加图例和标题
legend('历史电价', '预测电价', '95%置信区间');
title('ARIMA模型电价预测');
ylabel('电价');
xlabel('日期');
grid on;

% 专门绘制2025年1月1号的预测结果
figure;
plot(hourly_times, forecast_values, 'r-o', 'LineWidth', 1.5);
hold on;
plot(hourly_times, forecast_ci(:,1), 'r--', 'LineWidth', 0.8);
plot(hourly_times, forecast_ci(:,2), 'r--', 'LineWidth', 0.8);
patch([hourly_times; flipud(hourly_times)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;

legend('预测电价', '95%置信区间下限', '95%置信区间上限');
title('2025年1月1号电价预测');
ylabel('电价');
xlabel('时间');
grid on;

%% 7. 输出预测结果
disp('2025年1月1号电价预测结果:');
forecast_table = table(hourly_times, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
forecast_table.Properties.VariableNames = {'时间', '预测电价', '置信区间下限', '置信区间上限'};
disp(forecast_table);

% 保存预测结果到Excel
writetable(forecast_table, '2025年1月1号电价预测结果.xlsx');
disp('预测结果已保存到 "2025年1月1号电价预测结果.xlsx"');
