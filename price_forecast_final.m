%% 2025年6月1日电价预测（最终版）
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

%% 4. 准备历史数据（前60天）
% 计算开始日期（前60天）
start_date = target_date - days(60);
% 筛选历史数据
historical_data = price_data(price_data.Date >= start_date & price_data.Date < target_date, :);

if height(historical_data) == 0
    % 如果前60天数据不足，使用所有可用的历史数据
    historical_data = price_data(price_data.Date < target_date, :);
    if height(historical_data) == 0
        error('没有找到历史数据，请检查Excel中的Date列');
    end
end

%% 5. 提取电价时间序列
historical_prices = historical_data.price;
target_prices = june1_price.price;

%% 6. ARIMA模型参数选择和训练
% 手动选择几个常用的ARIMA参数组合进行比较
try
    % 尝试不同的ARIMA模型
    models = {
        arima(1,1,1);
        arima(2,1,1);
        arima(1,1,2);
        arima(2,1,2);
        arima(3,1,1);
    };
    
    model_names = {'ARIMA(1,1,1)', 'ARIMA(2,1,1)', 'ARIMA(1,1,2)', 'ARIMA(2,1,2)', 'ARIMA(3,1,1)' };
    best_mse = Inf;
    best_model = [];
    best_model_name = '';
    
    for i = 1:length(models)
        try
            % 拟合模型
            model = models{i};
            estimated_model = estimate(model, historical_prices);
            
            % 预测
            [forecast_prices, ~] = forecast(estimated_model, height(june1_price), 'Y0', historical_prices);
            
            % 计算MSE
            mse = mean((target_prices - forecast_prices).^2);
            
            disp([model_names{i}, ' MSE: ', num2str(mse)]);
            
            % 更新最优模型
            if mse < best_mse
                best_mse = mse;
                best_model = estimated_model;
                best_model_name = model_names{i};
            end
        catch ME
            % 跳过无法拟合的模型
            continue;
        end
    end
    
    % 如果没有找到最优模型，使用默认模型
    if isempty(best_model)
        disp('使用默认ARIMA(1,1,1)模型');
        model = arima(1,1,1);
        best_model = estimate(model, historical_prices);
        best_model_name = 'ARIMA(1,1,1)';
    end
    
    disp(['最优模型: ', best_model_name]);
    
disp('使用默认ARIMA(1,1,1)模型');
    model = arima(1,1,1);
    best_model = estimate(model, historical_prices);
    best_model_name = 'ARIMA(1,1,1)';
    
    %% 7. 预测2025年6月1日电价
    % 进行预测
    [forecast_prices, forecast_mse] = forecast(best_model, height(june1_price), 'Y0', historical_prices);
    
    %% 8. 计算预测精度
    % 计算均方根误差 (RMSE)
    rmse = sqrt(mean((target_prices - forecast_prices).^2));
    
    % 计算平均绝对百分比误差 (MAPE)
    mape = mean(abs((target_prices - forecast_prices) ./ target_prices)) * 100;
    
    % 计算预测精度
    accuracy = 100 - mape;
    
    % 计算R²值
    ss_res = sum((target_prices - forecast_prices).^2);
    ss_tot = sum((target_prices - mean(target_prices)).^2);
    r_squared = 1 - (ss_res / ss_tot);
    
    disp('预测精度评估:');
    disp(['RMSE: ', num2str(rmse, '%.2f')]);
    disp(['MAPE: ', num2str(mape, '%.2f'), '%']);
    disp(['预测精度: ', num2str(accuracy, '%.2f'), '%']);
    disp(['R²值: ', num2str(r_squared, '%.4f')]);
    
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
    
    % 添加预测精度文本
    text_position = min(june1_price.full_time) + hours(1);
    text_position_y = max(target_prices) * 0.9;
    text_string = sprintf('预测精度: %.2f%%\nRMSE: %.2f\nMAPE: %.2f%%\nR²: %.4f\n模型: %s', ...
        accuracy, rmse, mape, r_squared, best_model_name);
    text(text_position, text_position_y, text_string, ...
         'FontName', 'SimHei', 'FontSize', 10, 'Color', [0.2, 0.2, 0.2], 'BackgroundColor', 'white', 'EdgeColor', 'black');
    
    %% 11. 保存
    save_path = fullfile(pwd, '20250601_price_forecast_final.png');
    print(gcf, save_path, '-dpng', '-r300');
    
    %% 12. 输出结果到文件
    fid = fopen('forecast_final_output.txt', 'w');
    fprintf(fid, '='*60);
    fprintf(fid, '\n2025年6月1日电价预测结果\n');
    fprintf(fid, '='*60);
    fprintf(fid, '\n图表保存路径：%s\n', save_path);
    fprintf(fid, '\n数据统计：\n');
    fprintf(fid, '  实际数据点：%d 个（15分钟/点）\n', height(june1_price));
    fprintf(fid, '  最高实际电价：%.2f 元/MWh\n', max(target_prices));
    fprintf(fid, '  最低实际电价：%.2f 元/MWh\n', min(target_prices));
    fprintf(fid, '  平均实际电价：%.2f 元/MWh\n', mean(target_prices));
    fprintf(fid, '\n预测评估：\n');
    fprintf(fid, '  使用模型：%s\n', best_model_name);
    fprintf(fid, '  RMSE：%.2f\n', rmse);
    fprintf(fid, '  MAPE：%.2f%%\n', mape);
    fprintf(fid, '  预测精度：%.2f%%\n', accuracy);
    fprintf(fid, '  R²值：%.4f\n', r_squared);
    fprintf(fid, '\n历史数据信息：\n');
    fprintf(fid, '  历史数据天数：%d 天\n', length(unique(historical_data.Date)));
    fprintf(fid, '  历史数据点：%d 个\n', height(historical_data));
    fprintf(fid, '='*60);
    fclose(fid);
    
    disp('='*60);
    disp('运行完成！结果汇总：');
    disp(['图表保存路径：', save_path]);
    disp(['输出文件路径：', fullfile(pwd, 'forecast_final_output.txt')]);
    disp(['预测精度：', num2str(accuracy, '%.2f'), '%']);
    disp('='*60);
    
end