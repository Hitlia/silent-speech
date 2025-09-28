function feature_shaped=get_shape(feature)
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
feature_shaped=zeros(21,16);
for i=1:8
    for j=1:8
        feature_shaped(i,j)=feature(layout1(i,j));
    end
end
for i=1:8
    for j=9:16
        feature_shaped(i,j)=feature(layout2(i,j-8));
    end
end
for i=9:13
    for j=2:14
        feature_shaped(i,j)=feature(layout3(i-8,j-1));
    end
end
for i=14:21
    for j=1:8
        feature_shaped(i,j)=feature(layout4(i-13,j));
    end
end
for i=14:21
    for j=9:16
        feature_shaped(i,j)=feature(layout5(i-13,j-8));
    end
end