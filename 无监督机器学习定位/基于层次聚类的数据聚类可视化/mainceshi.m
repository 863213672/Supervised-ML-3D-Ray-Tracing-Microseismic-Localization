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
Q=length(find(T_sim1(1:271,1)==2));
QQ=length(find(T_sim1(272:609,1)==1));
T_sim1=T_sim1';
Z(:,1)=T_sim1;
Z(:,2:3)=pc_train;
Z(:,4)=D;



