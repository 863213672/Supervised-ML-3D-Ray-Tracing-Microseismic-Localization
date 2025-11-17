%% 1 随机深林================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\4个不同训练检测数据合并\检测数据（先放不同波速，再放不同到时）\带坐标\x\合并.xlsx');
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.xlsx'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置                                                                % VG刚开始是空的；
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    X=xlsread(filename);                                      % 读取全部txt事件数据                              
    res((i-1)*size(X,1)+1:i*size(X,1),:)=X;
end
zhangyunpeng=size(res,1);
wangdingxuan=size(jiance,1);
res(zhangyunpeng+1:zhangyunpeng+wangdingxuan,:)=jiance;

%  划分训练集和测试集
P_train = res(1: 2640000, 1: 12)';
T_train = res(1: 2640000, 13)';
M = size(P_train, 2);

P_test = res(2640001: end, 1: 12)';
T_test = res(2640001: end, 13)';
N = size(P_test, 2);

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);
p_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  转置以适应模型
p_train = p_train'; p_test = p_test';
t_train = t_train'; t_test = t_test';

%  训练模型
trees = 100;                                      % 决策树数目
leaf  = 5;                                        % 最小叶子数
OOBPrediction = 'on';                             % 打开误差图
OOBPredictorImportance = 'on';                    % 计算特征重要性
Method = 'regression';                            % 分类还是回归
net = TreeBagger(trees, p_train, t_train, 'OOBPredictorImportance', OOBPredictorImportance,...
      'Method', Method, 'OOBPrediction', OOBPrediction, 'minleaf', leaf);
importance = net.OOBPermutedPredictorDeltaError;  % 重要性

%  仿真测试
t_sim1 = predict(net, p_train);
t_sim2 = predict(net, p_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);
%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1')^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2')^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1' - T_train)) ./ M;
mae2 = sum(abs(T_sim2' - T_test )) ./ N;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1' - T_train) ./ M ;
mbe2 = sum(T_sim2' - T_test ) ./ N ;

disp(['训练集数据的MBE为：', num2str(mbe1)])
disp(['测试集数据的MBE为：', num2str(mbe2)])

zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test');%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-总机器学习训练检测结果-RF.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-误差绝对值-RF.xlsx',wang);
%% 2 卷积神经网络================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\4个不同训练检测数据合并\检测数据（先放不同波速，再放不同到时）\带坐标\x\合并.xlsx');
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.xlsx'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置                                                                % VG刚开始是空的；
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    X=xlsread(filename);                                      % 读取全部txt事件数据                              
    res((i-1)*size(X,1)+1:i*size(X,1),:)=X;
end
zhangyunpeng=size(res,1);
wangdingxuan=size(jiance,1);
res(zhangyunpeng+1:zhangyunpeng+wangdingxuan,:)=jiance;

%  划分训练集和测试集
P_train = res(1: 2640000, 1: 12)';
T_train = res(1: 2640000, 13)';
M = size(P_train, 2);

P_test = res(2640001: end, 1: 12)';
T_test = res(2640001: end, 13)';
N = size(P_test, 2);

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);
p_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  数据平铺
%   将数据平铺成1维数据只是一种处理方式
%   也可以平铺成2维数据，以及3维数据，需要修改对应模型结构
%   但是应该始终和输入层数据结构保持一致
p_train =  double(reshape(p_train, 12, 1, 1, M));
p_test  =  double(reshape(p_test , 12, 1, 1, N));
t_train =  double(t_train)';
t_test  =  double(t_test )';


%  构造网络结构
layers = [
 imageInputLayer([12, 1, 1])                         % 输入层 输入数据规模[7, 1, 1]
 
 convolution2dLayer([3, 1], 16, 'Padding', 'same')  % 卷积核大小 3*1 生成16张特征图
 batchNormalizationLayer                            % 批归一化层
 reluLayer                                          % Relu激活层
 
 maxPooling2dLayer([2, 1], 'Stride', [1, 1])        % 最大池化层 池化窗口 [2, 1] 步长 [1, 1]

 convolution2dLayer([3, 1], 32, 'Padding', 'same')  % 卷积核大小 3*1 生成32张特征图
 batchNormalizationLayer                            % 批归一化层
 reluLayer                                          % Relu激活层

 dropoutLayer(0.1)                                  % Dropout层
 fullyConnectedLayer(1)                             % 全连接层
 regressionLayer];                                  % 回归层

%  参数设置
options = trainingOptions('sgdm', ...      % SGDM 梯度下降算法
    'MiniBatchSize', 32, ...               % 批大小,每次训练样本个数 32
    'MaxEpochs', 1200, ...                 % 最大训练次数 1200
    'InitialLearnRate', 1e-2, ...          % 初始学习率为0.01
    'LearnRateSchedule', 'piecewise', ...  % 学习率下降
    'LearnRateDropFactor', 0.1, ...        % 学习率下降因子
    'LearnRateDropPeriod', 800, ...        % 经过 800 次训练后 学习率为 0.01 * 0.1
    'Shuffle', 'every-epoch', ...          % 每次训练打乱数据集
    'Plots', 'training-progress', ...      % 画出曲线
    'Verbose', false);


