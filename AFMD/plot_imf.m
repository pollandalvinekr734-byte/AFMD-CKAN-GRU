function plot_FMF(FMF)
% 输入 FMF 数组即可
% 出图包括：
% 2D-FMF，2D-FMF幅值谱，2D-FMF功率谱，2D-FMF希尔伯特谱
% 3D-FMF，3D-FMF希尔伯特谱

if size(FMF,1)>size(FMF,2)
    FMF=FMF';
end

K=size(FMF,1); % 分解的FMF个数，K个

%% 分解后的FMF图
figure('name','分解图')
for i=1:K
    subplot(K,1,i)
    plot(FMF(i,:),'r','linewidth',1)
    ylabel(['FMF',num2str(i)]);
    axis tight
end
xlim([0 length(FMF)]);
set(gcf,'color','w')

%% 每个FMF的幅值谱
figure('name','幅值谱')
for i=1:K
    y = FMF(i,:); %
    % FFT要求时间序列的长度为2的倍数
    nfft= 2^nextpow2(length(y));% 找出大于y的长度的最大的2的指数值
    fft_x=fft(y,nfft);% 利用FFT得到 幅值分布
    fft_x = fft_x(1:nfft/2); % 因为是对称的，所以取一半
    amp_sp(i,:) =2*abs(fft_x)/nfft; % 求幅值谱
    % 绘图
    subplot(K,1,i)
    plot(amp_sp(i,:) ,'b', 'LineWIdth',1);
    ylabel('幅值');
end
xlabel('频率(Hz)');
set(gcf,'color','w')

%% 3D-FMF分解图
figure
set(gcf,'unit','normalized','position',[0.2,0.3,0.5,0.45]); % 设置图片的位置及大小
x = 1:size(FMF,1);
y = 1:size(FMF,2);
z = FMF(x,:);
[X,Y]=meshgrid(x,y);
plot3(X,Y,z)
grid on
xticklabel = {};
for ii=1:size(FMF,1)
    xticklabel{ii}= ['FMF' num2str(ii)];
end
set(gca,'xtick',1:1:size(FMF,1),'XTickLabel',xticklabel);
view(-20, 40); % 设置三维图像的视角
title('3D分解图')
set(gcf,'color','w')

%% 功率谱
figure('name','功率谱')
for i=1:K
    y = FMF(i,:); %
    % FFT要求时间序列的长度为2的倍数
    nfft= 2^nextpow2(length(y));% 找出大于y的长度的最大的2的指数值
    fft_x=fft(y,nfft);% 利用FFT得到 幅值分布
    fft_x = fft_x(1:nfft/2); % 因为是对称的，所以取一半
    power_sp(i,:)  = (1/nfft) * abs(fft_x).^2;% 求功率谱
    % 绘图
    subplot(K,1,i)
    plot(power_sp(i,:) ,'m','LineWIdth',1);
    ylabel('功率')
    %     title('信号功率谱');
end
xlabel('频率(Hz)');
set(gcf,'color','w')

%% hht谱
% hht谱
% hht的输入数据是 ：数据长度*个数
% 输出，hs-希尔伯特谱，f-频率，t-时间，FMFinsf-FMF的瞬时频率，FMFinse-FMF的瞬时能量
figure('name','hht谱')
subplot 121
hht(FMF',1024,'FrequencyLimits',[0 500])
% 3D-hht谱
subplot 122
[hs,f,t,FMFinsf,FMFinse] = hht(FMF',1024,'FrequencyLimits',[0 500]); 
mesh(t,f,hs,'EdgeColor','none','FaceColor','interp')
colorbar
xlabel('时间(s)')
ylabel('频率(Hz)')
zlabel('瞬时能量Instantaneous Energy')
set(gcf,'position',[200  140  1100  300]) % 设置图片的位置及大小
set(gcf,'color','w')

end