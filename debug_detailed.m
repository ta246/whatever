% 详细调试脚本
fid = fopen('debug_output.txt', 'w');
fprintf(fid, '=== 详细调试开始 ===\n');

% 步骤1: 检查文件
filename = 'shijiyunyundata.xlsx';
fprintf(fid, '检查文件: %s\n', filename);
if exist(filename, 'file') == 2
    fprintf(fid, '✓ 文件存在\n');
else
    fprintf(fid, '✗ 文件不存在\n');
    fprintf(fid, '当前目录: %s\n', pwd);
    fclose(fid);
    return;
end

% 步骤2: 读取表格
try
    fprintf(fid, '读取表格...\n');
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    fprintf(fid, '✓ 读取成功，数据大小: %dx%d\n', height(T), width(T));
    fprintf(fid, '列名: %s\n', strjoin(T.Properties.VariableNames, ', '));
    
    % 步骤3: 检查列名
    required_cols = {'Date', '时间', '实时全网统一出清电价'};
    if all(ismember(required_cols, T.Properties.VariableNames))
        fprintf(fid, '✓ 所有必需列存在\n');
    else
        fprintf(fid, '✗ 缺少必需列\n');
        fprintf(fid, '缺少: %s\n', strjoin(setdiff(required_cols, T.Properties.VariableNames), ', '));
        fclose(fid);
        return;
    end
    
    % 步骤4: 转换Date列
    fprintf(fid, '转换Date列...\n');
    T.Date = datetime(T.Date, 'InputFormat', 'yyyy-MM-dd');
    fprintf(fid, '✓ Date列转换成功\n');
    fprintf(fid, 'Date列前5个值: %s\n', strjoin(cellstr(datestr(T.Date(1:5))), ', '));
    
    % 步骤5: 筛选2025年6月1日数据
    target_date = datetime(2025, 6, 1);
    fprintf(fid, '筛选日期: %s\n', datestr(target_date));
    filtered_data = T(T.Date == target_date, :);
    fprintf(fid, '✓ 筛选成功，数据点数量: %d\n', height(filtered_data));
    
    if height(filtered_data) == 0
        fprintf(fid, '✗ 未找到2025年6月1日的数据\n');
        % 检查Date列的年份分布
        years = year(T.Date);
        unique_years = unique(years);
        fprintf(fid, 'Date列年份分布: %s\n', strjoin(cellstr(num2str(unique_years')), ', '));
        fclose(fid);
        return;
    end
    
    % 步骤6: 处理时间
    fprintf(fid, '处理时间列...\n');
    time_col = datetime(filtered_data.时间, 'InputFormat', 'HH:mm');
    full_time = filtered_data.Date + hours(hour(time_col)) + minutes(minute(time_col));
    fprintf(fid, '✓ 时间处理成功\n');
    fprintf(fid, '时间列前5个值: %s\n', strjoin(cellstr(datestr(full_time(1:5))), ', '));
    
    % 步骤7: 提取价格数据
    price_series = filtered_data.实时全网统一出清电价;
    fprintf(fid, '价格数据统计:\n');
    fprintf(fid, '  均值: %.2f\n', mean(price_series));
    fprintf(fid, '  最大值: %.2f\n', max(price_series));
    fprintf(fid, '  最小值: %.2f\n', min(price_series));
    fprintf(fid, '  非NaN值数量: %d\n', sum(~isnan(price_series)));
    
    % 步骤8: 测试ARIMA模型
    fprintf(fid, '测试ARIMA模型...\n');
    try
        model = autoarima(price_series, 'Seasonality', false);
        fprintf(fid, '✓ ARIMA模型识别成功\n');
        fprintf(fid, '模型: %s\n', model.ModelString);
        
        % 拟合模型
        fit_model = estimate(model, price_series);
        fprintf(fid, '✓ 模型拟合成功\n');
        
        % 预测
        [forecast_values, forecast_ci] = forecast(fit_model, length(price_series), 'Y0', price_series);
        fprintf(fid, '✓ 预测成功\n');
        
        % 计算精度
        rmse = sqrt(mean((price_series - forecast_values).^2));
        mape = mean(abs((price_series - forecast_values)./price_series)) * 100;
        accuracy = 100 - mape;
        fprintf(fid, '预测精度:\n');
        fprintf(fid, '  RMSE: %.4f\n', rmse);
        fprintf(fid, '  MAPE: %.4f%%\n', mape);
        fprintf(fid, '  预测精度: %.4f%%\n', accuracy);
        
        % 保存预测结果
        forecast_table = table(full_time, price_series, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
        forecast_table.Properties.VariableNames = {'时间', '实际Price', '预测Price', '置信区间下限', '置信区间上限'};
        writetable(forecast_table, '20250601_price_forecast_results.xlsx');
        fprintf(fid, '✓ 预测结果已保存\n');
        
        % 绘制图像
        figure('Position', [200, 200, 1200, 600]);
        plot(full_time, price_series, 'b-o', 'LineWidth', 1.2, 'MarkerSize', 4);
        hold on;
        plot(full_time, forecast_values, 'r-s', 'LineWidth', 1.2, 'MarkerSize', 4);
        patch([full_time; flipud(full_time)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.1);
        grid on;
        title('实际电价与ARIMA预测对比');
        xlabel('时间');
        ylabel('Price（元/MWh）');
        legend('实际Price', '预测Price', '95%置信区间');
        save_path = fullfile(pwd, '20250601_price_forecast_arima.png');
        print(gcf, save_path, '-dpng', '-r300');
        fprintf(fid, '✓ 图像已保存: %s\n', save_path);
        
    catch ME
        fprintf(fid, '✗ ARIMA模型错误: %s\n', ME.message);
        fprintf(fid, '错误堆栈: %s\n', getReport(ME));
    end
    
    fprintf(fid, '=== 详细调试完成 ===\n');
    
catch ME
    fprintf(fid, '错误: %s\n', ME.message);
    fprintf(fid, '错误堆栈: %s\n', getReport(ME));
    fprintf(fid, '=== 调试异常结束 ===\n');
end

fclose(fid);
disp('详细调试完成，输出已保存到 debug_output.txt');