# ARIMA模型详细公式

## 1. ARIMA模型完整数学表达式

ARIMA（AutoRegressive Integrated Moving Average）模型的完整数学表达式为：

\[\phi(L)(1-L)^d y_t = c + \theta(L) \varepsilon_t\]

其中：
- \( y_t \)：时间序列在时刻 \( t \) 的值（如电价）
- \( d \)：差分阶数，用于将非平稳序列转换为平稳序列
- \( c \)：常数项
- \( \phi(L) \)：自回归（AR）多项式，阶数为 \( p \)
- \( \theta(L) \)：移动平均（MA）多项式，阶数为 \( q \)
- \( L \)：滞后算子，定义为 \( L^k y_t = y_{t-k} \)
- \( \varepsilon_t \)：白噪声序列，满足 \( E(\varepsilon_t) = 0 \)，\( Var(\varepsilon_t) = \sigma^2 \)，且 \( E(\varepsilon_t \varepsilon_s) = 0 \) 当 \( t \neq s \)

## 2. 自回归部分（AR(p)）

自回归部分表示当前值与过去值的线性组合，数学表达式为：

\[y_t = c + \phi_1 y_{t-1} + \phi_2 y_{t-2} + \dots + \phi_p y_{t-p} + \varepsilon_t\]

其中：
- \( \phi_1, \phi_2, \dots, \phi_p \)：自回归系数
- \( c \)：常数项
- \( \varepsilon_t \)：白噪声序列

使用滞后算子表示，AR(p)模型可以写为：

\[\phi(L) y_t = c + \varepsilon_t\]

其中 \( \phi(L) = 1 - \phi_1 L - \phi_2 L^2 - \dots - \phi_p L^p \)

## 3. 移动平均部分（MA(q)）

移动平均部分表示当前值与过去白噪声的线性组合，数学表达式为：

\[y_t = \mu + \varepsilon_t + \theta_1 \varepsilon_{t-1} + \theta_2 \varepsilon_{t-2} + \dots + \theta_q \varepsilon_{t-q}\]

其中：
- \( \mu \)：序列的均值
- \( \theta_1, \theta_2, \dots, \theta_q \)：移动平均系数
- \( \varepsilon_t \)：白噪声序列

使用滞后算子表示，MA(q)模型可以写为：

\[y_t = \mu + \theta(L) \varepsilon_t\]

其中 \( \theta(L) = 1 + \theta_1 L + \theta_2 L^2 + \dots + \theta_q L^q \)

## 4. 差分部分（I(d)）

差分操作用于消除时间序列的趋势和季节性，使序列平稳。对于非平稳序列，通过 \( d \) 次差分后得到平稳序列 \( w_t \)：

\[w_t = (1-L)^d y_t\]

其中：
- \( (1-L)^d \)：\( d \) 阶差分算子
- \( w_t \)：差分后的平稳序列

具体来说：
- 当 \( d=1 \) 时，\( w_t = y_t - y_{t-1} \)
- 当 \( d=2 \) 时，\( w_t = (y_t - y_{t-1}) - (y_{t-1} - y_{t-2}) = y_t - 2y_{t-1} + y_{t-2} \)

## 5. ARIMA(p,d,q)模型

将自回归、差分和移动平均部分结合起来，得到ARIMA(p,d,q)模型：

\[\phi(L)(1-L)^d y_t = c + \theta(L) \varepsilon_t\]

其中：
- \( p \)：自回归阶数
- \( d \)：差分阶数
- \( q \)：移动平均阶数

## 6. 模型参数估计

ARIMA模型的参数估计通常使用最大似然估计法（Maximum Likelihood Estimation, MLE）。假设白噪声序列 \( \varepsilon_t \) 服从正态分布，似然函数为：

\[L(\phi, \theta, \sigma^2 | y) = (2\pi \sigma^2)^{-n/2} \exp\left( -\frac{1}{2\sigma^2} \sum_{t=1}^n \varepsilon_t^2 \right)\]

其中：
- \( \phi = (\phi_1, \phi_2, \dots, \phi_p) \)
- \( \theta = (\theta_1, \theta_2, \dots, \theta_q) \)
- \( n \)：样本数量

