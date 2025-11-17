%%  1-DBSCAN
clc
clear all
close all
warning off
%  导入数据
res = xlsread('数据集1000.xlsx');

%  参数设置
Tag = 1;                    % 数据集中是否包含标签
M  = size(res, 1);          % 样本数目

%  输入特征
P_train = res';

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);

%  矩阵转置
p_train = p_train';

%  聚类算法
% 聚类类别数目由下方两个参数共同决定
Epsilon = 0.4;    % Epsilon 邻域
minpts  =  5;     % 核心点正整数所需的最小邻居数
[T_sim1, copt] = dbscan(p_train, Epsilon, minpts); 

%  TSNE -- 降维
pc_train = tsne(p_train);
%%  2-K均值聚类
clc
clear all
close all
warning off

%  导入数据
result = xlsread('数据集.xlsx');

%  参数设置
M  = size(result, 1);          % 样本数目

%  输入特征
result = result';

%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%  矩阵转置
p_train = p_train';

% 聚类算法
num_class = 2;              % 聚类类别数目
[T_sim1, C, sumD] = kmeans(p_train, num_class); 


%  TSNE -- 降维
pc_train = tsne(p_train);
%%  3-K中心点聚类
clear
clc
warning off
%  导入数据
result = xlsread('数据集.xlsx');

%  参数设置
M  = size(result, 1);          % 样本数目

%  输入特征
result = result';

%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%  矩阵转置
p_train = p_train';

%  聚类算法
num_class = 4;              % 聚类类别数目
[T_sim1, C, sumD] = kmedoids(p_train, num_class); 

%  TSNE -- 降维
pc_train = tsne(p_train);

%%  4-层次聚类
clc
clear all
close all
warning off
%  导入数据
res = xlsread('数据集1000.xlsx');

%  参数设置
M  = size(res, 1);          % 样本数目

%  输入特征
P_train = res';

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);

%  矩阵转置
p_train = p_train';
 
%  计算前边点与后边点距离
disVector = pdist(p_train);
 
%  转换成方阵
disMatrix = squareform(disVector);
 
%  确定层次聚类树 
treeCluster = linkage(disMatrix);
 
%  可视化聚类树
dendrogram(treeCluster);
 
%  聚类下标
num_class = 2;              % 聚类类别数目
T_sim1 = cluster(treeCluster, 'maxclust', num_class); 

%  TSNE -- 降维
pc_train = tsne(p_train);

%%  5-谱聚类
clear
clc
warning off

%  导入数据
result = xlsread('数据集.xlsx');

%  参数设置
M  = size(result, 1);          % 样本数目

%  输入特征
result = result';

%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%  矩阵转置
p_train = p_train';

%  聚类算法
num_class = 4;              % 聚类类别数目
[T_sim1, C, sumD] = spectralcluster(p_train, num_class); 

%  TSNE -- 降维
pc_train = tsne(p_train);

%%  6-自组织映射
clc
clear all
close all
warning off
%  导入数据
result = xlsread('数据集1000.xlsx');

%  参数设置
M  = size(result, 1);          % 样本数目


%  输入特征
result = result';

%  数据归一化
[p_train, ps_input] = mapminmax(result, 0, 1);

%  建立网络
num_class = 2;                  % 聚类类别数目
net = newsom(p_train, num_class);

%  设置训练参数
net.trainParam.epochs = 2000;   % 最大迭代次数
net.trainParam.goal = 1e-5;     % 目标训练误差
net.trainParam.lr = 0.01;       % 学习率

%  训练网络
net = train(net, p_train);

%  仿真预测
t_sim1 = sim(net, p_train);

%  反归一化
T_sim1 = vec2ind(t_sim1);

%  TSNE -- 降维
p_train = p_train';
pc_train = tsne(p_train);


