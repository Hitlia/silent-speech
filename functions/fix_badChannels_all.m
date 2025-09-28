function [rms_fixed,wl_fixed,zc_fixed,ssc_fixed]=fix_badChannels_all(rms,wl,zc,ssc)
layout1= reshape(1:64,8,[])';
for i=1:8
    for j=1:8
        layout2(i,j)=128-(i-1)*8-(j-1);
    end
end
layout3=128+[0 1 2 3 4; 9 8 7 6 5; 10 11 12 13 14; 19 18 17 16 15; 20 21 22 23 24; 29 28 27 26 25; 32 31 30 33 34; ...
    39 38 37 36 35; 40 41 42 43 44; 49 48 47 46 45; 50 51 52 53 54; 59 58 57 56 55; 60 61 62 63 64]';
layout4=192+layout1;
layout5=192+layout2;
rms_shaped=zeros(33,25);
wl_shaped=zeros(33,25);
zc_shaped=zeros(33,25);
ssc_shaped=zeros(33,25);
for i=4:11
    for j=4:11
        rms_shaped(i,j)=rms(layout1(i-3,j-3));
        wl_shaped(i,j)=wl(layout1(i-3,j-3));
        zc_shaped(i,j)=zc(layout1(i-3,j-3));
        ssc_shaped(i,j)=ssc(layout1(i-3,j-3));
    end
end
for i=4:11
    for j=15:22
        rms_shaped(i,j)=rms(layout2(i-3,j-14));
        wl_shaped(i,j)=wl(layout2(i-3,j-14));
        zc_shaped(i,j)=zc(layout2(i-3,j-14));
        ssc_shaped(i,j)=ssc(layout2(i-3,j-14));
    end
end
for i=15:19
    for j=7:19
        rms_shaped(i,j)=rms(layout3(i-14,j-6));
        wl_shaped(i,j)=wl(layout3(i-14,j-6));
        zc_shaped(i,j)=zc(layout3(i-14,j-6));
        ssc_shaped(i,j)=ssc(layout3(i-14,j-6));
    end
end
for i=23:30
    for j=4:11
        rms_shaped(i,j)=rms(layout4(i-22,j-3));
        wl_shaped(i,j)=wl(layout4(i-22,j-3));
        zc_shaped(i,j)=zc(layout4(i-22,j-3));
        ssc_shaped(i,j)=ssc(layout4(i-22,j-3));
    end
end
for i=23:30
    for j=15:22
        rms_shaped(i,j)=rms(layout5(i-22,j-14));
        wl_shaped(i,j)=wl(layout5(i-22,j-14));
        zc_shaped(i,j)=zc(layout5(i-22,j-14));
        ssc_shaped(i,j)=ssc(layout5(i-22,j-14));
    end
end
rms_line=reshape(rms,[1,numel(rms)]);
wl_line=reshape(wl,[1,numel(wl)]);
zc_line=reshape(zc,[1,numel(zc)]);
ssc_line=reshape(ssc,[1,numel(ssc)]);
tempThr1 = mean(rms_line) + 3*std(rms_line);
tempThr2 = mean(rms_line) - 3*std(rms_line);
[badRow,badCol] = find((rms_shaped>tempThr1 | rms_shaped<tempThr2) & rms_shaped ~= 0);
if (isempty(badRow))
    all_good=1;
