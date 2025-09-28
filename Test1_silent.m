clear all;
close all;
clc;
addpath(genpath('.\functions'));
tic
%%
path='E:\processed_data';
% subject={'GY','JXY','LJY','SHJ','TLK','WJJ','WQ','WSS','ZHY','ZLG','ZZY','ZZZ'};
% subject={'GY','JXY','LJF','LJY','SHJ','TLK','WJJ','WQ','WSN','WSS','WZH','ZHY','ZLG','ZZY','ZZZ'};
subject={'GY','JXY','SHJ','WSS','WZH','ZZY'};
% subject={'GY'};
day={'1'};
sort1={'silent'}; % change to 'silent' if you need to classify silent tasks
sort2={'vowel','consonant','sentence'};
sig_start=0.25;% remove the first 0.25s startup duration.
fs = 2048;
zc_ssc_thresh=0.0004;

for s=1:length(subject)
    s
    for tt=1:3
        load([path,'\',sort1{1},'\',subject{1,s},day{1},'\',sort2{tt},'\','label.mat']);
        load([path,'\',sort1{1},'\',subject{1,s},day{1},'\',sort2{tt},'\','preprocessed_data.mat']);
        Data_Total = {};
        feature = [];%数据分割
        index = 1;
        ch_selection = [1:320];%[65:128] [129:192] [65:192] [65:128 193:256] [129:192 257:320] [1:128 193:256]; 这个参数可以调整不同肌群对于准确度的影响，发现影响巨大�??
        Ntrial=length(label);
        
        task=sort2{tt};
        switch task
            case 'sentence'
                window_len=2.75;
                step_len=2.75;
            otherwise
                window_len=0.75;
                step_len=0.75;
        end
        
        for i = 1:Ntrial
            Data_Total{1,i} = preprocessed_data{1,i}(sig_start*fs+1:end,ch_selection); %同步上升沿中�?1s，�?�择贴片
            rms_tmp=get_rms(Data_Total{1,i},window_len,step_len,fs);
            RMS=reshape(rms_tmp,[1,numel(rms_tmp)]);
%             RMS=fix_badChannels(RMS);
            wl_tmp=get_wl(Data_Total{1,i},window_len,step_len,fs);
            WL=reshape(wl_tmp,[1,numel(wl_tmp)]);
            zc_tmp=get_zc(Data_Total{1,i},window_len,step_len,zc_ssc_thresh,fs);
            ZC=reshape(zc_tmp,[1,numel(zc_tmp)]);
            ssc_tmp=get_ssc(Data_Total{1,i},window_len,step_len,zc_ssc_thresh,fs);
            SSC=reshape(ssc_tmp,[1,numel(ssc_tmp)]);
            [RMS,WL,ZC,SSC]=fix_badChannels_all(RMS,WL,ZC,SSC);
            feature(:,index)=[RMS';WL';ZC';SSC'];
            index =index+1;
        end
        
        %plot(Data_Total{1,1}(:,:)) %这句话可以画信号的时域波�?
        
        pca_active=1;
        predict_label=zeros(1,Ntrial);
        
        for j=1:Ntrial
            feature_test=feature(:,j); %%%% leave one for test
            feature_train=feature;
            feature_train(:,j)=[];  %%%% delete test data, all remaining samples for training, feature_train=Ntrial-1
            
            label_test=label(j);
            label_train=label;
            label_train(j)=[];
            
            dim=size(feature_train,2)-1; %%%% PCA降维 new feature dim=Ntrial-1-1�?
            [feature_train_norm,feature_test_norm]=feature_normalize(feature_train,feature_test,pca_active,dim);
            
            mdl = ClassificationDiscriminant.fit(feature_train_norm',label_train);
            predict_label(j) = predict(mdl, feature_test_norm');
            
            %K 近邻分类�?
            %     mdl = ClassificationKNN.fit(feature_train_norm',label_train,'NumNeighbors',1);
            %     predict_label(j) = predict(mdl, feature_test_norm');
            
            %随机森林分类�?
            %     for nTrees=1:100
            %         B= TreeBagger(nTrees,feature_train_norm',label_train);
            %         predict_label(nTrees,j)= transpose(str2num(cell2mat(predict(B, feature_test_norm'))));
            %     end
            %     B= TreeBagger(100,feature_train_norm',label_train);
            %     predict_label(j)= transpose(str2num(cell2mat(predict(B, feature_test_norm'))));
        end
        %         for nTrees=1:100
        %             accuracy(nTrees)=mean(double((predict_label(nTrees,:)==label)));
        %         end
        %         plot(accuracy);
        accuracy(s,tt)=mean(double((predict_label==label)));
    end
end
average_accuracy=mean(accuracy,1); %每一类的平均准确�?
% save([sort1{1},'_fixed.mat'], 'accuracy','average_accuracy');
toc