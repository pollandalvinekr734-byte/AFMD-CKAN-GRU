clc
close all
warning off

%% 选取数据
signal = xlsread('Wind farm site 1 (Nominal capacity-99MW)0',1,'M1:M8641');     % 选取Excel数据，一列
plot(signal);
title('原始信号')
set(gcf,'color','w')

%% 设置参数
global cutnum maxiternum fs
cutnum = 5;                           %  频带切割数，可自行设置
maxiternum = 20;                      %  迭代次数，可自行设置
fs = 2e4;                             %  采样频率，可自行设置
lb = [3, 1];                          %  待优化的滤波器大小，模态个数变量下限
ub = [50, cutnum];                    %  待优化的滤波器大小，模态个数变量上限
dim = 2;                              %  优化变量数目
SearchAgents_no = 10;                 %  种群规模
Max_iter = 20;                        %  最大迭代数目
value = 4;
% value=1，目标函数为 包络熵最小
% value=2，目标函数为 信息熵最小
% value=3，目标函数为 排列熵最小
% value=4，目标函数为 样本熵最小
% value=5，目标函数为 能量熵最小
% value=6，目标函数为 包络峭度因子最小
fobj = @(x)getObjValue(x,signal,value); % 调用定义的目标函数

%%  调用ALA函数
[Best_score , Best_pos, Curve, process] = ALA(SearchAgents_no,Max_iter,lb,ub,dim,fobj);

%%  画适应度函数图
figure
plot(Curve);
title('迭代曲线图')
xlabel('迭代次数');
ylabel('适应度值');
set(gcf,'color','w')

%%  画参数变化图
figure
subplot(1, 2, 1)
plot(process(:,1))
title('参数变化曲线图')
xlabel('迭代次数/次')
ylabel('滤波器大小')

subplot(1, 2, 2)
plot(process(:,2))
title('参数变化曲线图')
xlabel('迭代次数/次')
ylabel('模态个数')
set(gcf,'color','w')

%%  输出最佳参数
disp(['FMD最佳参数为: ', num2str(round(Best_pos))]);  %  输出最佳位置
disp(['FMD最佳适应度值为 : ', num2str(Best_score)]);   %  输出最佳适应度值

%%  利用优化后的参数进行FMD分解
filtersize = 47;       %  得到优化算法优化后的滤波器大小
modenum = 3;          %  得到优化算法优化后的模态个数
FMF = FMD(fs, signal, filtersize, cutnum, modenum, maxiternum);
xlswrite('FMD分解结果.xlsx',FMF);
writematrix(FMF, 'FMD分解结果.csv'); 
%%  画其他图片
plot_imf(FMF);