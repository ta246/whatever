% 调试脚本 - 逐步测试
clear; clc;

disp('=== 调试脚本开始 ===');

% 步骤1: 检查文件
filename = 'shijiyunyundata.xlsx';
disp(['检查文件: ', filename]);
if exist(filename, 'file') == 2
    disp('✓ 文件存在');
else
    disp('✗ 文件不存在');
    disp(['当前目录: ', pwd]);
    return;
end

% 步骤2: 读取表格
try
    disp('读取表格...');
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    disp(['✓ 读取成功，数据大小: ', num2str(height(T)), 'x', num2str(width(T))]);
    disp(['列名:']);
    disp(T.Properties.VariableNames);
    
    % 步骤3: 检查列名
    required_cols = {'Date', 'time', 'price'};
    if all(ismember(required_cols, T.Properties.VariableNames))
        disp('✓ 所有必需列存在');
    else
        disp('✗ 缺少必需列');
        disp(['缺少: ', strjoin(setdiff(required_cols, T.Properties.VariableNames), ', ')]);
        return;
    end
    
    % 步骤4: 转换Date列
disp('转换Date列...');
T.Date = datetime(T.Date, 'InputFormat', 'yyyy-MM-dd');
disp('✓ Date列转换成功');
    
    % 步骤5: 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
disp(['筛选日期: ', datestr(target_date)]);
filtered_data = T(T.Date == target_date, :);
disp(['✓ 筛选成功，数据点数量: ', num2str(height(filtered_data))]);
    
    if height(filtered_data) == 0
        disp('✗ 未找到2025年6月1日的数据');
        return;
    end
    
    % 步骤6: 处理时间
disp('处理时间列...');
time_col = datetime(filtered_data.time, 'InputFormat', 'HH:mm');
full_time = filtered_data.Date + hours(hour(time_col)) + minutes(minute(time_col));
disp('✓ 时间处理成功');
    
    % 步骤7: 提取价格数据
price_series = filtered_data.price;
disp(['价格数据统计:']);
disp(['  均值: ', num2str(mean(price_series))]);
disp(['  最大值: ', num2str(max(price_series))]);
disp(['  最小值: ', num2str(min(price_series))]);
    
    % 步骤8: 测试ARIMA模型
disp('测试ARIMA模型...');
try
    model = autoarima(price_series, 'Seasonality', false);
    disp('✓ ARIMA模型识别成功');
    disp(['模型: ', model.ModelString]);
catch ME
    disp(['✗ ARIMA模型错误: ', ME.message]);
end
    
    disp('=== 调试脚本完成 ===');
    
catch ME
    disp(['错误: ', ME.message]);
    disp(['错误堆栈:']);
    disp(getReport(ME));
end