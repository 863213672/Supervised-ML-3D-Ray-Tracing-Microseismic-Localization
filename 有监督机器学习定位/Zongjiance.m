%%  1 BP神经网络================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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

%  创建网络
net = newff(p_train, t_train, 5);

%  设置训练参数
net.trainParam.epochs = 1000;     % 迭代次数 
net.trainParam.goal = 1e-6;       % 误差阈值
net.trainParam.lr = 0.01;         % 学习率

%  训练网络
net= train(net, p_train, t_train);

% 仿真测试
t_sim1 = sim(net, p_train);
t_sim2 = sim(net, p_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1 - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2 - T_test ).^2) ./ N);

%  相关指标计算
%  R2
R1 = 1 - norm(T_train - T_sim1)^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test -  T_sim2)^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

%  MAE
mae1 = sum(abs(T_sim1 - T_train)) ./ M ;
mae2 = sum(abs(T_sim2 - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

%  MBE
mbe1 = sum(T_sim1 - T_train) ./ M ;
mbe2 = sum(T_sim2 - T_test ) ./ N ;

disp(['训练集数据的MBE为：', num2str(mbe1)])
disp(['测试集数据的MBE为：', num2str(mbe2)])

%  RMSE
disp(['训练集数据的RMSE为：', num2str(error1)])
disp(['测试集数据的RMSE为：', num2str(error2)])
zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2; 
wang = abs(T_sim2 - T_test)';%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-BP.xlsx',zhang); 
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-BP.xlsx',wang);
%% 2 随机深林================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-RF.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-RF.xlsx',wang);
%% 3 极限学习机================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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

%  创建模型
num_hiddens = 50;        % 隐藏层节点个数
activate_model = 'sig';  % 激活函数
[IW, B, LW, TF, TYPE] = elmtrain(p_train, t_train, num_hiddens, activate_model, 0);

%  仿真测试
t_sim1 = elmpredict(p_train, IW, B, LW, TF, TYPE);
t_sim2 = elmpredict(p_test , IW, B, LW, TF, TYPE);

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1 - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2 - T_test ).^2) ./ N);
%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1)^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2)^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1 - T_train)) ./ M ;
mae2 = sum(abs(T_sim2 - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1 - T_train) ./ M ;
mbe2 = sum(T_sim2 - T_test ) ./ N ;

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
wang = abs(T_sim2 - T_test)';%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-极限学习机.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-极限学习机.xlsx',wang);
%% 4 卷积神经网络================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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
    'MaxEpochs', 100, ...                 % 最大训练次数 1200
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
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-卷积神经网络.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-卷积神经网络.xlsx',wang);

%% 5 长短期记忆网络================================================================================================
warning off             % 关闭报警信息
clc
clear all
close all
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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
    'MaxEpochs', 100, ...                 % 最大迭代次数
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
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-长短期记忆网络.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-长短期记忆网络.xlsx',wang);
%% 6 CNN-LSTM-KDE
warning off             % 关闭报警信息
clc
clear all
close all
outdim=1;
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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
% 将数据平铺成1维数据只是一种处理方式
% 也可以平铺成2维数据，以及3维数据，需要修改对应模型结构
% 但是应该始终和输入层数据结构保持一致
p_train =  double(reshape(p_train, 12, 1, 1, M));
p_test  =  double(reshape(p_test , 12, 1, 1, N));
t_train =  double(t_train)';
t_test  =  double(t_test )';

%  数据格式转换
for i = 1 : M
    Lp_train{i, 1} = p_train(:, :, 1, i);
end

for i = 1 : N
    Lp_test{i, 1}  = p_test( :, :, 1, i);
end
    
%  建立模型
lgraph = layerGraph();                                                 % 建立空白网络结构
tempLayers = [
    sequenceInputLayer([12, 1, 1], "Name", "sequence")                 % 建立输入层，输入数据结构为[f_, 1, 1]
    sequenceFoldingLayer("Name", "seqfold")];                          % 建立序列折叠层
lgraph = addLayers(lgraph, tempLayers);                                % 将上述网络结构加入空白结构中
tempLayers = [
    convolution2dLayer([2, 1], 16, 'Stride', [1, 1], "Name", "conv_1") % 建立卷积层,卷积核大小[2, 1]，16个特征图
    reluLayer("Name", "relu_1")                                        % Relu 激活层
    convolution2dLayer([2, 1], 32, 'Stride', [1, 1], "Name", "conv_2") % 建立卷积层,卷积核大小[2, 1]，32个特征图
    reluLayer("Name", "relu_2")];                                      % Relu 激活层
