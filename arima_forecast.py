#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ARIMA model for short-term electricity price forecasting
Predict electricity price for 2025-01-01 based on Inner Mongolia spot market data
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from statsmodels.tsa.arima.model import ARIMA
from statsmodels.tsa.stattools import adfuller
from statsmodels.graphics.tsaplots import plot_acf, plot_pacf

# 设置中文显示
plt.rcParams['font.sans-serif'] = ['SimHei']  # 用来正常显示中文标签
plt.rcParams['axes.unicode_minus'] = False  # 用来正常显示负号

# 1. 数据加载与预处理
def load_data():
    """加载并预处理数据"""
    filename = '内蒙古蒙西现货市场数据库.xlsx'
    try:
        # 读取Excel文件
        df = pd.read_excel(filename)
        print(f"成功读取Excel文件，数据形状: {df.shape}")
        print(f"列名: {list(df.columns)}")
        
        # 确保日期列存在
        if '日期' not in df.columns:
            raise ValueError("Excel文件中缺少'日期'列")
        if '电价' not in df.columns:
            raise ValueError("Excel文件中缺少'电价'列")
        
        # 转换日期列
        df['日期'] = pd.to_datetime(df['日期'])
        df = df.sort_values('日期')
        df = df.set_index('日期')
        
        # 提取电价数据
        price_data = df['电价']
        print(f"电价数据长度: {len(price_data)}")
        print(f"数据时间范围: {price_data.index.min()} 到 {price_data.index.max()}")
        
        return price_data
    except Exception as e:
        print(f"加载数据时出错: {str(e)}")
        return None

# 2. 平稳性检验
def test_stationarity(series):
    """检验时间序列平稳性"""
    print('\n=== 平稳性检验 ===')
    result = adfuller(series)
    print(f'ADF统计量: {result[0]}')
    print(f'p值: {result[1]}')
    print(f'临界值: {result[4]}')
    
    if result[1] < 0.05:
        print('数据是平稳的 (p < 0.05)')
        return True
    else:
        print('数据是非平稳的 (p >= 0.05)')
        return False

# 3. 差分处理
def difference_data(series):
    """对非平稳数据进行差分处理"""
    diff_series = series.diff().dropna()
    print(f'\n=== 差分后平稳性检验 ===')
    is_stationary = test_stationarity(diff_series)
    return diff_series, is_stationary

# 4. 模型拟合与预测
def fit_arima_model(series):
    """拟合ARIMA模型并预测"""
    print('\n=== 拟合ARIMA模型 ===')
    
    # 自动选择模型参数 (简单实现，实际应用中可能需要更复杂的参数选择)
    # 这里使用默认参数，实际应用中可以通过网格搜索优化
    model = ARIMA(series, order=(1, 1, 1))  # (p, d, q)
    fitted_model = model.fit()
    
    print(f'模型参数: {fitted_model.model.order}')
    print(f'模型AIC: {fitted_model.aic}')
    print(f'模型BIC: {fitted_model.bic}')
    
    # 预测2025年1月1日24小时
    print('\n=== 预测2025年1月1日电价 ===')
    # 生成预测时间点
    forecast_steps = 24
    forecast = fitted_model.forecast(steps=forecast_steps)
    
    # 生成预测时间索引
    last_date = series.index[-1]
    forecast_dates = pd.date_range('2025-01-01', periods=forecast_steps, freq='H')
    
    # 创建预测结果DataFrame
    forecast_df = pd.DataFrame({
        '时间': forecast_dates,
        '预测电价': forecast
    })
    
    return fitted_model, forecast_df

# 5. 结果可视化
def plot_results(series, forecast_df):
    """绘制预测结果"""
    print('\n=== 绘制预测结果 ===')
    
    # 创建图形
    fig, ax = plt.subplots(figsize=(12, 6))
    
    # 绘制历史数据
    ax.plot(series.index, series, label='历史电价', color='blue', linewidth=1.5)
    
    # 绘制预测数据
    ax.plot(forecast_df['时间'], forecast_df['预测电价'], label='预测电价', 
            color='red', linestyle='--', linewidth=1.5)
    
    # 添加图例和标题
    ax.set_title('ARIMA模型电价预测', fontsize=14)
    ax.set_xlabel('日期', fontsize=12)
    ax.set_ylabel('电价', fontsize=12)
    ax.legend(fontsize=10)
    ax.grid(True, alpha=0.3)
    
    # 调整布局
    plt.tight_layout()
    
    # 保存图表
    plt.savefig('电价预测结果.png', dpi=300)
    print('预测结果图表已保存为 "电价预测结果.png"')
    
    # 专门绘制2025年1月1日的预测
    fig2, ax2 = plt.subplots(figsize=(10, 5))
    ax2.plot(forecast_df['时间'], forecast_df['预测电价'], 'ro-', linewidth=1.5)
    ax2.set_title('2025年1月1日电价预测', fontsize=14)
    ax2.set_xlabel('时间', fontsize=12)
    ax2.set_ylabel('电价', fontsize=12)
    ax2.grid(True, alpha=0.3)
    plt.xticks(rotation=45)
    plt.tight_layout()
    plt.savefig('2025年1月1日电价预测.png', dpi=300)
    print('2025年1月1日预测图表已保存为 "2025年1月1日电价预测.png"')

# 6. 主函数
def main():
    """主函数"""
    print('=== ARIMA电价预测模型 ===')
    
    # 加载数据
    price_data = load_data()
    if price_data is None:
        print('数据加载失败，程序终止')
        return
    
    # 检验平稳性
    is_stationary = test_stationarity(price_data)
    
    # 如果非平稳，进行差分
    if not is_stationary:
        price_data, is_stationary = difference_data(price_data)
        if not is_stationary:
            print('差分后数据仍非平稳，可能需要进一步处理')
    
    # 拟合模型并预测
    model, forecast_df = fit_arima_model(price_data)
    
    # 显示预测结果
    print('\n=== 2025年1月1日电价预测结果 ===')
    print(forecast_df)
    
    # 保存预测结果
    forecast_df.to_excel('2025年1月1日电价预测结果.xlsx', index=False)
    print('\n预测结果已保存为 "2025年1月1日电价预测结果.xlsx"')
    
    # 绘制结果
    plot_results(price_data, forecast_df)
    
    print('\n=== 预测完成 ===')

if __name__ == '__main__':
    main()
