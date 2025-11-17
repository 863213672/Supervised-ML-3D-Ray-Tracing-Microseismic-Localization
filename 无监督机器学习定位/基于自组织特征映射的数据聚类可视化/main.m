%%  清空环境变量
clc
clear all
close all
warning off
%%  导入数据
result = xlsread('数据集1000.xlsx');

%%  参数设置
M  = size(result, 1);          % 样本数目


%%  输入特征
result = result';

%%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%%  建立网络
num_class = 2;                  % 聚类类别数目
net = newsom(p_train, num_class);

%%  设置训练参数
net.trainParam.epochs = 2000;   % 最大迭代次数
net.trainParam.goal = 1e-5;     % 目标训练误差
net.trainParam.lr = 0.01;       % 学习率

%%  训练网络
net = train(net, p_train);

%%  仿真预测
t_sim1 = sim(net, p_train);

%%  反归一化
T_sim1 = vec2ind(t_sim1);

%%  TSNE -- 降维
p_train = p_train';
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
Q=length(find(T_sim1(1,1:1000)==2));
QQ=length(find(T_sim1(1,1001:2000)==1));