lgraph = addLayers(lgraph, tempLayers);                                % 将上述网络结构加入空白结构中
tempLayers = [
    sequenceUnfoldingLayer("Name", "sequnfold")                        % 建立序列反折叠层
    flattenLayer("Name", "flatten")                                    % 网络铺平层
    lstmLayer(4, "Name", "lstm", "OutputMode", "last")                 % LSTM层
    fullyConnectedLayer(outdim, "Name", "fc")                          % 全连接层
    regressionLayer("Name", "regressionoutput")];                      % 回归层

lgraph = addLayers(lgraph, tempLayers);                                % 将上述网络结构加入空白结构中
lgraph = connectLayers(lgraph, "seqfold/out", "conv_1");               % 折叠层输出 连接 卷积层输入
lgraph = connectLayers(lgraph, "seqfold/miniBatchSize", "sequnfold/miniBatchSize"); 
                                                                       % 折叠层输出 连接 反折叠层输入          
lgraph = connectLayers(lgraph, "relu_2", "sequnfold/in");              % 激活层输出 连接 反折叠层输入

%  参数设置
options = trainingOptions('adam', ...      % Adam 梯度下降算法
    'MaxEpochs', 100, ...                 % 最大迭代次数
    'InitialLearnRate', 5e-3, ...          % 初始学习率为0.005
    'LearnRateSchedule', 'piecewise', ...  % 学习率下降
    'LearnRateDropFactor', 0.1, ...        % 学习率下降因子 0.1
    'LearnRateDropPeriod', 700, ...        % 经过700次训练后 学习率为 0.005 * 0.1
    'Shuffle', 'every-epoch', ...          % 每次训练打乱数据集
    'Plots', 'training-progress', ...      % 画出曲线
    'Verbose', false);

%  训练模型
[net, Loss] = trainNetwork(Lp_train, t_train, lgraph, options);

%  模型预测
t_sim1 = predict(net, Lp_train);
t_sim2 = predict(net, Lp_test );

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  矩阵转置
T_sim1 = T_sim1'; T_sim2 = T_sim2';

%  均方根误差
error1 = sqrt(sum((T_sim1 - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2 - T_test ).^2) ./ N);

%  显示网络结构
analyzeNetwork(net)

%  相关指标计算
% R2
R1 = 1 - norm(T_train - T_sim1)^2 / norm(T_train - mean(T_train))^2;
R2 = 1 - norm(T_test  - T_sim2)^2 / norm(T_test  - mean(T_test ))^2;

disp(['训练集数据的R2为：', num2str(R1)])
disp(['测试集数据的R2为：', num2str(R2)])

% MAE
mae1 = sum(abs(T_sim1 - T_train)) ./ M ;
mae2 = sum(abs(T_sim2 - T_test )) ./ N ;

disp(['训练集数据的MAE为：', num2str(mae1)])
disp(['测试集数据的MAE为：', num2str(mae2)])

% MBE
mbe1 = sum(T_sim1 - T_train) ./ M ;
mbe2 = sum(T_sim2 - T_test ) ./ N ;

disp(['训练集数据的MBE为：', num2str(mbe1)])
disp(['测试集数据的MBE为：', num2str(mbe2)])

%  计算预测误差
er_1 = abs(T_sim1 - T_train)';
er_2 = abs(T_sim2 - T_test )';

%  误差的高斯拟合
figure;
histfit(er_1, 30, 'kernel');
pd_1 = fitdist(er_1, 'Kernel');

figure;
histfit(er_2, 30, 'kernel');
pd_2 = fitdist(er_2, 'Kernel');

%  不确定度的获取
uB = 1;             % 影响置信范围的参数
alpha = 0.95;       % 置信度的确定
uA_1 = pd_1.BandWidth; 
uA_2 = pd_2.BandWidth; 
u_1 = sqrt(uA_1^2 + uB^2);
u_2 = sqrt(uA_2^2 + uB^2);

%  计算置信区间

% 训练集
C1_upper = T_sim1 + abs(norminv(alpha) * u_1);
C1_lower = T_sim1 - abs(norminv(alpha) * u_1);

% 测试集
C2_upper = T_sim2 + abs(norminv(alpha) * u_2);
C2_lower = T_sim2 - abs(norminv(alpha) * u_2);

