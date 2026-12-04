% Makenzie Adcock
% SOLAR LAB - Deflectometry
% Phase Map Analysis From Videos

clear;
close all;
clc;

%% Load Videos

refVid = VideoReader('12-3 results\40ref_video.mp4');
objVid = VideoReader('12-3 results\40object_video.mp4');

%% Time locations (middle of each 3-second pattern)

times = [ ...
    1.5 ...
    4.5 ...
    7.5 ...
    10.5 ...
    13.5 ...
    16.5 ...
    19.5 ...
    22.5 ];

%% -----------------------
% Reference Horizontal
%% -----------------------

I = cell(1,4);

for k = 1:4

    refVid.CurrentTime = times(k);

    frame = readFrame(refVid);

    frame = rgb2gray(frame);

    I{k} = double(frame);

end

phi_h_r = atan2(I{4}-I{2}, I{1}-I{3});

figure;
imagesc(phi_h_r);
axis image;
colorbar;
title('\phi_{h,r}');

%% -----------------------
% Reference Vertical
%% -----------------------

V = cell(1,4);

for k = 1:4

    refVid.CurrentTime = times(k+4);

    frame = readFrame(refVid);

    frame = rgb2gray(frame);

    V{k} = double(frame);

end

phi_v_r = atan2(V{4}-V{2}, V{1}-V{3});

figure;
imagesc(phi_v_r);
axis image;
colorbar;
title('\phi_{v,r}');

%% -----------------------
% Object Vertical
%% -----------------------

A = cell(1,4);

for k = 1:4

    objVid.CurrentTime = times(k+4);

    frame = readFrame(objVid);

    frame = rgb2gray(frame);

    A{k} = double(frame);

end

phi_v_o = atan2(A{4}-A{2}, A{1}-A{3});

figure;
imagesc(phi_v_o);
axis image;
colorbar;
title('\phi_{v,o}');

%% -----------------------
% Object Horizontal
%% -----------------------

objH = cell(1,4);

for k = 1:4

    objVid.CurrentTime = times(k);

    frame = readFrame(objVid);

    frame = rgb2gray(frame);

    objH{k} = double(frame);

end

phi_h_o = atan2(objH{4}-objH{2}, objH{1}-objH{3});

figure;
imagesc(phi_h_o);
axis image;
colorbar;
title('\phi_{h,o}');

%% Phase Difference

rho_v = -angle(exp(1i*(phi_v_o - phi_v_r)));

rho_h = -angle(exp(1i*(phi_h_o - phi_h_r)));

%% Surface Normals

norm_factor = sqrt(rho_v.^2 + rho_h.^2 + 1);

n_x = rho_v ./ norm_factor;
n_y = rho_h ./ norm_factor;
n_z = 1 ./ norm_factor;

%% RGB Normal Map

R = (n_x + 1)/2;
G = (n_y + 1)/2;
B = (n_z + 1)/2;

normal_map = cat(3,R,G,B);

figure;
imshow(normal_map);
title('40 Fringe Normal Map');

%% Vector Plot

[rows, cols] = size(n_x);

x1 = round(0.25*cols);
x2 = round(0.95*cols);

y1 = round(0.25*rows);
y2 = round(0.95*rows);

step = 20;

nx_crop = n_x(y1:step:y2 , x1:step:x2);
ny_crop = n_y(y1:step:y2 , x1:step:x2);
nz_crop = n_z(y1:step:y2 , x1:step:x2);

[Xq,Yq] = meshgrid( ...
    x1:step:x2 , ...
    y1:step:y2);

Zq = zeros(size(Xq));

figure;

quiver3( ...
    Xq,Yq,Zq,...
    nx_crop,...
    ny_crop,...
    nz_crop);

axis equal;

xlabel('x [pixels]');
ylabel('y [pixels]');
zlabel('Normal z-component');

title('40 Fringe Surface Normals');

view(3);