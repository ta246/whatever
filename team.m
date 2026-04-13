%% 2025年6月1日Price绘图（终极修复版，无任何格式问题）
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

%% 2. 筛选2025年6月1日数据
% 转换Date列
price_data.Date = datetime(price_data.Date, 'InputFormat', 'yyyy-MM-dd');
target_date = datetime(2025, 6, 1);
june1_price = price_data(price_data.Date == target_date, :);

if height(june1_price) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
end

%% 3. 时间轴处理（终极修复：纯datetime相加，无字符串转换，彻底解决格式错误）
% 1. 先把time列转成时间
time_col = datetime(june1_price.time, 'InputFormat', 'HH:mm');
% 2. 直接把时间加到Date上！不用拼接字符串，完全避免格式问题
june1_price.full_time = june1_price.Date ...
    + hours(hour(time_col)) ...  % 加小时
    + minutes(minute(time_col)); % 加分钟

%% 4. 绘图
figure('Position', [200, 200, 1200, 600]);
plot(june1_price.full_time, june1_price.price, ...
     'Color', [0.15, 0.55, 0.85], ...
     'LineWidth', 1.2, ...
     'Marker', 'o', ...
     'MarkerSize', 4, ...
     'MarkerFaceColor', [0.15, 0.55, 0.85]);

%% 5. 美化
set(gca, 'FontName', 'SimHei', 'FontSize', 10);
title('2025年6月1日 日前实时合集Price变化曲线', ...
      'FontName', 'SimHei', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('时间（15分钟间隔）', 'FontName', 'SimHei', 'FontSize', 12);
ylabel('Price（元/MWh）', 'FontName', 'SimHei', 'FontSize', 12);

grid on; grid minor; alpha(0.3);

% 平均参考线
avg_price = mean(june1_price.price);
hold on;
plot(june1_price.full_time, ones(height(june1_price),1)*avg_price, ...
     'Color', [0.9, 0.25, 0.25], 'LineStyle', '--', 'LineWidth', 1);

% 图例
legend({['实时Price（共', num2str(height(june1_price)), '个数据点）'], ...
        ['平均Price：', num2str(avg_price, '%.2f'), ' 元/MWh']}, ...
       'Location', 'best', 'FontName', 'SimHei', 'FontSize', 10);

%% 6. 保存
save_path = fullfile(pwd, '20250601_price_curve.png');
print(gcf, save_path, '-dpng', '-r300');

%% 7. 输出结果
disp('='*60);
disp('运行完成！结果汇总：');
disp(['图表保存路径：', save_path]);
disp(['数据统计：']);
disp(['  数据点：', num2str(height(june1_price)), ' 个（15分钟/点）']);
disp(['  最高Price：', num2str(max(june1_price.price), '%.2f'), ' 元/MWh']);
disp(['  最低Price：', num2str(min(june1_price.price), '%.2f'), ' 元/MWh']);
disp(['  平均Price：', num2str(avg_price, '%.2f'), ' 元/MWh']);
disp('='*60);