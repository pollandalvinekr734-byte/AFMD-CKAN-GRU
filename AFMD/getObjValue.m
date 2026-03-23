function fitness=getObjValue(para,signal,value)

%% FMD分解
global cutnum maxiternum fs
filtersize = round(para(1));
modenum = round(para(2));
% 调用FMD
imf = FMD(fs, signal, filtersize, cutnum, modenum, maxiternum);
imf = imf';

%% 选择目标函数
switch value
    %% 包络熵最小
    case 1
        for i = 1:modenum
            amp= abs(hilbert(imf(i,:))); % 对分解得到的IMF分量进行希尔伯特变换，得到幅值
            amp_n = amp/sum(amp);
            feature(i) = -sum(amp_n.*log(amp_n));  % 计算包络熵
        end
        fitness = min(feature); % 适应度函数值，目的就是使该值最小
        
    %% 信息熵最小
    case 2
        for i=1:modenum
            amp=histcounts(imf(i,:));
            amp_n = amp/sum(amp);
            feature(i) = -sum(amp_n.*log(amp_n));  % 计算信息熵
        end
        fitness = min(feature); % 适应度函数值，目的就是使该值最小

    %% 排列熵最小
    case 3
        emb=4; % 排列熵的参数：嵌入维数
        delay =1; % 排列熵的参数：时延
        for i=1:modenum
            feature(i)=PermutationEntropy(imf(i,:), emb, delay);% 调用 函数PermutationEntropy.m 计算每imf的排列熵
        end
        fitness=min(feature); % 适应度函数值，目的就是使该值最小
        
    %% 样本熵最小
    case 4
        emb=4; % 样本熵的参数：嵌入维数
        for i=1:modenum
            r =0.5*std(imf(i,:)); % 样本熵的参数：容限
            feature(i)=SampleEntropy(imf(i,:), emb, r);% 调用 函数SampleEntropy.m 计算每imf的样本熵
        end
        fitness=min(feature); % 适应度函数值，目的就是使该值最小

    %% 能量熵
    case 5
        for i=1:modenum
            E_imf(i)=sqrt(sum(imf(i,:).^2)); % 计算imf的能量熵
        end
        p=E_imf./sum(E_imf);
        feature = -sum(p.*log(p));
        fitness = feature; % 适应度函数值，目的就是使该值最小

    %% 包络峭度因子 
    case 6
        for i=1:modenum
            amp= abs(hilbert(imf(i,:))); % 对分解得到的IMF分量进行希尔伯特变换，得到幅值
            feature(i) = sum(amp.^4)/sqrt(sum(amp.^2)); % 峭度因子
        end
        fitness=min(feature); % 适应度函数值，目的就是使该值最小
        
end
end

function [apen,correlation] = SampleEntropy(data,m,r)
%  Calculate the sample entropy
%  Input:   data: time series;
%           m: embedding dimension;
%           r: std of data;
%  Output:  
%           apen: sample entropy.
% r=r*std(data);
N=length(data);

for i=1:N-m
    Xm(i,:)=data(i:i+m-1);
    Xm1(i,:)=data(i:i+m);
end

correlation(1)=ccount(N,m,Xm,r);
correlation(2)=ccount(N,m+1,Xm1,r);
apen = log(correlation(1)/correlation(2));
end

function correlation = ccount(N,m,Xm,r)
set = 0;
count = 0;
counter = 0;

for i=1:N-m
    current_window =Xm(i,:); 
    for j=1:N-m
        sliding_window =Xm(j,:);
        if (i~=j)
            for k=1:m
                if((abs(current_window(k)-sliding_window(k))>r) && set == 0)
                    set = 1;  
                end
            end
            if(set==0&&i~=j) 
               count = count+1; 
            end
          set = 0; 
        end 
    end 
       counter(i)=count/(N-m-1);
       count=0;
end

correlation = ((sum(counter))/(N-m));
end

function [apen] = PermutationEntropy(data,m,t)
%  Calculate the permutation entropy
%  Input:   data: time series;
%           m: order of permuation entropy;
%           t: time delay of permuation entropy;
%  Output:  
%           apen: permuation entropy.

N = length(data);
permlist = perms(1:m);
c(1:length(permlist))=0;
    
 for i=1:N-t*(m-1)
     [~,iv]=sort(data(i:t:i+t*(m-1)));
     for jj=1:length(permlist)
         if (abs(permlist(jj,:)-iv))==0
             c(jj) = c(jj) + 1 ;
         end
     end
 end

hist = c; 
c=hist(find(hist~=0));
p = c/sum(c);
pe = -sum(p .* log(p));
% normalized
apen=pe/log(factorial(m));
end