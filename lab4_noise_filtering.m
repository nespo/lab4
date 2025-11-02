%% Lab 4: Noise and Filtering (Image Processing — DSP)
% Learning outcomes
% - Model common noise types (Gaussian, salt-and-pepper).
% - Measure mean-square error (MSE) and signal-to-noise ratio (SNR).
% - Compare mean, median, and Gaussian filters for noise reduction.
% HOW TO SUBMIT: Include screenshots and short explanations for each section in the GitHub.
% Submit only the GitHub URL.
%
% Tips:
% - This script will auto-create a 'figures' folder and save all figures there.
% - If 'peppers.png' is not found, it will fall back to 'cameraman.tif' (converted to RGB).

close all; clear; clc;

%% --- Setup & image load ---
outdir = fullfile(pwd,'figures');
if ~exist(outdir,'dir'), mkdir(outdir); end

if exist('peppers.png','file')
    I0 = imread('peppers.png');
elseif exist('cameraman.tif','file')
    I0 = repmat(imread('cameraman.tif'),1,1,3);
else
    % Create a synthetic image if neither file exists (safe fallback)
    I0 = repmat(uint8(linspace(0,255,256)), 256, 1);
    I0 = cat(3, I0, I0, I0);
end

I = im2double(rgb2gray(I0));   % grayscale in [0,1]

%% --- 1) Add different noise types ---
rng(0); % for reproducibility
I_gauss = imnoise(I,'gaussian',0,0.01);      % mean=0, var=0.01
I_sp    = imnoise(I,'salt & pepper',0.05);   % density=5%

f1 = figure('Name','Noise Types','Color','w');
montage({I, I_gauss, I_sp}, 'Size', [1 3]);
title('Original | Gaussian noise | Salt & pepper noise');
saveas(f1, fullfile(outdir,'noise_types.png'));

%% --- 2) Simple quality metrics (MSE & SNR) ---
MSE_gauss = immse(I_gauss, I);
MSE_sp    = immse(I_sp, I);

% Define SNR (dB) = 10*log10( signal power / noise power )
% Here we use: signal power = var(I(:)), noise power = MSE
sig_power = var(I(:));
SNR = @(mse) 10*log10(sig_power / mse);

SNR_gauss = SNR(MSE_gauss);
SNR_sp    = SNR(MSE_sp);

fprintf('Before filtering:\n');
fprintf('  Gaussian noise: MSE = %.4f, SNR = %.2f dB\n', MSE_gauss, SNR_gauss);
fprintf('  S&P noise     : MSE = %.4f, SNR = %.2f dB\n', MSE_sp,    SNR_sp);

%% --- 3) Linear filtering (mean / Gaussian) ---
h_avg   = fspecial('average',3);
I_avg_gauss = imfilter(I_gauss, h_avg, 'replicate');
I_avg_sp    = imfilter(I_sp,    h_avg, 'replicate');

h_gauss = fspecial('gaussian', [3 3], 0.7);
I_gf_gauss = imfilter(I_gauss, h_gauss, 'replicate');
I_gf_sp    = imfilter(I_sp,    h_gauss, 'replicate');

f2 = figure('Name','Linear Filters','Color','w');
montage({I_gauss, I_avg_gauss, I_gf_gauss; I_sp, I_avg_sp, I_gf_sp}, 'Size', [2 3]);
title('Top: Gaussian noise → mean vs Gaussian filter | Bottom: S&P noise → mean vs Gaussian filter');
saveas(f2, fullfile(outdir,'linear_filters.png'));

%% --- 4) Non-linear filtering (median) ---
I_med_gauss = medfilt2(I_gauss, [3 3]);
I_med_sp    = medfilt2(I_sp,    [3 3]);

f3 = figure('Name','Median vs Mean','Color','w');
montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss}, 'Size', [2 2]);
title('Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)');
saveas(f3, fullfile(outdir,'median_vs_mean.png'));

%% --- 5) Compare metrics after filtering ---
mse_sp_avg   = immse(I_avg_sp,   I);
mse_sp_med   = immse(I_med_sp,   I);
mse_gn_avg   = immse(I_avg_gauss,I);
mse_gn_med   = immse(I_med_gauss,I);
mse_gn_gf    = immse(I_gf_gauss, I);
mse_sp_gf    = immse(I_gf_sp,    I);

fprintf('\nAfter filtering (compare to clean reference):\n');
fprintf('  S&P:   mean MSE = %.4f (SNR=%.2f dB),  median MSE = %.4f (SNR=%.2f dB),  GaussianFilt MSE=%.4f (SNR=%.2f dB)\n', ...
    mse_sp_avg, SNR(mse_sp_avg), mse_sp_med, SNR(mse_sp_med), mse_sp_gf, SNR(mse_sp_gf));
fprintf('  Gauss: mean MSE = %.4f (SNR=%.2f dB),  median MSE = %.4f (SNR=%.2f dB),  GaussianFilt MSE=%.4f (SNR=%.2f dB)\n', ...
    mse_gn_avg, SNR(mse_gn_avg), mse_gn_med, SNR(mse_gn_med), mse_gn_gf, SNR(mse_gn_gf));

%% --- 6) Bonus: zoomed crop to inspect details/edges (optional but useful) ---
% Center crop (128x128) to visualize edge preservation & impulse removal
[H,W] = size(I);
cx = round(W/2); cy = round(H/2);
w = 64; h = 64;
rect = [cx - w, cy - h, 2*w - 1, 2*h - 1]; % [x y width height]
C = imcrop(I,          rect);
C_sp_avg = imcrop(I_avg_sp,   rect);
C_sp_med = imcrop(I_med_sp,   rect);
C_gn_gf  = imcrop(I_gf_gauss, rect);
C_gn_avg = imcrop(I_avg_gauss,rect);
C_gn_med = imcrop(I_med_gauss,rect);

f4 = figure('Name','Zoomed Crops','Color','w');
montage({C, C_sp_avg, C_sp_med, C_gn_avg, C_gn_gf, C_gn_med}, 'Size',[2 3]);
title('Zoomed crop: Clean | S&P mean | S&P median | Gauss mean | Gauss GaussianFilt | Gauss median');
saveas(f4, fullfile(outdir,'zoomed_crops.png'));
