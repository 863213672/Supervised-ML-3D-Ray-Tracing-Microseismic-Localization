%%  清空环境变量
clear
clc
warning off

%%  导入数据
result = xlsread('数据集.xlsx');

%%  参数设置
M  = size(result, 1);          % 样本数目

%%  输入特征
result = result';

%%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%%  矩阵转置
p_train = p_train';

%%  聚类算法
num_class = 4;              % 聚类类别数目
[T_sim1, C, sumD] = spectralcluster(p_train, num_class); 

%%  TSNE -- 降维
pc_train = tsne(p_train);

%%  绘制结果图
figure
gscatter(pc_train(:, 1), pc_train(:, 2), T_sim1)
xlabel('降维后第一维度')
ylabel('降维后第二维度')
string = {'聚类可视化'};
title(string)
grid on