%  训练模型
net = trainNetwork(p_train, t_train, layers, options);

%  模型预测
t_sim1 = predict(net, p_train);
t_sim2 = predict(net, p_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);

%  绘制网络分析图
analyzeNetwork(layers)

%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1')^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2')^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1' - T_train)) ./ M ;
mae2 = sum(abs(T_sim2' - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1' - T_train) ./ M ;
mbe2 = sum(T_sim2' - T_test ) ./ N ;

disp(['训练集数据的MBE为：', num2str(mbe1)])
disp(['测试集数据的MBE为：', num2str(mbe2)])

zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test');%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-总机器学习训练检测结果-卷积神经网络.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-误差绝对值-卷积神经网络.xlsx',wang);

%% 3 长短期记忆网络================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\4个不同训练检测数据合并\检测数据（先放不同波速，再放不同到时）\带坐标\x\合并.xlsx');
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.xlsx'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置                                                                % VG刚开始是空的；
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    X=xlsread(filename);                                      % 读取全部txt事件数据                              
    res((i-1)*size(X,1)+1:i*size(X,1),:)=X;
end
zhangyunpeng=size(res,1);
wangdingxuan=size(jiance,1);
res(zhangyunpeng+1:zhangyunpeng+wangdingxuan,:)=jiance;

%  划分训练集和测试集
P_train = res(1: 2640000, 1: 12)';
T_train = res(1: 2640000, 13)';
M = size(P_train, 2);

P_test = res(2640001: end, 1: 12)';
T_test = res(2640001: end, 13)';
N = size(P_test, 2);

%  数据归一化
[P_train, ps_input] = mapminmax(P_train, 0, 1);
P_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  数据平铺
P_train =  double(reshape(P_train, 12, 1, 1, M));
P_test  =  double(reshape(P_test , 12, 1, 1, N));

t_train = t_train';
t_test  = t_test' ;

%  数据格式转换
for i = 1 : M
    p_train{i, 1} = P_train(:, :, 1, i);
end

for i = 1 : N
    p_test{i, 1}  = P_test( :, :, 1, i);
end

%  创建模型
layers = [
    sequenceInputLayer(12)               % 建立输入层
    
    lstmLayer(4, 'OutputMode', 'last')  % LSTM层
    reluLayer                           % Relu激活层
    
    fullyConnectedLayer(1)              % 全连接层
    regressionLayer];                   % 回归层
 
%  参数设置
options = trainingOptions('adam', ...      % Adam 梯度下降算法
    'MaxEpochs', 1500, ...                 % 最大迭代次数1500
    'InitialLearnRate', 0.01, ...          % 初始学习率为 0.01
    'LearnRateSchedule', 'piecewise', ...  % 学习率下降
    'LearnRateDropFactor', 0.1, ...        % 学习率下降因子
    'LearnRateDropPeriod', 1200, ...       % 经过 1200 次训练后 学习率为 0.01 * 0.1
    'Shuffle', 'every-epoch', ...          % 每次训练打乱数据集
    'Plots', 'training-progress', ...      % 画出曲线
    'Verbose', false);

%  训练模型
net = trainNetwork(p_train, t_train, layers, options);

%  仿真预测
t_sim1 = predict(net, p_train);
t_sim2 = predict(net, p_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);

%  查看网络结构
analyzeNetwork(net)
%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1')^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2')^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1' - T_train)) ./ M ;
mae2 = sum(abs(T_sim2' - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1' - T_train) ./ M ;
mbe2 = sum(T_sim2' - T_test ) ./ N ;

disp(['训练集数据的MBE为：', num2str(mbe1)])
disp(['测试集数据的MBE为：', num2str(mbe2)])
zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test');%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-总机器学习训练检测结果-长短期记忆网络.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-误差绝对值-长短期记忆网络.xlsx',wang);
%% 4 WOA-RF
warning off             % 关闭报警信息
clc
clear all
close all
outdim=1;
addpath('RegRF\')
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\4个不同训练检测数据合并\检测数据（先放不同波速，再放不同到时）\带坐标\x\合并.xlsx');
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.xlsx'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置                                                                % VG刚开始是空的；
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    X=xlsread(filename);                                      % 读取全部txt事件数据                              
    res((i-1)*size(X,1)+1:i*size(X,1),:)=X;
end
zhangyunpeng=size(res,1);
wangdingxuan=size(jiance,1);
res(zhangyunpeng+1:zhangyunpeng+wangdingxuan,:)=jiance;

%  划分训练集和测试集
P_train = res(1: 2640000, 1: 12)';
T_train = res(1: 2640000, 13)';
M = size(P_train, 2);

P_test = res(2640001: end, 1: 12)';
T_test = res(2640001: end, 13)';
N = size(P_test, 2);

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);
p_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  数据转置
p_train = p_train'; p_test = p_test';
t_train = t_train'; t_test = t_test';

%  参数设置
fun = @getObjValue;                 % 目标函数
dim = 2;                            % 优化参数个数
lb  = [100,  1];                    % 优化参数目标下限（决策树数目，树的深度）
ub  = [800, 12];                    % 优化参数目标上限（决策树数目，树的深度）
pop = 10;                           % 鲸鱼数量
Max_iteration = 30;                 % 最大迭代次数

%  优化算法
[Best_score, Best_pos, curve] = WOA(pop, Max_iteration, lb, ub, dim, fun);

%  获取最优参数
ntree = Best_pos(1, 1);          % number of trees
mtry  = Best_pos(1, 2);          % default is floor(sqrt(size(X,2))

%  建立模型
% extra_options.sampsize = 80; % Size of sample to draw. 
% extra_options.nodesize = 5;  % Minimum size of terminal nodes.
% model = regRF_train(p_train, t_train, ntree, mtry, extra_options);
model = regRF_train(p_train, t_train, ntree, mtry);

%  特征重要性
importance = model.importance';

%  仿真测试
t_sim1 = regRF_predict(p_train, model);
t_sim2 = regRF_predict(p_test , model);

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);


%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1')^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2')^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1' - T_train)) ./ M ;
mae2 = sum(abs(T_sim2' - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1' - T_train) ./ M ;
mbe2 = sum(T_sim2' - T_test ) ./ N ;


zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test');%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-总机器学习训练检测结果-WOARF.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-误差绝对值-WOARF.xlsx',wang);
%%  5 DNN
warning off             % 关闭报警信息
clc
clear all
close all
outdim=1;
addpath('RegRF\')
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\4个不同训练检测数据合并\检测数据（先放不同波速，再放不同到时）\带坐标\x\合并.xlsx');
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.xlsx'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置                                                                % VG刚开始是空的；
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 训练数据获取\2 加上坐标后-分层\x\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    X=xlsread(filename);                                      % 读取全部txt事件数据                              
    res((i-1)*size(X,1)+1:i*size(X,1),:)=X;
end
zhangyunpeng=size(res,1);
wangdingxuan=size(jiance,1);
res(zhangyunpeng+1:zhangyunpeng+wangdingxuan,:)=jiance;

%  数据分析
num_size = 0.7;                              % 训练集占数据集比例
outdim = 1;                                  % 最后一列为输出

f_ = size(res, 2) - outdim;                  % 输入特征维度

%  划分训练集和测试集
P_train = res(1: 2640000, 1: f_)';
T_train = res(1: 2640000, f_ + 1: end)';
M = size(P_train, 2);

P_test = res(2640000 + 1: end, 1: f_)';
T_test = res(2640000 + 1: end, f_ + 1: end)';
N = size(P_test, 2);

%  数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);
p_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  数据平铺
p_train =  double(reshape(p_train, f_, 1, 1, M));
p_test  =  double(reshape(p_test , f_, 1, 1, N));
t_train =  double(t_train)';
t_test  =  double(t_test )';

%  构造网络结构
layers = [
 imageInputLayer([f_, 1, 1])     % 输入层 输入数据规模[f_, 1, 1]
 
 fullyConnectedLayer(6)          % 全连接层
 reluLayer                       % Relu激活层
 
 fullyConnectedLayer(4)          % 全连接层
 reluLayer                       % Relu激活层

 fullyConnectedLayer(4)          % 全连接层
 reluLayer                       % Relu激活层

 fullyConnectedLayer(1)          % 全连接层
 regressionLayer];               % 回归层

%  参数设置
options = trainingOptions('adam', ...      % Adam 梯度下降算法
    'MiniBatchSize', 30, ...               % 批大小,每次训练样本个数30
    'MaxEpochs', 2500, ...                 % 最大训练次数 2500
    'InitialLearnRate', 2e-3, ...          % 初始学习率为 0.002
    'Shuffle', 'every-epoch', ...          % 每次训练打乱数据集
    'Plots', 'training-progress', ...      % 画出曲线
    'Verbose', false);

%  训练模型
net = trainNetwork(p_train, t_train, layers, options);

%  模型预测
t_sim1 = predict(net, p_train);
t_sim2 = predict(net, p_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);

%  绘制网络分析图
analyzeNetwork(layers)


%  相关指标计算
%  R2
R1 = 1 - norm(T_train - T_sim1')^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2')^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

%  MAE
mae1 = sum(abs(T_sim1' - T_train)) ./ M ;
mae2 = sum(abs(T_sim2' -  T_test)) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

%  MBE
mbe1 = sum(T_sim1' - T_train) ./ M ;
mbe2 = sum(T_sim2' -  T_test) ./ N ;

zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test');%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-总机器学习训练检测结果-DNN.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\Five测试结果\分层-误差绝对值-DNN.xlsx',wang);


