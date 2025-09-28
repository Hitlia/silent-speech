clear all;
close all;
addpath(genpath('.\functions'));
%% parameter setting
% subject={'GY','JXY','SHJ','WSS','WZH','ZZY'};
subject={'LJY'};
path='E:\processed_data';
day={'1'};
sort1={'silent'}; % change to 'silent' if you need to classify silent tasks
sort2={'vowel','consonant','sentence','irrelative'};
K=6; %6-fold cross-validation
sig_start=0.25;% remove the first 0.25s startup duration.
fs_emg=2048;
zc_ssc_thresh=0.0004;

%% data preparation

data_input=cell(length(subject),K); % 1 sessions, K folds cross-validation in each session
label_input=cell(length(subject),K);
for session=1:length(subject)
    session
    for tt=1:1
        load([path,'\',sort1{1},'\',subject{1,session},day{1},'\',sort2{tt},'\','label.mat']);
        load([path,'\',sort1{1},'\',subject{1,session},day{1},'\',sort2{tt},'\','preprocessed_data.mat']);
        
        INDICES = crossvalind('Kfold',label,K);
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
        
        for j=8:Ntrial % for each trail
            for t=floor(sig_start*fs_emg):floor(step_len*fs_emg):length(preprocessed_data{1,j})-floor(window_len*fs_emg)
                sig=preprocessed_data{1,j}(t+1:t+floor(window_len*fs_emg),:);
                rms_tmp=get_rms(sig,window_len,step_len,fs_emg);
                RMS=fix_and_shaped(rms_tmp);
%                 RMS=get_shape(rms_tmp);
%                 rms_new=RMS(1:8,1:8);
%                 rms_int = interp2(rms_new,6,'cubic');
%                 [row,col] = size(rms_int);
%                 x = 0:100/(col-1):100;
%                 y = 0:100/(row-1):100;
%                 [X,Y] = meshgrid(x,y);
%                 contourf(X,Y,rms_int,100,'Linestyle', 'none', 'Linewidth', 0.001);colorbar;
%                 colormap jet;
                wl_tmp=get_wl(sig,window_len,step_len,fs_emg);
                %                 WL=get_shape(wl_tmp);
                zc_tmp=get_zc(sig,window_len,step_len,zc_ssc_thresh,fs_emg);
                %                 ZC=get_shape(zc_tmp);
                ssc_tmp=get_ssc(sig,window_len,step_len,zc_ssc_thresh,fs_emg);
                %                 SSC=get_shape(ssc_tmp);
%                 [RMS,WL,ZC,SSC]=fix_and_shaped_all(rms_tmp,wl_tmp,zc_tmp,ssc_tmp);
                sig_tensor(:,:,1)=RMS;
                sig_tensor(:,:,2)=WL;
                sig_tensor(:,:,3)=ZC;
                sig_tensor(:,:,4)=SSC;
                sig_tensor=zscore(sig_tensor);
                if(~length(data_input{session,INDICES(j)})) % prepare data for each fold
                    data_input{session,INDICES(j)}=sig_tensor;
                    label_input{session,INDICES(j)}=label(j);
                else
                    data_input{session,INDICES(j)}(:,:,:,end+1)=sig_tensor;
                    label_input{session,INDICES(j)}(end+1)=label(j);
                end
            end
        end
    end
end

%% define the network architecture

layers = [imageInputLayer([21,16,4])
    convolution2dLayer(3,64,'Padding','same') % conv1
    batchNormalizationLayer
    leakyReluLayer(0.1)
    dropoutLayer(0.2)
    maxPooling2dLayer(3,'Stride',2)
    convolution2dLayer(3,64,'Padding','same') % conv2
    batchNormalizationLayer
    leakyReluLayer(0.1)
    dropoutLayer(0.2)
    maxPooling2dLayer(3,'Stride',2)
    fullyConnectedLayer(576) % fullconnect
    fullyConnectedLayer(14) % fullconnect 14 28 10 7
    softmaxLayer % softmax
    classificationLayer];

options = trainingOptions('adam', ...
    'InitialLearnRate',0.001, ...
    'GradientDecayFactor',0.9, ...
    'SquaredGradientDecayFactor',0.999, ...
    'L2Regularization',0.0001, ...
    'MaxEpochs',80, ...
    'MiniBatchSize',256, ...
    'Plots','none')

for session=1:length(subject)
    for testFoldIdx=1:K % K-fold cross-validation
        data_test=data_input{session,testFoldIdx}; % get data and label
        label_test=label_input{session,testFoldIdx};
        train_fold=[1:K];
        train_fold(testFoldIdx)=[];
        data_train=[];
        label_train=[];
        for i=1:length(train_fold) % prepare train data and train label
            data_train=cat(4,data_train,data_input{session,train_fold(i)});% 16X16X192Xnumber of windows
            label_train=[label_train,label_input{session,train_fold(i)}];
        end
        convnet = trainNetwork(data_train,categorical(label_train),layers,options); % train network
        [label_predict,score] = classify(convnet,data_test); % linear discriminant
        label_predict=double(label_predict);label_predict=label_predict';
        accuracy(session,testFoldIdx) = sum(label_predict == label_test)./numel(label_test);
    end
    average_accuracy(session)=mean(accuracy(session,:))
end
average_all=mean(average_accuracy)
save([sort1{1},'_cnn_',sort2{tt},'_feature_fixed.mat'], 'accuracy','average_accuracy','average_all');
% save(['../results/accuracy_',task_type,'_cnn.mat'],'accuracy');