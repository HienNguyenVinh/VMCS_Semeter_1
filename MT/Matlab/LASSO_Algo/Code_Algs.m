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
img_double = img(:);
%img_double = im2double(img);
%img_double = img_double(:);
[hang, cot, mau] = size(img);
k1         = length(img_double);
k2         = 255;
%======Tạo kernel Gaussian========
%sigma = 1.0;
%kSize = 5;
%[x, y] = meshgrid(-floor(kSize/2):floor(kSize/2), -floor(kSize/2):floor(kSize/2));
%gKernel = exp(-(x.^2 + y.^2)/(2*sigma^2));
%gKernel = gKernel / sum(gKernel(:));  % Chuẩn hóa
%gKernel = fspecial('gaussian', [256 256], 4);
%gKernel = fspecial('gaussian', [9 9], 4);
gKernel = fspecial('gaussian', [hang, cot], 4);
%%Làm mờ ảnh gốc
blurred = imfilter(img, gKernel, 'conv', 'symmetric');
%%Thêm nhiễu Gaussian
noisy = imnoise(blurred, 'gaussian', 0, 0.01);
%noisy = blurred;
x_noisy = noisy(:); 
n = length(x_noisy); 

%=========VAPA===================
%Khởi tạo
x0 = img_double;
xk0 = x0;
xk = x0;
%xk0 = 1/2*ones(n, 1);
%xk = ones(n, 1);
alphak = 0.01;
epsilonk = 0.1;
tau = 0.01;
lambdak = 0.01;
betak= 0.001;
lambda  = 0.01;                      % Regularization
gamma   = 0.001;                     
z = 2*ones(n, 1);
tol = 1e-4;

maxIter = 100;
for k = 1:maxIter
wk = xk + alphak*(xk - xk0); 
Fwk0 = grabF(reshape(wk, [size(noisy)]), gKernel, noisy, lambda);
Fwk = Fwk0(:);
yk = wk - lambdak*Fwk;
Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
%Viscosity
x = betak*f(xk) + (1-betak)*(yk - lambdak*(Fyk - Fwk));
xk1 = min(max(x, 0), 1); 
%=====================================================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
xk0 = xk;
xk = xk1;
end

MSE = (1/n)*norm(img_double - xk)^2;
PSRN1 = 10*log10(k2^2/MSE);
x_recovered1 = reshape(xk, size(noisy));
ssim_value1 = ssim(img, x_recovered1);
disp(['SSIM value: ', num2str(ssim_value1)]);


%======MVAPA===========================
%Khoi tao
x0 = img_double;
xk0 = x0;
xk = x0;
%xk0 = 3/4*ones(n, 1);
%xk = ones(n, 1);
%=======================
l = 0.8;
mu = 3/5;
alphak = 0.001;
epsilonk = 0.1;
%lambdak = 0.001;
betak= 0.01;
lambda  = 0.01;                       % Regularization
gamma = 0.01;
tol =1e-4;

maxIter = 100;
for k = 1:maxIter
 wk = xk + alphak*(xk - xk0);
%Lap Amijo
j = 0;
lambdakj = gamma*l^j;
Fwk0 = grabF(reshape(wk, [size(noisy)]), gKernel, noisy, lambda);
Fwk = Fwk0(:);
ykj = wk - lambdakj* Fwk;
Fykj0 = grabF(reshape(ykj, [size(noisy)]), gKernel, noisy, lambda);
Fykj = Fykj0(:);
while (lambdakj*norm(Fykj - Fwk) > mu*norm(wk - ykj))
           j = j+1;
           lambdakj  = gamma*l^j;
           ykj = wk - lambdakj*Fwk;   
           Fykj0 = grabF(reshape(ykj, [size(noisy)]), gKernel, noisy, lambda);
           Fykj = Fykj0(:);
end
%===================================================
yk = ykj;
lambdak = lambdakj;
%=====================================================================
Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
x = betak*f(xk) + (1-betak)*(yk - lambdak*(Fyk - Fwk));
xk1 = min(max(x, 0), 1);
%=================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
%================
xk0 = xk;
xk = xk1;
end

MSE = (1/n)*norm(img_double - xk)^2;
PSRN2 = 10*log10(k2^2/MSE);
x_recovered2 = reshape(xk, [size(noisy)]); 
ssim_value2 = ssim(img, x_recovered2);
disp(['SSIM value: ', num2str(ssim_value2)]);

%========SEA=================================
% Khoi tao
%Khởi tạo
x0 = img_double;
%xk0 = x0;
xk = x0;
%xk = 1/3*ones(n, 1);                    
lambda  = 0.01;                      % Regularization              
tau = 0.01;                          % Bước nhảy
tol = 1e-4;

maxIter = 100;
for k = 1:maxIter
Fxk0 = grabF(reshape(xk, [size(noisy)]), gKernel, noisy, lambda);
Fxk = Fxk0(:);
yk = xk - tau*Fxk;
Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
x = xk - tau*Fyk;
xk1 = min(max(x, 0), 1);
%=================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
xk = xk1;
end

