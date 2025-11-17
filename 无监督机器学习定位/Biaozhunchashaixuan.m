%% 一个定位点对应一个文件，这个文件内有多个定位点，每个定位点对应一个波速（一个定位点对应1行），要的是筛选后的坐标
clc
clear all
close all
fileFolder=fullfile('E:\2 谢桥矿数据\3 谢桥矿有效波形训练数据\7 6基础上的事件波形-采样点1500-6499\1 原始事件波形-9993-阈值2.5开始-txt');                % fileFolder是各个文件的文件夹路径；
dirOutput=dir(fullfile(fileFolder,'*.txt'));                           % diroutput是各个文件的多种信息：包括文件名、文件所在文件夹、日期、字节等；
fileNames={dirOutput.name};                                            % fileNames是各个文件的名字，此刻名字以行的形式放置；
fileNames=fileNames';                                                  % fileNames是各个文件的名字，此刻名字以列的形式放置
a=3;      % 标准差的倍数
for i = 1:length(fileNames)
    filename=['E:\2 谢桥矿数据\3 谢桥矿有效波形训练数据\7 6基础上的事件波形-采样点1500-6499\1 原始事件波形-9993-阈值2.5开始-txt\',char(fileNames(i))];           % filename是某个excel文件的路径加其名字；
    X=[];
    E=[];
    XX=readtable(filename);                                      % 读取全部txt事件数据
    X=table2array(XX);      
    A=std(X(:,1));% X坐标的标准差
    B=std(X(:,2));% Y坐标的标准差
    C=std(X(:,3));% Z坐标的标准差
    b=a*A;% 标准差的倍数
    c=a*B;% 标准差的倍数
    d=a*C;% 标准差的倍数
 for ii=1:size(X,1)
     if sum(abs(X(ii,1))+abs(X(ii,2))+abs(X(ii,3)))>0
   
        if X(ii,1)>b % 大于a倍的标准差就剔除
           X(ii,1:3)=0;
        end
        
        if X(ii,2)>c% 大于a倍的标准差就剔除
           X(ii,1:3)=0;
        end
        
        if X(ii,3)>d% 大于a倍的标准差就剔除
           X(ii,1:3)=0;
        end
         
     end
 end
 
 j=0;
 for ai=1:size(X,1)
      if sum(abs(X(ai,1))+abs(X(ai,2))+abs(X(ai,3)))>0
          j=j+1;
          E(j,:)=X(ai,:);
      end
    xlswrite(['C:\Users\Administrator\Desktop\2\',char(fileNames(i)),'.xlsx'],E);     % 以原来的名字命名，并在名字后面加上4；
end