通过最大化似然函数，得到模型参数的估计值。

## 7. 预测公式

对于ARIMA(p,d,q)模型，t时刻的预测值 \( \hat{y}_{t+k|t} \)（基于t时刻及之前的数据预测t+k时刻的值）可以通过以下步骤计算：

1. **差分还原**：首先对预测的差分序列进行还原，得到原始序列的预测值
2. **自回归部分**：使用过去的预测值和实际值计算自回归部分
3. **移动平均部分**：使用过去的白噪声估计值计算移动平均部分

具体来说，对于ARIMA(0,0,0)模型（白噪声模型），预测值为：

\[\hat{y}_{t+k|t} = \mu\]

对于AR(1)模型，预测值为：

\[\hat{y}_{t+k|t} = c + \phi_1 \hat{y}_{t+k-1|t}\]

对于MA(1)模型，预测值为：

\[\hat{y}_{t+1|t} = \mu + \theta_1 \varepsilon_t\]
\[\hat{y}_{t+k|t} = \mu \quad (k \geq 2)\]

对于ARIMA(p,d,q)模型，需要先对序列进行差分，得到平稳序列 \( w_t \)，然后对 \( w_t \) 进行预测，最后通过逆差分得到原始序列的预测值。

## 8. 模型选择准则

常用的模型选择准则包括：

### 8.1 赤池信息准则（AIC）

\[AIC = -2\ln(L) + 2k\]

其中：
- \( L \)：似然函数值
- \( k \)：模型参数数量（包括AR系数、MA系数、常数项和方差）

### 8.2 贝叶斯信息准则（BIC）

\[BIC = -2\ln(L) + k\ln(n)\]

其中：
- \( n \)：样本数量

### 8.3 均方误差（MSE）

\[MSE = \frac{1}{n} \sum_{t=1}^n (y_t - \hat{y}_t)^2\]

其中：
- \( \hat{y}_t \)：模型预测值

通过比较不同模型的AIC、BIC或MSE值，选择最优模型。

## 9. 模型诊断

模型诊断主要包括以下几个方面：

### 9.1 残差分析

检查模型残差是否为白噪声序列，即：
- 残差均值为0
- 残差方差恒定
- 残差之间无自相关

### 9.2 自相关函数（ACF）和偏自相关函数（PACF）

检查残差的ACF和PACF是否在置信区间内，以验证残差是否为白噪声。

### 9.3 Ljung-Box检验

用于检验残差是否存在自相关，原假设为残差是白噪声序列。

## 10. 扩展模型

### 10.1 SARIMA模型

SARIMA（Seasonal ARIMA）模型用于处理具有季节性的时间序列，数学表达式为：

\[\phi(L)\Phi(L^s)(1-L)^d(1-L^s)^D y_t = c + \theta(L)\Theta(L^s) \varepsilon_t\]

其中：
- \( s \)：季节性周期
- \( \Phi(L^s) \)：季节性自回归多项式
- \( \Theta(L^s) \)：季节性移动平均多项式
- \( D \)：季节性差分阶数

### 10.2 ARIMAX模型

ARIMAX（ARIMA with Explanatory Variables）模型用于整合外部解释变量，数学表达式为：

\[\phi(L)(1-L)^d y_t = c + \beta' x_t + \theta(L) \varepsilon_t\]

其中：
- \( x_t \)：外部解释变量向量
- \( \beta \)：解释变量系数向量

## 11. 应用实例

在电价预测中，ARIMA模型的应用步骤如下：

1. **数据收集**：收集历史电价数据和相关影响因素数据
2. **数据预处理**：处理缺失值、异常值，进行平稳性检验
3. **模型选择**：确定ARIMA模型的阶数(p,d,q)
4. **模型估计**：使用最大似然估计法估计模型参数
5. **模型诊断**：检查模型残差是否为白噪声
6. **预测**：使用估计的模型进行电价预测
7. **评估**：使用MSE、RMSE、MAE、MAPE等指标评估预测精度

## 12. 总结

ARIMA模型是一种强大的时间序列预测方法，通过合理选择模型参数，可以有效地捕捉时间序列的线性依赖关系，适用于短期电价预测等应用场景。结合外部因素和模型组合，可以进一步提高预测精度。