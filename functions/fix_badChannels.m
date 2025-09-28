function feature_fixed=fix_badChannels(feature)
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
feature_shaped=zeros(33,25);
for i=4:11
    for j=4:11
        feature_shaped(i,j)=feature(layout1(i-3,j-3));
    end
end
for i=4:11
    for j=15:22
        feature_shaped(i,j)=feature(layout2(i-3,j-14));
    end
end
for i=15:19
    for j=7:19
        feature_shaped(i,j)=feature(layout3(i-14,j-6));
    end
end
for i=23:30
    for j=4:11
        feature_shaped(i,j)=feature(layout4(i-22,j-3));
    end
end
for i=23:30
    for j=15:22
        feature_shaped(i,j)=feature(layout5(i-22,j-14));
    end
end
feature_line=reshape(feature,[1,numel(feature)]);
tempThr1 = mean(feature_line) + 3*std(feature_line);
tempThr2 = mean(feature_line) - 3*std(feature_line);
[badRow,badCol] = find((feature_shaped>tempThr1 | feature_shaped<tempThr2) & feature_shaped ~= 0);
if (isempty(badRow))
    all_good=1;
else
    for numBad = 1: length(badRow)
        badChannelReplaceTemp=[];
        badChannelReplaceTempCheck=[];
        row=badRow(numBad);
        col=badCol(numBad);
        
        if isempty(badChannelReplaceTemp)
            newColRow = [row-1,col-1;row-1,col;row-1,col+1;row,col-1;row,col+1;row+1,col-1;row+1,col;row+1,col+1];
            
            nnn=1;
            for n_new = 1:size(newColRow,1)
                if(feature_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = feature_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(nnn) = badChannelReplaceTempCheck;
                        nnn=nnn+1;
                    end
                end
            end
        end
        
        if isempty(badChannelReplaceTemp)
            newColRow = [row-2,col-2;row-2,col-1;row-2,col;row-2,col+1;row-2,col+2;
                row-1,col-2;row-1,col+2;
                row,col-2;row,col+2;
                row+1,col-2;row+1,col+2;
                row+2,col-2;row+2,col-1;row+2,col;row+2,col+1;row+2,col+2];
            
            nnn=1;
            for n_new = 1:size(newColRow,1)
                if(feature_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = feature_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(nnn) = badChannelReplaceTempCheck;
                        nnn=nnn+1;
                    end
                end
            end
        end
        
        if isempty(badChannelReplaceTemp)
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
                if(feature_shaped(newColRow(n_new,1),newColRow(n_new,2))~=0)
                    badChannelReplaceTempCheck = feature_shaped(newColRow(n_new,1),newColRow(n_new,2));
                    if (badChannelReplaceTempCheck<=tempThr1 & badChannelReplaceTempCheck>=tempThr2)
                        badChannelReplaceTemp(nnn) = badChannelReplaceTempCheck;
                        nnn=nnn+1;
                    end
                end
            end
        end
        
        badChannelReplaceTemp(find(badChannelReplaceTemp==0))=[];
        if isempty(badChannelReplaceTemp)
            badChannelReplaceTemp=0;
        end
        if (row>3 && row<12 && col>3 && col<12)
            feature_line(layout1(row-3,col-3))=mean(badChannelReplaceTemp);
        elseif (row>3 && row<12 && col>14 && col<23)
            feature_line(layout2(row-3,col-14))=mean(badChannelReplaceTemp);
        elseif (row>14 && row<20 && col>6 && col<20)
            feature_line(layout3(row-14,col-6))=mean(badChannelReplaceTemp);
        elseif (row>22 && row<31 && col>3 && col<12)
            feature_line(layout4(row-22,col-3))=mean(badChannelReplaceTemp);
        elseif (row>22 && row<31 && col>14 && col<23)
            feature_line(layout5(row-22,col-14))=mean(badChannelReplaceTemp);
        end
    end
end

feature_fixed=feature_line;
