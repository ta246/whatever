fid = fopen('hello.txt', 'w');
fprintf(fid, 'Hello from Matlab!\n');
fprintf(fid, 'Current time: %s\n', datestr(now));
fclose(fid);
disp('File created successfully!');