else
    for numBad = 1: length(badRow)
        badChannelReplaceTemp=zeros(4,24);
        change=0;
        badChannelReplaceTempCheck=[];
        row=badRow(numBad);
        col=badCol(numBad);
        
        if (change==0)
            newColRow = [row-1,col-1;row-1,col;row-1,col+1;row,col-1;row,col+1;row+1,col-1;row+1,col;row+1,col+1];
            
            nnn=1;
            for n_new = 1:size(newColRow,1)
                if(rms_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = rms_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(1,nnn) = badChannelReplaceTempCheck;
                        badChannelReplaceTemp(2,nnn) = wl_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(3,nnn) = zc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(4,nnn) = ssc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        nnn=nnn+1;change=1;
                    end
                end
            end
        end
        
        if (change==0)
            newColRow = [row-2,col-2;row-2,col-1;row-2,col;row-2,col+1;row-2,col+2;
                row-1,col-2;row-1,col+2;
                row,col-2;row,col+2;
                row+1,col-2;row+1,col+2;
                row+2,col-2;row+2,col-1;row+2,col;row+2,col+1;row+2,col+2];
            
            nnn=1;
            for n_new = 1:size(newColRow,1)
                if(rms_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = rms_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(1,nnn) = badChannelReplaceTempCheck;
                        badChannelReplaceTemp(2,nnn) = wl_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(3,nnn) = zc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(4,nnn) = ssc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        nnn=nnn+1;change=1;
                    end
                end
            end
        end
        
        if (change==0)
            newColRow = [
                row-3,col-3;row-3,col-2;row-3,col-1;row-3,col;row-3,col+1;row-3,col+2;row-3,col+3;
                row-2,col-3;row-2,col+3;
                row-1,col-3;row-1,col+3;
                row,col-3;row,col+3;
                row+1,col-3;row+1,col+3;
                row+2,col-3;row+2,col+3;
                row+3,col-3;row+3,col-2;row+3,col-1;row+3,col;row+3,col+1;row+3,col+2;row+3,col+3];
            
            nnn=1;
            for n_new = 1:size(newColRow,1)
                if(rms_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = rms_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(1,nnn) = badChannelReplaceTempCheck;
                        badChannelReplaceTemp(2,nnn) = wl_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(3,nnn) = zc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        badChannelReplaceTemp(4,nnn) = ssc_shaped(newColRow(n_new,1),newColRow(n_new,2));
                        nnn=nnn+1;change=1;
                    end
                end
            end
        end
        
%         badChannelReplaceTemp(find(badChannelReplaceTemp==0))=[];
        badChannelReplace= badChannelReplaceTemp(:,1:nnn);
        if isempty(badChannelReplaceTemp)
            badChannelReplace=zeros(4,1);
        end
        if (row>3 && row<12 && col>3 && col<12)
            rms_line(layout1(row-3,col-3))=mean(badChannelReplace(1,:));
            wl_line(layout1(row-3,col-3))=mean(badChannelReplace(2,:));
            zc_line(layout1(row-3,col-3))=mean(badChannelReplace(3,:));
            ssc_line(layout1(row-3,col-3))=mean(badChannelReplace(4,:));
        elseif (row>3 && row<12 && col>14 && col<23)
            rms_line(layout2(row-3,col-14))=mean(badChannelReplace(1,:));
            wl_line(layout2(row-3,col-14))=mean(badChannelReplace(2,:));
            zc_line(layout2(row-3,col-14))=mean(badChannelReplace(3,:));
            ssc_line(layout2(row-3,col-14))=mean(badChannelReplace(4,:));
        elseif (row>14 && row<20 && col>6 && col<20)
            rms_line(layout3(row-14,col-6))=mean(badChannelReplace(1,:));
            wl_line(layout3(row-14,col-6))=mean(badChannelReplace(2,:));
            zc_line(layout3(row-14,col-6))=mean(badChannelReplace(3,:));
            ssc_line(layout3(row-14,col-6))=mean(badChannelReplace(4,:));
        elseif (row>22 && row<31 && col>3 && col<12)
            rms_line(layout4(row-22,col-3))=mean(badChannelReplace(1,:));
            wl_line(layout4(row-22,col-3))=mean(badChannelReplace(2,:));
            zc_line(layout4(row-22,col-3))=mean(badChannelReplace(3,:));
            ssc_line(layout4(row-22,col-3))=mean(badChannelReplace(4,:));
        elseif (row>22 && row<31 && col>14 && col<23)
            rms_line(layout5(row-22,col-14))=mean(badChannelReplace(1,:));
            wl_line(layout5(row-22,col-14))=mean(badChannelReplace(2,:));
            zc_line(layout5(row-22,col-14))=mean(badChannelReplace(3,:));
            ssc_line(layout5(row-22,col-14))=mean(badChannelReplace(4,:));
        end
    end
end

rms_fixed=rms_line;
wl_fixed=wl_line;
zc_fixed=zc_line;
ssc_fixed=ssc_line;