zhang(1,1)=R1;
zhang(1,2)=R2;
zhang(1,3)=mae1;
zhang(1,4)=mae2;
zhang(1,5)=mbe1;
zhang(1,6)=mbe2;
zhang(1,7)=error1;
zhang(1,8)=error2;
wang = abs(T_sim2 - T_test)';%  检测数据误差绝对值
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-KDE.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-KDE.xlsx',wang);
%% 7 WOA-RF
warning off             % 关闭报警信息
clc
clear all
close all
outdim=1;
addpath('RegRF\')
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-总机器学习训练检测结果-WOARF.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-WOARF.xlsx',wang);
%% 9卷积神经网络-最小二乘支持向量机
%  清空环境变量
warning off             % 关闭报警信息
close all               % 关闭开启的图窗
clear                   % 清空变量
clc                     % 清空命令行

%  添加路径
addpath('LSSVM_ToolBox\')
outdim=1;
addpath('RegRF\')
jiance=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\0 检测数据获取\3 加上坐标后-分层\x-检测数据.xlsx');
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

%  数据分析
f_ = size(res, 2) - outdim;                  % 输入特征维度
num_train_s=2640000;
%  划分训练集和测试集
P_train = res(1: num_train_s, 1: f_)';
T_train = res(1: num_train_s, f_ + 1: end)';
M = size(P_train, 2);

P_test = res(num_train_s + 1: end, 1: f_)';
T_test = res(num_train_s + 1: end, f_ + 1: end)';
N = size(P_test, 2);

% 数据归一化
[p_train, ps_input] = mapminmax(P_train, 0, 1);
p_test = mapminmax('apply', P_test, ps_input);

[t_train, ps_output] = mapminmax(T_train, 0, 1);
t_test = mapminmax('apply', T_test, ps_output);

%  数据平铺
%   将数据平铺成1维数据只是一种处理方式
%   也可以平铺成2维数据，以及3维数据，需要修改对应模型结构
%   但是应该始终和输入层数据结构保持一致
p_train =  double(reshape(p_train, f_, 1, 1, M));
p_test  =  double(reshape(p_test , f_, 1, 1, N));
t_train =  double(t_train)';
t_test  =  double(t_test )';

%  构造网络结构
layers = [
 imageInputLayer([f_, 1, 1], "Name", "Input")     % 输入层 输入数据规模[f_, 1, 1]
 
 convolution2dLayer([3, 1], 16, "Name", "Conv1")  % 卷积核大小 3*1 生成16张特征图
 batchNormalizationLayer("Name", "BN1")           % 批归一化层
 reluLayer("Name", "Relu1")                       % Relu激活层
 
 convolution2dLayer([3, 1], 32, "Name", "Conv2")  % 卷积核大小 3*1 生成32张特征图
 batchNormalizationLayer("Name", "BN2")           % 批归一化层
 reluLayer("Name", "Relu2")                       % Relu激活层

 dropoutLayer(0.5, "Name", "dorpout")             % Dropout层
 fullyConnectedLayer(1, "Name", "full_1")         % 全连接层
 regressionLayer];                                % 回归层

%  参数设置
options = trainingOptions('adam', ...      % Adam 梯度下降算法
    'MaxEpochs', 500, ...                  % 最大训练次数 500
    'InitialLearnRate', 1e-2, ...          % 初始学习率为0.01
    'LearnRateSchedule', 'piecewise', ...  % 学习率下降
    'LearnRateDropFactor', 0.1, ...        % 学习率下降因子 0.1
    'LearnRateDropPeriod', 400, ...        % 经过400次训练后 学习率为 0.01 * 0.1
    'Shuffle', 'every-epoch', ...          % 每次训练打乱数据集
    'Plots', 'training-progress', ...      % 画出曲线
    'Verbose', false);

%  训练模型
net = trainNetwork(p_train, t_train, layers, options);

%  提取特征
layer = 'Relu2';
p_train = activations(net, p_train, layer, 'OutputAs', 'rows');
p_test  = activations(net, p_test , layer, 'OutputAs', 'rows');

%  类型转换
p_train = double(p_train); p_test = double(p_test);
t_train = double(t_train); t_test = double(t_test);

%  参数设置
type       = 'f';                % 模型类型f回归，c分类
kernel     = 'RBF_kernel';       % RBF 核函数  
%             poly_kernel        % 多项式核函数 
%             MLP_kernel         % 多层感知机核函数
%             lin_kernel         % 线性核函数
proprecess = 'preprocess';       % 是否归一化

%  获取最佳参数
gam = 100;    % 核函数参数
sig = 500;    % 惩罚参数

%  建立模型
model = initlssvm(p_train, t_train, type, gam, sig, kernel, proprecess); 

%  训练模型
model = trainlssvm(model);

%  测试模型
t_sim1 = simlssvm(model, p_train);
t_sim2 = simlssvm(model, p_test ); 

%  数据反归一化
T_sim1 = mapminmax('reverse', t_sim1, ps_output);
T_sim2 = mapminmax('reverse', t_sim2, ps_output);

%  均方根误差
error1 = sqrt(sum((T_sim1' - T_train).^2) ./ M);
error2 = sqrt(sum((T_sim2' - T_test ).^2) ./ N);

% 相关指标计算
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
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\卷积神经网络-最小二乘支持向量机训练检测结果-WOARF.xlsx',zhang);
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\有监督机器学习定位\检测\分层-误差绝对值-卷积神经网络-最小二乘支持向量机.xlsx',wang);



