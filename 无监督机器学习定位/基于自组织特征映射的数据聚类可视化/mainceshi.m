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
        result(j,:)=aresult(di,:);
        D(j,1)=di;
    end
end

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
Q=length(find(T_sim1(1,1:271)==2));
QQ=length(find(T_sim1(1,272:609)==1));
T_sim1=T_sim1';
Z(:,1)=T_sim1;
Z(:,2:3)=pc_train;
Z(:,4)=D;




