% ARIMA model for short-term electricity price forecasting
% Predict electricity price for 2025-01-01 based on Inner Mongolia spot market data

%% 1. Data loading and preprocessing
% Read Excel data
filename = '内蒙古蒙西现货市场数据库.xlsx';
data_table = readtable(filename);

% Extract time series data
% Using Chinese column names to match the actual Excel file structure
dates = data_table.Date;
load_data = data_table.负荷;
price_data = data_table.电价;

% Convert to time series object
time_series = timeseries(price_data, dates);

%% 2. Data exploration and preprocessing
% Plot original price data
figure;
plot(time_series);
title('Original electricity price time series');
ylabel('Price');
xlabel('Date');
grid on;

% Check data stationarity
[h, pValue, stat, cv] = adftest(price_data);
disp(['ADF test result: h = ', num2str(h), ', p-value = ', num2str(pValue)]);
disp(['Statistic: ', num2str(stat), ', Critical values: ', num2str(cv)]);

% Difference if data is not stationary
if h == 0 % h=0 means non-stationary
    disp('Data is non-stationary, performing differencing');
    d = 1;
    diff_data = diff(price_data);
    figure;
    plot(diff_data);
    title('Differenced electricity price time series');
    ylabel('Differenced price');
    xlabel('Time');
    grid on;
    
    % ADF test again
    [h_diff, pValue_diff] = adftest(diff_data);
    disp(['ADF test after differencing: h = ', num2str(h_diff), ', p-value = ', num2str(pValue_diff)]);
else
    disp('Data is stationary, no differencing needed');
    d = 0;
    diff_data = price_data;
end

%% 3. Determine ARIMA model parameters
% Calculate ACF and PACF
figure;
subplot(2,1,1);
acf(diff_data, 20);
title('Autocorrelation function (ACF)');

subplot(2,1,2);
pacf(diff_data, 20);
title('Partial autocorrelation function (PACF)');

% Auto select ARIMA model parameters
model = autoarima(price_data);
disp('Automatically identified ARIMA model:');
disp(model);

% Extract model parameters
p = model.P; % AR order
d = model.D; % Differencing order
q = model.Q; % MA order

%% 4. Model fitting
% Fit ARIMA model
arima_model = arima(p, d, q);
fit_model = estimate(arima_model, price_data);
disp('Fitted ARIMA model:');
disp(fit_model);

% Model diagnostics
figure;
subplot(2,1,1);
plot(fit_model.Residuals);
title('Model residuals');
grid on;

subplot(2,1,2);
acf(fit_model.Residuals, 20);
title('Residual autocorrelation function');

% Residual normality test
[h_test, pValue_test] = lillietest(fit_model.Residuals);
disp(['Residual normality test: h = ', num2str(h_test), ', p-value = ', num2str(pValue_test)]);

%% 5. Predict electricity price for 2025-01-01
% Create forecast time points
forecast_date = datetime('2025-01-01');

% Forecast
[forecast_values, forecast_ci] = forecast(fit_model, 24, 'Y0', price_data); % Forecast 24 hours

% Generate hourly time points
hourly_times = forecast_date + hours(0:23)';

%% 6. Result visualization
% Plot forecast results with historical data
figure;
% Plot historical data
plot(dates, price_data, 'b', 'LineWidth', 1.5);
hold on;
% Plot forecast data
plot(hourly_times, forecast_values, 'r--', 'LineWidth', 1.5);
% Plot forecast confidence interval
patch([hourly_times; flipud(hourly_times)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;

% Add legend and title
legend('Historical price', 'Forecasted price', '95% confidence interval');
title('ARIMA model electricity price forecast');
ylabel('Price');
xlabel('Date');
grid on;

% Plot 2025-01-01 forecast specifically
figure;
plot(hourly_times, forecast_values, 'r-o', 'LineWidth', 1.5);
hold on;
plot(hourly_times, forecast_ci(:,1), 'r--', 'LineWidth', 0.8);
plot(hourly_times, forecast_ci(:,2), 'r--', 'LineWidth', 0.8);
patch([hourly_times; flipud(hourly_times)], [forecast_ci(:,1); flipud(forecast_ci(:,2))], 'r', 'EdgeColor', 'none', 'FaceAlpha', 0.2);
hold off;

legend('Forecasted price', '95% CI lower bound', '95% CI upper bound');
title('Electricity price forecast for 2025-01-01');
ylabel('Price');
xlabel('Time');
grid on;

%% 7. Output forecast results
disp('Electricity price forecast for 2025-01-01:');
forecast_table = table(hourly_times, forecast_values, forecast_ci(:,1), forecast_ci(:,2));
forecast_table.Properties.VariableNames = {'Time', 'ForecastedPrice', 'CILowerBound', 'CIUpperBound'};
disp(forecast_table);

% Save forecast results to Excel
writetable(forecast_table, '2025-01-01_Electricity_Price_Forecast.xlsx');
disp('Forecast results saved to "2025-01-01_Electricity_Price_Forecast.xlsx"');

%% Instructions for use:
% 1. Rename your Excel file to 'InnerMongoliaElectricityData.xlsx' or update the filename variable
% 2. Ensure your Excel file has columns with headers: 'Date', 'Load', 'Price'
%    - If your column names are different, update lines 15-17 with the actual column names
% 3. The 'Date' column should be in a recognized date format
% 4. The 'Price' column should contain the electricity prices
% 5. The 'Load' column is optional but included for future扩展
% 6. Run the script in Matlab to generate forecasts
