%%  清空环境变量
clc
clear all
close all
warning off
%%  计算标准差，并筛选数据
aresult = xlsread('数据集1000.xlsx');
for i=1:size(aresult,2)
    biaozhuncha(i,1)=std(aresult(:,i));
    junzhi(i,1)=mean(aresult(:,i));
end
for ai=1:size(aresult,1)
    for bi=1:size(aresult,2)
    if abs(aresult(ai, bi)-junzhi(bi,1))>1.5*biaozhuncha(bi,1)
        A(ai,bi)=0;
    else
        A(ai,bi)=1;
    end
    end 
end
%% 
for ci=1:size(A,1)
    B(ci,1)=sum(A(ci,:));
    if B(ci,1)<size(A,2)
        C(ci,1)=0;
    else
        C(ci,1)=1;
    end
end

j=0;
for di=1:size(C,1)
    if C(di,1)==1
        j=j+1;
        res(j,:)=aresult(di,:);
        D(j,1)=di;
    end
end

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
T_sim1=T_sim1';
Z(:,1)=T_sim1;
Z(:,2:3)=pc_train;
Z(:,4)=D;



