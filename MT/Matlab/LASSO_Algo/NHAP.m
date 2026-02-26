clc; clear; close all;
%===========================================
%%Chọn ảnh gốc từ máy tính
[filename, pathname] = uigetfile({'*.jpg;*.png;*.bmp;*.tif','Image Files (*.jpg, *.png, *.bmp, *.tif)'}, 'Chọn ảnh từ máy tính');
if isequal(filename, 0)
    disp('Không chọn ảnh.');
else
    img = im2double(imread(fullfile(pathname, filename)));
    %img_Orgin = imread(fullfile(pathname, filename));
    %imshow(img); title('Ảnh đã chọn');
end
class(img)
ndims(img)
size(img)
%pause;
img_col = img(:);
[hang, cot, mau] = size(img);
%Tao ma tran loc
gKernel = fspecial('gaussian', [hang, cot], 4);
%%Lam mo bang ma tran loc
%blurred = imfilter(img, gKernel, 'conv', 'symmetric');
blurred = imfilter(img, gKernel);
noisy = blurred;
%%Thêm nhiễu Gaussian
%noisy = imnoise(blurred, 'gaussian', 0, 0.01);
%Chuyen ve ma tran cot
x_noisy = noisy(:); 
n = length(x_noisy); 
k2         = 255;
%=========VAPA===================
%Khởi tạo
x0 = img_column;
%xk0 = 1/2*ones(n, 1);
%xk = 0.7*ones(n, 1);
xk0 = x0;
xk  = x0;

alphak = 0.01;
%epsilonk = 0.1;
%tau = 0.01;
lambdak = 0.01;
betak= 0.01;
lambda  = 0.001;                      
%gamma   = 0.001;                     
%z = 2*ones(n, 1);
tol = 1e-4;

maxIter = 2;
for k = 1:maxIter
    
  %betak  =  1/(10*k+1);
  %alphak =  k/(100*k+1);
  %lambdak = 1/(50*k); 
  
wk = xk + alphak*(xk - xk0); 
Fwk0 = grabF(reshape(wk, [size(noisy)]), gKernel, noisy, lambda);
Fwk = Fwk0(:);

yk = wk - lambdak*Fwk;

Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
%Viscosity
xk1 = betak*f(xk) + (1-betak)*(yk - lambdak*(Fyk - Fwk));
%xk1 = min(max(x, 0), 1); 
%=================================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
xk0 = xk;
xk = xk1;
end

MSE = (1/n)*norm(img_col - xk)^2;
PSRN1 = 10*log10(k2^2/MSE);
x_recovered1 = reshape(xk, size(img));
%x_recovered1 = max(min(x_recovered1,1), 0);
x_recovered1 =    mat2gray(x_recovered1);
ssim_value1 = ssim(img, x_recovered1);
disp(['SSIM value: ', num2str(ssim_value1)]);
%========
%Hien thi
figure;
subplot(3,3,2); imshow(img); title('Original image');
subplot(3,3,4); imshow(noisy); title('Gaussian blur');
subplot(3,3,5); imshow(x_recovered1); title(['VAPA (PSNR = ',num2str(PSRN1), ', SSIM = ',num2str(ssim_value1),')']);