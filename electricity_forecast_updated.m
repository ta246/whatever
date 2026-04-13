% ARIMA model for short-term electricity price forecasting
% Predict electricity price for 2025-01-01

%% Instructions:
% 1. Make sure your Excel file is in the same directory as this script
% 2. The script will automatically detect numeric columns for price data
% 3. Run this script in Matlab

%% 1. Data loading
filename = 'data.xlsx.xlsx';
try
    data = readtable(filename);
    disp(['Successfully loaded data file: ', filename]);
    disp(['Number of rows: ', num2str(height(data))]);
    disp(['Number of columns: ', num2str(width(data))]);
    disp(['Column names: ', strjoin(data.Properties.VariableNames, ', ')]);
catch ME
    disp('Error loading data:');
    disp(ME.message);
    return;
end

%% 2. Find date column
date_col = '';
for i = 1:width(data)
    col_name = data.Properties.VariableNames{i};
    col_data = data.(col_name);
    if isdatetime(col_data) || isstring(col_data) || ischar(col_data)
        try
            % Try to convert to datetime
            test_date = datetime(col_data(1));
            date_col = col_name;
            disp(['Found date column: ', date_col]);
            break;
        catch
            % Not a date column
        end
    end
end

if isempty(date_col)
    disp('Error: No date column found');
    return;
end

dates = data.(date_col);
disp(['Date range: ', datestr(min(dates)), ' to ', datestr(max(dates))]);

%% 3. Find price column (numeric column)
price_col = '';
numeric_cols = {};

for i = 1:width(data)
    col_name = data.Properties.VariableNames{i};
    if ~strcmp(col_name, date_col)
        col_data = data.(col_name);
        if isnumeric(col_data)
            numeric_cols{end+1} = col_name;
            % Use the first numeric column as price
            if isempty(price_col)
                price_col = col_name;
                disp(['Using column ', price_col, ' as price data']);
            end
        end
    end
end

if isempty(price_col)
    disp('Error: No numeric price column found');
    return;
end

prices = data.(price_col);
disp(['Price data range: ', num2str(min(prices)), ' to ', num2str(max(prices))]);

%% 4. Plot historical data
figure;
plot(dates, prices, 'b-');
title('Historical Electricity Prices');
ylabel('Price');
xlabel('Date');
grid on;

%% 5. Check stationarity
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

%% 6. Fit ARIMA model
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

%% 7. Forecast for 2025-01-01
try
    % Forecast 24 hours
    forecast_steps = 24;
    [forecast_values, forecast_ci] = forecast(fit_model, forecast_steps);
    
    % Create forecast time points
    forecast_date = datetime('2025-01-01');
    forecast_times = forecast_date + hours(0:forecast_steps-1)';
    
    disp('Forecast completed successfully');
catch ME
    disp('Error in forecasting:');
    disp(ME.message);
    return;
end

%% 8. Plot forecast results
figure;
% Plot historical data if available
if length(dates) > 0
    plot(dates, data.(price_col), 'b-', 'LineWidth', 1.5);
    hold on;
end
% Plot forecast
plot(forecast_times, forecast_values, 'r--', 'LineWidth', 1.5);
% Plot confidence interval
patch([forecast_times; flipud(forecast_times)], ...
      [forecast_ci(:,1); flipud(forecast_ci(:,2))], ...
      'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;
legend('Historical Price', 'Forecasted Price', '95% Confidence Interval');
title('ARIMA Model Electricity Price Forecast');
ylabel('Price');
xlabel('Date');
grid on;

%% 9. Plot 2025-01-01 forecast
figure;
plot(forecast_times, forecast_values, 'r-o', 'LineWidth', 1.5);
hold on;
plot(forecast_times, forecast_ci(:,1), 'r--', 'LineWidth', 0.8);
plot(forecast_times, forecast_ci(:,2), 'r--', 'LineWidth', 0.8);
patch([forecast_times; flipud(forecast_times)], ...
      [forecast_ci(:,1); flipud(forecast_ci(:,2))], ...
      'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;
legend('Forecasted Price', '95% CI Lower', '95% CI Upper');
title('Electricity Price Forecast for 2025-01-01');
ylabel('Price');
xlabel('Time');
grid on;

%% 10. Save forecast results
try
    forecast_table = table(forecast_times, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
    forecast_table.Properties.VariableNames = {'Time', 'ForecastedPrice', 'CILower', 'CIUpper'};
    writetable(forecast_table, 'forecast_results.xlsx');
    disp('Forecast results saved to forecast_results.xlsx');
    disp('\nForecast results:');
    disp(forecast_table);
catch ME
    disp('Error saving results:');
    disp(ME.message);
end

disp('\nForecast completed successfully!');