MSE = (1/n)*norm(img_double - xk)^2;
PSRN3 = 10*log10(k2^2/MSE);
x_recovered3 = reshape(xk, [size(noisy)]);
ssim_value3 = ssim(img, x_recovered3);
disp(['SSIM value: ', num2str(ssim_value3)]);

%=========HSEA================
% Khởi tạo
%Khởi tạo
x0 = img_double;
xk0 = x0;
xk = x0;

%xk = 2/3*ones(n, 1);
%x0 = 1.5*ones(n, 1);

tau = 0.1;    
alphak = 0.001;
epsilonk = 0.1;
lambdak = 0.001;
betak= 0.01;
lambda  = 0.01;                      % Regularization
gamma   = 0.8;    
tol = 1e-4;

maxIter = 100;
for k = 1:maxIter
    t = 2/(3*k +9);
Fxk0 = grabF(reshape(xk, [size(noisy)]), gKernel, noisy, lambda);
Fxk = Fxk0(:);
yk = xk - tau*Fxk;
%=====================================================================
Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
x = t*x0 +(1-t)*(xk - tau*Fyk);
xk1 = min(max(x, 0), 1);
%=================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
xk = xk1;
end
MSE =   (1/n)*norm(img_double - xk)^2;
PSRN4 = 10*log10(k2^2/MSE);
x_recovered4 = reshape(xk, [size(noisy)]);
ssim_value4 = ssim(img, x_recovered4);
disp(['SSIM value: ', num2str(ssim_value4)]);


%=== FBSA================================
%Khoi tao
%Khởi tạo
x0 = img_double;
xk0 = x0;
xk = x0;

%xk0 = 4*ones(n, 1);
%xk = ones(n, 1);
alphak = 0.001;
l = 0.8;
mu = 3/4;
epsilonk = 0.1;
lambdak = 0.001;
betak= 0.01;
lambda  = 0.01;                      % Regularization
gamma   = 0.01;   
tol = 1e-4;

maxIter = 100;
for k = 1:maxIter
wk = xk + alphak*(xk - xk0);
%==================================================
%Lap Amijo
j = 0;
lambdakj = gamma*l^j;
Fwk0 = grabF(reshape(wk, [size(noisy)]), gKernel, noisy, lambda);
Fwk = Fwk0(:);
ykj = wk - lambdakj* Fwk;
Fykj0 = grabF(reshape(ykj, [size(noisy)]), gKernel, noisy, lambda);
Fykj = Fykj0(:);
while (lambdakj*norm(Fykj - Fwk) > mu*norm(wk - ykj))
           j = j+1;
           lambdakj  = gamma*l^j;
           
           ykj = wk - lambdakj*Fwk; 
           
           Fykj0 = grabF(reshape(ykj, [size(noisy)]), gKernel, noisy, lambda);
           Fykj = Fykj0(:);
end
%===================================================
yk = ykj;
lambdak = lambdakj;
%=====================================================================
Fyk0 = grabF(reshape(yk, [size(noisy)]), gKernel, noisy, lambda);
Fyk = Fyk0(:);
%Tseeng
x = yk - lambdak*(Fyk - Fwk);
xk1 = min(max(x, 0), 1);
%=================
err = norm(xk1 - xk0) / norm(xk0);
        fprintf('Iter %d: err = %.6f\n', k, err);
        if err < tol
            break;
        end
xk0 = xk;
xk = xk1;
end
MSE = (1/n)*norm(img_double - xk)^2;
PSRN5 = 10*log10(k2^2/MSE);
x_recovered5 = reshape(xk, [size(noisy)]);
ssim_value5 = ssim(img, x_recovered5);
disp(['SSIM value: ', num2str(ssim_value5)]);

%========
%Hien thi
figure;
subplot(3,3,2); imshow(img); title('Original image');
subplot(3,3,4); imshow(noisy); title('Gaussian blur');
subplot(3,3,5); imshow(x_recovered1); title(['VAPA (PSNR =',num2str(PSRN1), ', SSIM =',num2str(ssim_value1),')']);
subplot(3,3,6); imshow(x_recovered2); title(['MVAPA (PSNR =',num2str(PSRN2), ', SSIM =',num2str(ssim_value2), ')']);
subplot(3,3,7); imshow(x_recovered3); title(['SEA (PSNR =',num2str(PSRN3), ', SSIM =',num2str(ssim_value3),')']);
subplot(3,3,8); imshow(x_recovered4); title(['HSEA (PSNR =',num2str(PSRN4) , ', SSIM =',num2str(ssim_value4), ')']);
subplot(3,3,9); imshow(x_recovered5); title(['FBSA (PSNR =', num2str(PSRN5), ', SSIM =',num2str(ssim_value5),')']);

