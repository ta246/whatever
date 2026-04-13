% 基本Matlab测试脚本
fid = fopen('test_output.txt', 'w');
fprintf(fid, 'Matlab测试开始\n');
fprintf(fid, '当前目录: %s\n', pwd);

% 检查文件
filename = 'shijiyunyundata.xlsx';
if exist(filename, 'file') == 2
    fprintf(fid, '文件存在: %s\n', filename);
else
    fprintf(fid, '文件不存在: %s\n', filename);
end

% 尝试读取文件
try
    T = readtable(filename, 'VariableNamingRule', 'preserve');
    fprintf(fid, '读取成功，数据大小: %dx%d\n', height(T), width(T));
    fprintf(fid, '列名: %s\n', strjoin(T.Properties.VariableNames, ', '));
    fprintf(fid, '前3行数据:\n');
    fprintf(fid, '%s\n', mat2str(head(T, 3)));
catch ME
    fprintf(fid, '错误: %s\n', ME.message);
end

fprintf(fid, 'Matlab测试结束\n');
fclose(fid);
disp('测试完成，输出已保存到 test_output.txt');