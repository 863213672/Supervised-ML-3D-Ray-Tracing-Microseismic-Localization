%% 所有定位点的聚类结果存放在一个excel中，一个定位点对应1行。每个定位点的坐标对应一个txt，要的是筛选后的坐标
clc
clear all
close all
%% 
A=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\聚类后类别.xlsx'); % 聚类后的类别，2聚类；
D=zeros(size(A,1),5000);% 5000要大于波速的范围；
for i=1:size(A,1)  
    j=0;
     B=find(A(i,:)==1);% 找到聚类结果中1的位置；
     C=find(A(i,:)==2);% 找到聚类结果中2的位置；
     BB=length(B);% 找到聚类结果中1的数量；
     CC=length(C);% 找到聚类结果中2的数量；
     if BB>CC
         for ii=1:BB
             j=j+1;
             D(i,j)=A(i,B(ii));% 将聚类结果中多的那一类的位置放到D中；
         end  
     end
     
      if CC>BB
         for ii=1:CC
             j=j+1;
             D(i,j)=A(i,C(ii));% 将聚类结果中多的那一类的位置放到D中；
         end  
     end
     
end
 xlswrite('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\多的那一类的位置.xlsx',D);% 多的那一类的位置；
%% 每一行对应一个txt，根据每一行的数值从各个txt文件中提取相应的坐标
A=xlsread('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\多的那一类的位置.xlsx'); % 多的那一类的位置；
fileFolder=fullfile('D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.txt'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置
for i = 1:length(fileNames)
    filename=['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    XX=readtable(filename);                                      % 读取全部txt事件数据
    X=table2array(XX); 
    C=[];
    BB=[];
    BB=length(find(A(i,:)>0));% 需要提取的个数
    for ii=1:BB
        C(ii,:)=X(A(ii),:);% 提取后的坐标
    end
    xlswrite(['D:\00000\1paper\4联合到时差理论与机器学习的微震定位算法研究-校园实验\AE\无监督机器学习定位\',char(fileNames(i)),'.xlsx'],C);     % 以原来的名字命名，并在名字后面加上4；
end
