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
for session=1:length(subject)
    session
    for tt=1:1
        load([path,'\',sort1{1},'\',subject{1,session},day{1},'\',sort2{tt},'\','label.mat']);
        load([path,'\',sort1{1},'\',subject{1,session},day{1},'\',sort2{tt},'\','preprocessed_data.mat']);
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
        
        for j=13:Ntrial % for each trail
            for t=floor(sig_start*fs_emg):floor(step_len*fs_emg):length(preprocessed_data{1,j})-floor(window_len*fs_emg)
                sig=preprocessed_data{1,j}(t+1:t+floor(window_len*fs_emg),:);
                rms_tmp=get_rms(sig,window_len,step_len,fs_emg);
                RMS=get_shape(rms_tmp);
                RMS_s=fix_and_shaped(rms_tmp);
                rms_new=RMS(1:8,1:8);
                rms_new_s=RMS_s(1:8,1:8);
                rms_int = interp2(rms_new,6,'cubic');
                rms_int_s = interp2(rms_new_s,6,'cubic');
%                 rms_int=log(rms_int);
                [row,col] = size(rms_int);
                x = 0:100/(col-1):100;
                y = 0:100/(row-1):100;
                [X,Y] = meshgrid(x,y);
                h=figure(1);
                subplot(1,2,1);
                contourf(X,Y,rms_int,100,'Linestyle', 'none', 'Linewidth', 0.001);colorbar;
                colormap jet;
                subplot(1,2,2);
                contourf(X,Y,rms_int_s,100,'Linestyle', 'none', 'Linewidth', 0.001);colorbar;
                colormap jet;                 
            end
        end
    end
end


