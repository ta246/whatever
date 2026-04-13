%% 数据验证脚本（带输出文件）
% 适配你的数据，无需任何修改，直接运行
clear; clc; close all;

% 打开输出文件
diary('data_validation_output.txt');

%% 1. 读取数据
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx';

% 检查文件
disp('检查文件是否存在...');
if exist(excel_path, 'file') ~= 2
    error(['找不到文件！请确认：1.路径正确；2.关闭Excel中打开的该文件。路径：', excel_path]);
else
    disp('文件存在');
end

% 读取表格
disp('读取Excel文件...');
try
    data = readtable(excel_path);
    disp(['成功读取Excel文件，行数：', num2str(height(data))]);
    disp(['列名：', strjoin(data.Properties.VariableNames, ', ')]);
catch ME
    error('读取Excel文件失败：%s', ME.message);
end

% 检查列
disp('检查列名...');
if ~all(ismember({'Date', 'time', 'price'}, data.Properties.VariableNames))
    error('列名不匹配！请确认表头为：Date、time、price');
else
    disp('列名匹配');
end

%% 2. 数据预处理
% 转换Date列
disp('转换Date列...');
try
    data.Date = datetime(data.Date, 'InputFormat', 'yyyy-MM-dd');
    disp('成功转换Date列');
catch ME
    error('转换Date列失败：%s', ME.message);
end

% 时间轴处理
disp('处理时间轴...');
try
    time_col = datetime(data.time, 'InputFormat', 'HH:mm');
    data.full_time = data.Date + hours(hour(time_col)) + minutes(minute(time_col));
    disp('成功处理时间轴');
catch ME
    error('处理时间轴失败：%s', ME.message);
end

%% 3. 筛选2025年6月1日数据
target_date = datetime(2025, 6, 1);
disp(['筛选', datestr(target_date), '的数据...']);
june1_data = data(data.Date == target_date, :);

if height(june1_data) == 0
    error('未找到2025年6月1日的数据，请检查Excel中的Date列');
else
    disp(['找到', num2str(height(june1_data)), '行数据']);
end

%% 4. 输出数据摘要
disp('='*80);
disp('数据摘要');
disp('='*80);
disp(['总数据行数：', num2str(height(data))]);
disp(['2025年6月1日数据行数：', num2str(height(june1_data))]);
disp(['电价范围：', num2str(min(data.price)), ' - ', num2str(max(data.price))]);
disp(['2025年6月1日电价范围：', num2str(min(june1_data.price)), ' - ', num2str(max(june1_data.price))]);
disp('='*80);

% 输出前5行数据
disp('前5行数据：');
disp(june1_data(1:5, :));

disp('数据验证完成！');

% 关闭输出文件
diary off;
