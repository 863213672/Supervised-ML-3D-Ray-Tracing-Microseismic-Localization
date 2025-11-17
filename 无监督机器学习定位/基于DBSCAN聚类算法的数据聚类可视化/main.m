%%  清空环境变量
clc
clear all
close all
warning off
%%  导入数据
res = xlsread('数据集1000.xlsx');

%%  参数设置
Tag = 1;                    % 数据集中是否包含标签
M  = size(res, 1);          % 样本数目

%%  输入特征
P_train = res';

%%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);

%%  矩阵转置
p_train = p_train';

%%  聚类算法
% 聚类类别数目由下方两个参数共同决定
Epsilon = 0.4;    % Epsilon 邻域
minpts  =  5;     % 核心点正整数所需的最小邻居数
[T_sim1, copt] = dbscan(p_train, Epsilon, minpts); 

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
%% 
Q=length(find(T_sim1(1:1000,1)==1));
QQ=length(find(T_sim1(1001:2000,1)==2));