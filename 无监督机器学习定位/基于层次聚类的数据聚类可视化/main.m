%%  清空环境变量
clc
clear all
close all
warning off
%%  导入数据
res = xlsread('数据集1000.xlsx');

%%  参数设置
M  = size(res, 1);          % 样本数目

%%  输入特征
P_train = res';

%%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);

%%  矩阵转置
p_train = p_train';
 
%%  计算前边点与后边点距离
disVector = pdist(p_train);
 
%%  转换成方阵
disMatrix = squareform(disVector);
 
%%  确定层次聚类树 
treeCluster = linkage(disMatrix);
 
%%  可视化聚类树
dendrogram(treeCluster);
 
%%  聚类下标
num_class = 2;              % 聚类类别数目
T_sim1 = cluster(treeCluster, 'maxclust', num_class); 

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
Q=length(find(T_sim1(1:1000,1)==2));
QQ=length(find(T_sim1(1001:2000,1)==1));