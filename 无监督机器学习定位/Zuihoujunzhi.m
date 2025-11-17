%% 所有定位点的聚类结果存放在一个excel中，一个定位点对应1行。每个定位点的坐标对应一个txt，要的是筛选后的坐标
clc
clear all
close all
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.txt'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    E=[];
    XX=readtable(filename);                                      % 读取全部txt事件数据
    X=table2array(XX);      
    A(i,1)=sum(X(:,1))/size(X,1);% x坐标均值
    A(i,2)=sum(X(:,2))/size(X,1);% y坐标均值
    A(i,3)=sum(X(:,3))/size(X,1);% z坐标均值
 end
xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\最终坐标.xlsx',A);
