% ARIMA model for short-term electricity price forecasting
% Predict electricity price for 2025-01-01

% Start diary to capture output
diary('forecast_output.txt');
disp('=== Starting electricity_forecast.m ===');


%% Instructions:
% 1. Make sure your Excel file is in the same directory as this script
% 2. Rename your Excel file to 'data.xlsx' or update the filename variable below
% 3. Ensure your Excel file has columns: 'Date', 'Load', 'Price' (in English)
% 4. Run this script in Matlab

%% 1. Data loading
filename = 'data.xlsx';
try
    % Check if file exists
    if exist(filename, 'file') ~= 2
        disp(['File not found: ', filename]);
        return;
    end
    
    % Read as text file since it's actually a CSV file with .xlsx extension
    disp(['Reading file as text: ', filename]);
    fid = fopen(filename, 'r');
    if fid == -1
        disp(['Error opening file: ', filename]);
        return;
    end
    
    % Read header
    header = fgetl(fid);
    disp(['Header: ', header]);
    
    % Read data
    formatSpec = '%s %f %f';
    data = textscan(fid, formatSpec, 'Delimiter', ',', 'HeaderLines', 0);
    fclose(fid);
    
    % Create table
    dates = data{1};
    loads = data{2};
    prices = data{3};
    
    % Convert dates to datetime
    dates = datetime(dates, 'InputFormat', 'yyyy-MM-dd');
    
    % Create table
    data_table = table(dates, loads, prices);
    data_table.Properties.VariableNames = {'Date', 'Load', 'Price'};
    
    data = data_table;
    
    disp(['Successfully loaded data file: ', filename]);
    disp(['Number of rows: ', num2str(height(data))]);
    disp(['Number of columns: ', num2str(width(data))]);
    disp(['Column names: ', strjoin(data.Properties.VariableNames, ', ')]);
    
    % Check first few rows
    disp('First 5 rows:');
    disp(head(data, 5));
    
    disp('Data loaded successfully');
    
catch ME
    disp('Error loading data:');
    disp(ME.message);
    return;
end

%% 2. Extract time series data
try
    % Check if Date and Price columns exist
    disp('Checking column availability:');
    disp(['Available columns: ', strjoin(data.Properties.VariableNames, ', ')]);
    
    % Directly access columns using dot notation
    dates = data.Date;
    prices = data.Price;
    loads = data.Load;
    
    % Check data types
    disp(['Date column type: ', class(dates)]);
    disp(['Price column type: ', class(prices)]);
    disp(['Load column type: ', class(loads)]);
    
    % Check for NaN values
    if any(isnan(prices))
        disp('Warning: Price column contains NaN values');
        prices = fillmissing(prices, 'linear');
        disp('Filled NaN values with linear interpolation');
    end
    
    disp('Successfully extracted time series data');
    disp(['Number of data points: ', num2str(length(prices))]);
    disp(['Date range: ', datestr(min(dates)), ' to ', datestr(max(dates))]);
    disp(['Price range: ', num2str(min(prices)), ' to ', num2str(max(prices))]);
    
catch ME
    disp('Error extracting data:');
    disp(ME.message);
    return;
end

%% 3. Plot historical data
figure;
plot(dates, prices, 'b-');
title('Historical Electricity Prices');
ylabel('Price');
xlabel('Date');
grid on;

%% 4. Check stationarity
try
    [h, pValue] = adftest(prices);
    disp(['ADF test result: h = ', num2str(h), ', p-value = ', num2str(pValue)]);
    if h == 0
        disp('Data is non-stationary, performing differencing');
        prices_diff = diff(prices);
        figure;
        plot(prices_diff, 'r-');
        title('Differenced Electricity Prices');
        ylabel('Differenced Price');
        xlabel('Time');
        grid on;
        prices = prices_diff;
    else
        disp('Data is stationary, no differencing needed');
    end
catch ME
    disp('Error in stationarity test:');
    disp(ME.message);
end

%% 5. Fit ARIMA model
try
    % Simple ARIMA(1,1,1) model
    model = arima(1, 1, 1);
    fit_model = estimate(model, prices);
    disp('Successfully fitted ARIMA model');
    disp(fit_model);
catch ME
    disp('Error fitting ARIMA model:');
    disp(ME.message);
    return;
end

%% 6. Forecast for 2025-01-01
try
    % Forecast 24 hours
    forecast_steps = 24;
    [forecast_values, forecast_ci] = forecast(fit_model, forecast_steps);
    
    % Check forecast_ci dimensions
    disp(['forecast_values shape: ', num2str(size(forecast_values))]);
    disp(['forecast_ci shape: ', num2str(size(forecast_ci))]);
    
    % Create forecast time points
    forecast_date = datetime('2025-01-01');
    forecast_times = forecast_date + hours(0:forecast_steps-1)';
    
    disp('Forecast completed successfully');
catch ME
    disp('Error in forecasting:');
    disp(ME.message);
    return;
end

%% 7. Plot forecast results
try
    figure;
    % Plot historical data if available
    if length(dates) > 0
        plot(dates, data.Price, 'b-', 'LineWidth', 1.5);
        hold on;
    end
    % Plot forecast
    plot(forecast_times, forecast_values, 'r--', 'LineWidth', 1.5);
    % Plot confidence interval if available
    if size(forecast_ci, 2) >= 2
        patch([forecast_times; flipud(forecast_times)], ...
              [forecast_ci(:,1); flipud(forecast_ci(:,2))], ...
              'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
        legend('Historical Price', 'Forecasted Price', '95% Confidence Interval');
    else
        legend('Historical Price', 'Forecasted Price');
    end
    hold off;
    title('ARIMA Model Electricity Price Forecast');
    ylabel('Price');
    xlabel('Date');
    grid on;
    disp('Plot 1 completed');
catch ME
    disp('Error in plotting 1:');
    disp(ME.message);
end

%% 8. Plot 2025-01-01 forecast
try
    figure;
    plot(forecast_times, forecast_values, 'r-o', 'LineWidth', 1.5);
    hold on;
    % Plot confidence interval if available
    if size(forecast_ci, 2) >= 2
        plot(forecast_times, forecast_ci(:,1), 'r--', 'LineWidth', 0.8);
        plot(forecast_times, forecast_ci(:,2), 'r--', 'LineWidth', 0.8);
        patch([forecast_times; flipud(forecast_times)], ...
              [forecast_ci(:,1); flipud(forecast_ci(:,2))], ...
              'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
        legend('Forecasted Price', '95% CI Lower', '95% CI Upper');
    else
        legend('Forecasted Price');
    end
    hold off;
    title('Electricity Price Forecast for 2025-01-01');
    ylabel('Price');
    xlabel('Time');
    grid on;
    disp('Plot 2 completed');
catch ME
    disp('Error in plotting 2:');
    disp(ME.message);
end

%% 9. Save forecast results
try
    % Create forecast table based on available data
    if size(forecast_ci, 2) >= 2
        forecast_table = table(forecast_times, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
        forecast_table.Properties.VariableNames = {'Time', 'ForecastedPrice', 'CILower', 'CIUpper'};
    else
        forecast_table = table(forecast_times, forecast_values);
        forecast_table.Properties.VariableNames = {'Time', 'ForecastedPrice'};
    end
    
    writetable(forecast_table, 'forecast_results.xlsx');
    disp('Forecast results saved to forecast_results.xlsx');
    disp('\nForecast results:');
    disp(forecast_table);
catch ME
    disp('Error saving results:');
    disp(ME.message);
end

disp('\nForecast completed successfully!');

% Stop diary
diary off;
disp('Output saved to forecast_output.txt');

