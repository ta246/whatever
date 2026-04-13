import pandas as pd
import os

# 检查文件是否存在
excel_path = 'C:\Users\Administrator\Desktop\bishe\shijiyunyundata.xlsx.xlsx'

if os.path.exists(excel_path):
    print(f"文件存在: {excel_path}")
else:
    print(f"文件不存在: {excel_path}")
    exit()

# 读取Excel文件
try:
    df = pd.read_excel(excel_path)
    print(f"成功读取文件")
    print(f"行数: {len(df)}")
    print(f"列数: {len(df.columns)}")
    print(f"\n列名:")
    for i, col in enumerate(df.columns):
        print(f"{i+1}: {col}")
    print(f"\n前5行数据:")
    print(df.head())
    
    # 检查是否有负荷和天气相关的列
    print(f"\n检查负荷和天气相关列:")
    load_keywords = ['load', '负荷', 'Load', 'LOAD']
    weather_keywords = ['weather', '天气', 'Weather', 'WEATHER', 'temp', '温度', 'Temp', 'TEMP']
    
    for col in df.columns:
        col_lower = col.lower()
        for kw in load_keywords:
            if kw.lower() in col_lower:
                print(f"负荷相关列: {col}")
                break
        for kw in weather_keywords:
            if kw.lower() in col_lower:
                print(f"天气相关列: {col}")
                break
                
except Exception as e:
    print(f"读取文件时出错: {e}")